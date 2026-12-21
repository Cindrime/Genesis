import Foundation

/// A single FIFO owns disk access. Periodic saves never block the display link.
/// Pause, death and life boundaries flush earlier work before returning to the UI.
@MainActor final class SaveWriter {
  private let disk = DispatchQueue(label: "it.cindrime.genesis.save", qos: .userInitiated)
  private let slot: SaveSlot
  private var pending: UUID?

  init(_ slot: SaveSlot) { self.slot = slot }

  func load() -> SaveSlot.Load { disk.sync { slot.load() } }

  func save(_ world: World, fresh: Bool = false) throws -> Bool {
    pending = nil
    return try disk.sync { try slot.save(world, fresh: fresh) }
  }

  /// Bound queued memory to one immutable snapshot. The next foreground write
  /// supersedes even a completion already waiting for the main thread.
  @discardableResult
  func schedule(
    _ world: World, completion: @escaping @MainActor (Result<Bool, Error>) -> Void
  ) -> Bool {
    guard pending == nil, !world.dead else { return false }
    let id = UUID()
    pending = id
    disk.async { [slot] in
      let result = Result { try slot.save(world) }
      DispatchQueue.main.async { [weak self] in
        guard let self, self.pending == id else { return }
        self.pending = nil
        completion(result)
      }
    }
    return true
  }
}
