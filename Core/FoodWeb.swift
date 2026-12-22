import Foundation

extension Species {
  /// A preference, never a hard diet. Hunters can switch prey or eat seeds.
  var staple: Species? {
    switch self {
    case .stalker: return .grazer
    case .siphon: return .dart
    case .warden: return .stalker
    case .frenzy: return .warden
    default: return nil
    }
  }
}

enum HuntingTactic: String, Codable {
  case pulse, lunge, bite
}

/// Adaptation belongs to victims of the same species. A change of tactics competes
/// with the old pressure, but leaves actual inherited defenses intact.
struct SelectionPressure: Codable, Equatable {
  var pulse: Float = 0
  var lunge: Float = 0
  var bite: Float = 0

  var valid: Bool { (0...1).contains(pulse) && (0...1).contains(lunge) && (0...1).contains(bite) }
  var peak: Float { max(pulse, lunge, bite) }
  var dominant: HuntingTactic? {
    guard peak > 0.35 else { return nil }
    if peak == pulse { return .pulse }
    return peak == lunge ? .lunge : .bite
  }
  mutating func fade(_ amount: Float) {
    pulse = max(0, pulse - amount)
    lunge = max(0, lunge - amount)
    bite = max(0, bite - amount)
  }
  mutating func track(_ tactic: HuntingTactic) {
    fade(0.12)
    switch tactic {
    case .pulse: pulse = min(1, pulse + 0.42)
    case .lunge: lunge = min(1, lunge + 0.46)
    case .bite: bite = min(1, bite + 0.34)
    }
  }

  func advantage(_ animal: Animal) -> Float {
    switch dominant {
    case .pulse: return 0.14 * pulse * (animal.temperament?.insulation ?? 0)
    case .lunge: return animal.canSidestep ? 0.09 * lunge : 0
    case .bite: return 0.025 * bite * (animal.dna[.fin] + animal.dna[.veil])
    case nil: return 0
    }
  }
}

struct SpeciesStock: Codable, Equatable {
  var living = 0
  var capacity = 0
  var pressure = SelectionPressure()
  var arrivals = 0
  var losses = 0
  var taken = 0
  var nextArrival: Float = 0
  var localLosses = 0
  var recovering = false
  var lastCause: Defeat?

  var absent: Bool { capacity > 0 && living == 0 }
  var shortage: Float { capacity > 0 ? 1 - Float(living) / Float(capacity) : 0 }
  var valid: Bool {
    (0...127).contains(capacity) && (0...capacity).contains(living) && pressure.valid
      && (0...100_000_000).contains(losses) && (0...losses).contains(taken)
      && (0...losses).contains(localLosses) && (0...100_000_000).contains(arrivals)
      && (0...24).contains(nextArrival)
  }
}

struct FoodWeb: Codable, Equatable {
  private(set) var stocks = Array(repeating: SpeciesStock(), count: Species.allCases.count)
  private(set) var dormant = 0
  private(set) var yieldBonus: Float = 0
  private var interval: Float = 0
  private(set) var notice: Notice?
  private var displayTime: Float = 0

  enum Notice: Codable, Equatable {
    case missing(Species), returnee(Species), insulated(Species), agile(Species), shortage
  }

  init(_ animals: [Animal]) { census(animals) }

  subscript(_ kind: Species) -> SpeciesStock { stocks[kind.rawValue] }

  var valid: Bool {
    stocks.count == Species.allCases.count && stocks.allSatisfy(\.valid)
      && stocks.reduce(0, { $0 + $1.capacity }) <= 127 && self[.genesis] == SpeciesStock()
      && (0...500).contains(dormant) && (0...8).contains(yieldBonus)
      && (0...0.25).contains(interval) && (0...4).contains(displayTime)
  }

  /// Update only on a death or a birth. Slot indices stay stable through the vacancy.
  private mutating func census(_ animals: [Animal]) {
    for index in stocks.indices {
      stocks[index].living = 0
      stocks[index].capacity = 0
    }
    for a in animals.dropFirst() {
      stocks[a.kind.rawValue].capacity += 1
      if a.hp > 0 { stocks[a.kind.rawValue].living += 1 }
    }
  }

  private mutating func announce(_ event: Notice) {
    notice = event
    displayTime = 3.2
  }

  mutating func track(_ tactic: HuntingTactic, against kind: Species) {
    stocks[kind.rawValue].pressure.track(tactic)
  }

  mutating func lose(_ kind: Species, cause: Defeat?, residents: [Animal]) {
    census(residents)
    var s = self[kind]
    let harvested = cause == .attack(.genesis) || cause == .counter(.genesis)
    s.lastCause = cause
    s.losses += 1
    if harvested { s.taken += 1 }
    if s.absent {
      s.localLosses += 1
      s.nextArrival = 18
      s.recovering = true
      announce(.missing(kind))
    } else if s.nextArrival <= 0 {
      // The first loss opens a window. Later kills cannot prolong it indefinitely.
      let demand = hunger(of: kind)
      s.nextArrival = (harvested ? 9 : 0) + demand * 5
    }
    stocks[kind.rawValue] = s
  }

