import Foundation

/// A single writer (SaveWriter, serial disk queue). Both copies contain plain Archive JSON.
/// Loading is read-only, even when the user has to recover from the mirror.
struct SaveSlot {
  enum Load {
    case missing, ended
    case ready(World)
    case familyEnd(World, recovered: Bool)
    case recovered(World)
    case blocked(Failure)
  }

  enum Failure: LocalizedError, Equatable {
    case corrupt, unreadable
    case futureVersion(Int)
    case tooLarge, invalidWorld, ended

    var canStartNewLife: Bool { self == .corrupt }
    var errorDescription: String? {
      switch self {
      case .corrupt: return "Salvataggio danneggiato. Una nuova vita conserverà i file originali."
      case .unreadable: return "Salvataggio inaccessibile. Sblocca il dispositivo e riprova."
      case .futureVersion(let n):
        return "Formato di salvataggio \(n) più recente. Aggiorna Genesis."
      case .tooLarge:
        return "Il salvataggio supera il limite di lettura. I dati sono stati conservati."
      case .invalidWorld: return "Stato di gioco non valido. Salvataggio annullato."
      case .ended: return "Partita conclusa. Avvia una nuova vita."
      }
    }
  }

  private struct Header: Decodable { let version: Int }
  private enum Copy {
    case absent
    case valid(World, Data)
    case problem(Failure)
    var exists: Bool {
      if case .absent = self { return false }
      return true
    }
    var usable: Bool {
      if case .valid = self { return true }
      return false
    }
  }

  private let primary: URL
  private let backup: URL
  private let write: (Data, URL) throws -> Void

  init(
    directory: URL,
    write: @escaping (Data, URL) throws -> Void = {
      try $0.write(to: $1, options: .atomic)
    }
  ) {
    primary = directory.appendingPathComponent("ocean-v1.json")
    backup = directory.appendingPathComponent("ocean-v1.backup.json")
    self.write = write
  }

  private func read(_ url: URL) -> Copy {
    do {
      let attrs = try FileManager.default.attributesOfItem(atPath: url.path)
      guard attrs[.type] as? FileAttributeType == .typeRegular else {
        return .problem(.unreadable)
      }
      guard let size = attrs[.size] as? NSNumber, size.uint64Value < 2_000_000 else {
        return .problem(.tooLarge)
      }
      let data = try Data(contentsOf: url)
      if let world = Archive.restore(data) { return .valid(world, data) }
      if let header = try? JSONDecoder().decode(Header.self, from: data), header.version > 2 {
        return .problem(.futureVersion(header.version))
      }
      return .problem(.corrupt)
    } catch let error as CocoaError
      where error.code == .fileReadNoSuchFile || error.code == .fileNoSuchFile
    {
      return .absent
    } catch {
      return .problem(.unreadable)
    }
  }

  private func state(_ main: Copy, _ spare: Copy) -> Load {
    // Don't silently downgrade newer data or treat a protection error as absence.
    if case .problem(let error) = main, error != .corrupt { return .blocked(error) }
    if case .valid(let world, _) = main {
      if world.closedNest { return .familyEnd(world, recovered: false) }
      return world.dead ? .ended : .ready(world)
    }
    switch spare {
    case .valid(let world, _):
      if world.closedNest { return .familyEnd(world, recovered: true) }
      return world.dead ? .ended : .recovered(world)
    case .problem(let error): return .blocked(error)
    case .absent:
      if case .absent = main { return .missing }
      return .blocked(.corrupt)
    }
  }

  func load() -> Load {
    let main = read(primary)
    if main.usable { return state(main, .absent) }
    return state(main, read(backup))
  }

  private func preserve(_ copy: Copy, at url: URL) throws {
    guard case .problem(.corrupt) = copy else { return }
    let path = url.deletingLastPathComponent()
      .appendingPathComponent("ocean-damaged-\(UUID().uuidString).json")
    try FileManager.default.copyItem(at: url, to: path)
  }

  /// A thrown error means the requested primary did not commit. False means
  /// the primary committed but refreshing the redundant copy failed.
  @discardableResult
  func save(_ world: World, fresh: Bool = false) throws -> Bool {
    let data = try Archive.pack(world)
    guard Archive.restore(data) != nil else { throw Failure.invalidWorld }
    let main = read(primary)
    let spare = read(backup)
    switch state(main, spare) {
    case .blocked(let error) where !(fresh && error.canStartNewLife): throw error
    case .ended where !fresh && !world.dead: throw Failure.ended
    case .familyEnd where !fresh && !world.dead: throw Failure.ended
    default: break
    }
    if case .problem(let error) = spare, error != .corrupt { throw error }
    try preserve(main, at: primary)
    try preserve(spare, at: backup)
    if fresh || world.dead {
      // Retire the other generation BEFORE committing a life boundary. If the
      // mirror is the only readable save, first re-establish that primary.
      if !main.usable, case .valid(_, let previous) = spare {
        try write(previous, primary)
      }
      if spare.exists { try FileManager.default.removeItem(at: backup) }
    }
    try write(data, primary)
    do {
      try write(data, backup)
      return true
    } catch {
      return false
    }
  }
}
