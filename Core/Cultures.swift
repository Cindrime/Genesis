import Foundation

/// A cultivar is a permanent entitlement. The save records only what this
/// organism has assimilated, never proof of payment.
enum Culture: Int, CaseIterable, Codable {
  case amber, azure, coral
  var name: String { ["Ambra", "Azzurra", "Corallina"][rawValue] }
  var sku: String { "it.cindrime.genesis.culture." + ["amber", "azure", "coral"][rawValue] }
  var mass: Int { self == .amber ? 6 : 4 }
  var energy: Int { self == .azure ? 32 : 0 }
  var health: Int { self == .coral ? 18 : 0 }
  var extra: String {
    switch self {
    case .amber: return " · resa massima"
    case .azure: return " · +32 energia"
    case .coral: return " · +18 salute e fino a 25 punti per arto"
    }
  }
  func yields(boosted: Bool) -> Int { mass + (boosted ? mass / 2 : 0) }

  /// The dose preview and settlement use the same capped increments. Buying a
  /// culture changes mass only. In particular a healthy animal earns no repair.
  func recovery(for animal: Animal) -> Recovery {
    Recovery(
      energy: min(Float(energy), max(0, 100 - animal.energy)),
      health: min(Float(health), max(0, 100 - animal.hp)),
      left: self == .coral ? min(0.25, animal.physiology?.leftLoss ?? 0) : 0,
      right: self == .coral ? min(0.25, animal.physiology?.rightLoss ?? 0) : 0)
  }

  struct Recovery: Equatable {
    let energy, health, left, right: Float
    var empty: Bool { energy == 0 && health == 0 && left == 0 && right == 0 }
    func apply(to animal: inout Animal) {
      animal.energy += energy
      animal.hp += health
      animal.physiology?.leftLoss -= left
      animal.physiology?.rightLoss -= right
    }
  }
}

struct CultureRecord: Codable {
  var starter: [Culture] = []
  var lastWin: Int?
  func valid(at tick: Int) -> Bool {
    starter.count <= Culture.allCases.count && Set(starter).count == starter.count
      && (lastWin.map { (0...tick).contains($0) } ?? true)
  }
}

/// Two self-contained puzzles, generated independently of the food chain.
/// No timers. Quitting discards only this attempt, never inventory or money.
struct Incubator {
  enum Mode { case echo, current }
  enum Phase { case study, play, lost, won, paid }
  let mode: Mode
  let culture: Culture
  let sequence: [Int]
  private(set) var progress = 0
  private(set) var cells: Int
  private(set) var phase: Phase

  // Cross-linked membrane. Every starting pattern is made from the solved
  // state by a reversible sequence of at most six legal taps.
  static func mask(_ i: Int) -> Int {
    var m = 1 << i
    if i % 3 != 0 { m |= 1 << (i - 1) }
    if i % 3 != 2 { m |= 1 << (i + 1) }
    return m | (1 << ((i + 3) % 6))
  }

  init(_ mode: Mode, _ culture: Culture, seed: UInt64) {
    self.mode = mode
    self.culture = culture
    var x = seed
    sequence = (0..<5).map { _ in
      x = x &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
      return Int(x >> 62)
    }
    var start = 63
    for i in 0..<6 where ((x >> i) & 1) == 1 { start ^= Self.mask(i) }
    cells = start == 63 ? 63 ^ Self.mask(0) ^ Self.mask(4) : start
    phase = mode == .echo ? .study : .play
  }
  mutating func begin() { if phase == .study { phase = .play } }
  mutating func tap(_ i: Int) {
    guard phase == .play else { return }
    switch mode {
    case .echo:
      guard (0..<4).contains(i) else { return }
      guard sequence[progress] == i else {
        phase = .lost
        return
      }
      progress += 1
      if progress == sequence.count { phase = .won }
    case .current:
      guard (0..<6).contains(i) else { return }
      cells ^= Self.mask(i)
      progress += 1
      if cells == 63 { phase = .won } else if progress == 8 { phase = .lost }
    }
  }

  mutating func settle(_ world: inout World, owned: Set<Culture>) -> Int? {
    guard phase == .won, world.incubationWait == 0,
      let granted = world.harvest(culture, starter: false, owned: owned)
    else { return nil }
    phase = .paid
    return granted
  }
}

extension World {
  /// No wall-clock changes, ads or purchases can skip this swim.
  var incubationWait: Int {
    guard let last = cultures?.lastWin else { return 0 }
    return max(0, 25 - (tick - last) / 60)
  }
  mutating func firstDose(_ c: Culture, owned: Set<Culture>) -> Int? {
    harvest(c, starter: true, owned: owned)
  }
  fileprivate mutating func harvest(_ c: Culture, starter: Bool, owned: Set<Culture>) -> Int? {
    guard !dead, !player.transforming else { return nil }
    var log = cultures ?? CultureRecord()
    if starter {
      guard owned.contains(c), !log.starter.contains(c) else { return nil }
      log.starter.append(c)
      log.starter.sort { $0.rawValue < $1.rawValue }
    } else {
      log.lastWin = tick
    }
    let amount = c.yields(boosted: !starter && owned.contains(c))
    guard mass <= 100_000_000 - amount else { return nil }
    assimilate(c, amount: amount)
    cultures = log
    return amount
  }

  /// The mission exchange never reads StoreKit, advances puzzle timers or
  /// changes starter eligibility. Each life has a finite number of pearls.
  mutating func exchange(_ c: Culture) -> Int? {
    guard !dead, !player.transforming, pearls >= Self.dosePrice,
      mass <= 100_000_000 - c.mass else { return nil }
    if trials == nil { trials = Mastery() }
    trials?.spent += Self.dosePrice
    assimilate(c, amount: c.mass)
    return c.mass
  }

  private mutating func assimilate(_ c: Culture, amount: Int) {
    mass += amount
    animals[0].ingest()
    let recovery = c.recovery(for: player)
    recovery.apply(to: &animals[0])
  }
}