  mutating func arrive(_ newborn: Animal, residents: [Animal]) {
    let kind = newborn.kind
    let returned = self[kind].absent
    census(residents)
    var s = self[kind]
    s.arrivals += 1
    if s.living < s.capacity {
      s.nextArrival = 3 + hunger(of: kind) * 5
    } else {
      s.nextArrival = 0
      s.recovering = false
    }
    stocks[kind.rawValue] = s
    if returned { announce(.returnee(kind)) }
    else if newborn.shockFactor < 1 { announce(.insulated(kind)) }
    else if newborn.canSidestep { announce(.agile(kind)) }
  }

  func hunger(of kind: Species) -> Float {
    guard let prey = kind.staple else { return 0 }
    return self[prey].shortage
  }

  mutating func advance(_ dt: Float) {
    displayTime = max(0, displayTime - dt)
    if displayTime == 0 { notice = nil }
    for i in stocks.indices.dropFirst() {
      stocks[i].nextArrival = max(0, stocks[i].nextArrival - dt)
      stocks[i].pressure.fade(dt * 0.014)
    }
  }

  /// A trophic release consumes spores. Fewer grazers instead leave more energy
  /// per seed. The two chains contribute independently and recover gradually.
  mutating func balance(_ food: inout [V], near player: V, dt: Float) {
    interval += dt
    guard interval >= 0.25 else { return }
    interval.formTruncatingRemainder(dividingBy: 0.25)
    func release(_ consumer: Species, _ hunter: Species) -> Float {
      guard self[consumer].capacity > 0 else { return 0 }
      return (1 - self[consumer].shortage) * self[hunter].shortage
    }
    let pressure = release(.grazer, .stalker) + release(.dart, .siphon)
    let target = min(max(0, food.count - 4), Int(Float(food.count) * 0.18 * pressure))
    let bonus = 4 * (self[.grazer].shortage + self[.dart].shortage)
    yieldBonus += max(-0.25, min(0.25, bonus - yieldBonus))
    let original = dormant
    dormant = min(dormant, max(0, food.count - 4))
    if dormant < target {
      // Never extinguish a germinal spore or one about to be consumed.
      let end = food.count - dormant - 1
      if let remote = (4...end).reversed().first(where: { (food[$0] - player).length > 5 }) {
        food.swapAt(end, remote)
        dormant += 1
      }
    } else if dormant > target {
      dormant -= 1
    }
    if dormant > original && dormant == max(1, food.count / 10) && notice == nil {
      announce(.shortage)
    }
  }
}

extension Animal {
  var canSidestep: Bool { temperament?.sidestep == true && dna[.fin] > 0 }
}

extension World {
  /// Same indices as food for the trigger, sonar, rendering, guidance and AI.
  var activeFood: ArraySlice<V> {
    let count = max(4, food.count - (ecology?.web?.dormant ?? 0))
    return food.prefix(count)
  }
  var seedEnergy: Float { player.dna.phenotype.seedPower + (ecology?.web?.yieldBonus ?? 0) }
  var ambientSeedEnergy: Float { 18 + (ecology?.web?.yieldBonus ?? 0) }

  mutating func recordLoss(of kind: Species, cause: Defeat?) {
    guard !onLand else { return }
    if ecology == nil { ecology = Ecology(seed: seed) }
    if ecology?.web == nil { ecology?.web = FoodWeb(animals) }
    ecology?.web?.lose(kind, cause: cause, residents: animals)
  }

  mutating func recordTactic(_ tactic: HuntingTactic, against kind: Species) {
    if ecology?.web == nil { ecology?.web = FoodWeb(animals) }
    ecology?.web?.track(tactic, against: kind)
  }

  func mayRepopulate(_ kind: Species) -> Bool {
    (ecology?.web?[kind].nextArrival ?? 0) <= 0
  }

  /// Vulnerable to a feint. The burst consumes energy and the fin needs time
  /// to reset. Do not cancel a telegraphed attack or evade through a restraint.
  func sidestep(of animal: Animal) -> V? {
    guard chargeLevel >= 0.35, animal.canSidestep, animal.energy >= 20, animal.rest <= 0,
      animal.discharge == nil, animal.ambush == nil, (animal.wounds?.stun ?? 0) <= 0,
      (animal.wounds?.tether ?? 0) <= 0, !player.concealed(from: animal)
    else { return nil }
    let delta = animal.pos - player.pos
    let axis = biteAxis
    guard delta.length < player.physicalRange(1) + animal.size + 1,
      (delta.unit * axis).sum() > Self.cone(chargeLevel)
    else { return nil }
    let flank = V(-axis.y, axis.x)
    return (flank * delta).sum() >= 0 ? flank : -flank
  }
}
