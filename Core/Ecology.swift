import Foundation

/// Persistent observations belong to one animal, never to its descendants.
struct Temperament: Codable {
  var lineage: UInt64
  var generation: Int = 0
  var boldness: Float
  var curiosity: Float
  var insulation: Float = 0
  var sidestep: Bool?
  var age: Float = 0
  var dangerSite = V.zero
  var fearRemaining: Float = 0

  var valid: Bool {
    (1...100_000_000).contains(lineage) && (0...100_000_000).contains(generation)
      && (0...1).contains(boldness) && (0...1).contains(curiosity)
      && (0...0.7).contains(insulation) && (0...20_000_000).contains(age)
      && (0...3).contains(fearRemaining) && dangerSite.length <= 22.01
  }
}

extension Biome {
  // The cradle is neutral. Only accessory traits compete for the two free slots.
  var favoredTrait: Gene? {
    switch self {
    case .cradle: return nil
    case .forest: return .veil
    case .fissure: return .shell
    case .silence: return .antenna
    case .sanctuary: return .fin
    }
  }
}

/// Independent stream: decisions and births must not consume the food/location generator.
struct Ecology: Codable {
  private var stream: UInt64
  private(set) var births = 0
  private(set) var founders = 0
  var web: FoodWeb?
  var shockPressure: Float = 0
  var chasePressure: Float = 0

  var valid: Bool {
    (0...100_000_000).contains(births) && (0...100_000_000).contains(founders)
      && (web?.valid ?? true)
      && (0...1).contains(shockPressure) && (0...1).contains(chasePressure)
  }

  init(seed: UInt64) { stream = seed ^ 0xCDB4_F10C_9402_CE91 }

  private mutating func draw() -> Float {
    stream = stream &* 2_862_933_555_777_941_757 &+ 3_037_000_493
    return Float(stream >> 40) / 16_777_216
  }

  mutating func dissipate(_ dt: Float) {
    web?.advance(dt)
    shockPressure = max(0, shockPressure - dt * 0.014)
    chasePressure = max(0, chasePressure - dt * 0.014)
  }

  mutating func observe(electric: Bool) {
    if electric {
      shockPressure = min(1, shockPressure + 0.24)
    } else {
      chasePressure = min(1, chasePressure + 0.18)
    }
  }

  mutating func founder() -> Temperament {
    founders += 1
    return Temperament(lineage: UInt64(founders), boldness: draw(), curiosity: draw())
  }

  mutating func offspring(kind: Species, at spot: V, parent: Animal?, biome: Biome = .cradle)
    -> Animal
  {
    births += 1
    var child = Animal(kind, spot)
    guard let parent, let ancestry = parent.temperament else {
      child.temperament = founder()
      return child
    }
    child.dna = parent.dna
    func drift(_ value: Float, _ toss: Float) -> Float {
      min(1, max(0, value + (toss - 0.5) * 0.28))
    }
    var traits = Temperament(
      lineage: ancestry.lineage, generation: ancestry.generation + 1,
      boldness: drift(ancestry.boldness, draw()), curiosity: drift(ancestry.curiosity, draw()),
      insulation: ancestry.insulation)
    let baseline = kind.genome
    // A species has two accessory slots. A new adaptation can displace an old one.
    let adaptive: [Gene] = [.fin, .veil, .antenna, .shell]
    let choice: Gene?
    let local = web?[kind].pressure
    // Until the first new event, earlier saves retain their shared pressure.
    let shock = local.map { $0.dominant == .pulse ? $0.pulse : 0 } ?? shockPressure
    let chase = local.map { $0.dominant == .bite ? $0.bite : 0 } ?? chasePressure
    let feint = local?.lunge ?? 0
    traits.sidestep = ancestry.sidestep
    if local?.dominant == .lunge && (feint >= 0.75 || draw() < feint) {
      choice = .fin
      traits.sidestep = true
    } else if shock > 0.35 && (shock >= 0.75 || draw() < shock) {
      choice = .shell
      traits.insulation = min(0.7, traits.insulation + 0.35)
    } else if chase > 0.35 && (chase >= 0.75 || draw() < chase) {
      let preferred: Gene = draw() < 0.65 ? .fin : .veil
      choice = child.dna[preferred] < 2 ? preferred : (preferred == .fin ? .veil : .fin)
    } else if let local = biome.favoredTrait, child.dna[local] < 2 && draw() < 0.12 {
      choice = local
    } else if draw() < 0.25 {
      choice = adaptive[Int(draw() * Float(adaptive.count))]
    } else {
      choice = nil
    }
    if let gene = choice, child.dna[gene] < 2 {
      if child.dna.total >= baseline.total + 2 {
        let options = adaptive.filter { $0 != gene && child.dna[$0] > baseline[$0] }
        if !options.isEmpty {
          let lost = options[Int(draw() * Float(options.count))]
          child.dna.ranks[lost.rawValue] -= 1
        }
      }
      if child.dna.total < baseline.total + 2 { child.dna.ranks[gene.rawValue] += 1 }
    }
    traits.insulation = min(traits.insulation, child.dna[.shell] * 0.35)
    if child.dna[.fin] == 0 { traits.sidestep = nil }
    child.temperament = traits
    child.energy = 72
    return child
  }
}

extension Animal {
  var shockFactor: Float { 1 - (temperament?.insulation ?? 0) }

  var swimSpeed: Float {
    if kind == .genesis { return dna.speed }
    let base: Float = [0, 0.8, 2.4, 2.6, 2.1, 3.8, 1.8][kind.rawValue]
    let extraFins = dna[.fin] - (kind == .frenzy ? 2 : (kind == .dart || kind == .stalker ? 1 : 0))
    let exhaustion: Float = energy < 15 ? 0.75 : 1
    let ballast: Float = 1 - (temperament?.insulation ?? 0) * 0.17
    return (base + extraFins * 0.32) * exhaustion * ballast
  }

  var fitness: Float {
    let maturity = min(1, (temperament?.age ?? 0) / 20)
    let health = hp / Float(10 + kind.strength * 11)
    return 0.45 * health + 0.35 * energy / 100 + 0.20 * maturity
  }
}

extension World {
  /// Supports legacy saves and scripted scenarios that create NPCs after launch.
  mutating func updateEcology(_ dt: Float) {
    if ecology == nil { ecology = Ecology(seed: seed) }
    ecology?.dissipate(dt)
    ecology?.web?.balance(&food, near: animals[0].pos, dt: dt)
    for i in animals.indices where i > 0 && animals[i].hp > 0 {
      if animals[i].temperament == nil { animals[i].temperament = ecology?.founder() }
      animals[i].temperament?.age += dt
      let remaining = animals[i].temperament?.fearRemaining ?? 0
      if remaining > 0 { animals[i].temperament?.fearRemaining = max(0, remaining - dt) }
      let hunger = ecology?.web?.hunger(of: animals[i].kind) ?? 0
      let metabolism = 1.15 + animals[i].vel.length * 0.44 + 1.6 * hunger
      animals[i].energy = max(0, animals[i].energy - dt * metabolism)
      if animals[i].energy == 0 { hurt(i, dt * 2, .zero) }
    }
  }

  mutating func witnessAttack(_ victim: Int, by attacker: Int, charge: Float = 0) {
    guard !onLand, victim != 0 else { return }
    if ecology == nil { ecology = Ecology(seed: seed) }
    if animals[victim].temperament == nil { animals[victim].temperament = ecology?.founder() }
    let nerve = animals[victim].temperament?.boldness ?? 0.5
    let site = animals[attacker].pos
    animals[victim].temperament?.dangerSite = site
    animals[victim].temperament?.fearRemaining = 2.8 - nerve * 1.6
    guard attacker == 0 else { return }
    let electric = player.voltage > 0
    ecology?.observe(electric: electric)
    recordTactic(charge >= 0.65 ? .lunge : (electric ? .pulse : .bite), against: animals[victim].kind)
  }

  // A vacant population slot is occupied by a descendant of a fit survivor of
  // its species. If all are lost or exhausted, a new founder migrates in.
  mutating func reproduce(_ i: Int, at spot: V) {
    guard maySettle(i) else { return }
    let birthplace = districtForBirth(i)
    if ecology == nil { ecology = Ecology(seed: seed) }
    let kind = animals[i].kind
    let biome = ocean.biome
    var frequency: [UInt64: Int] = [:]
    for j in animals.indices where j != i && animals[j].kind == kind && animals[j].hp > 0 {
      if let lineage = animals[j].temperament?.lineage { frequency[lineage, default: 0] += 1 }
    }
    var parent: Int?
    var best = -Float.infinity
    let baseline = kind.genome
    for j in animals.indices where j != i {
      let a = animals[j]
      guard a.kind == kind, a.hp > 0, a.province == birthplace, a.energy >= 30, let traits = a.temperament, traits.age >= 5
      else { continue }
      let family = frequency[traits.lineage] ?? 1
      // Negative frequency dependence: relatives compete for the same resources.
      let rarity: Float = 0.22 / Float(family)
      let match = biome.favoredTrait.map { (a.dna[$0] - baseline[$0]) * 0.03 } ?? 0
      let adaptation = ecology?.web?[kind].pressure.advantage(a) ?? 0
      let score = a.fitness + rarity + match + adaptation
      if score > best {
        best = score
        parent = j
      }
    }
    if let parent { animals[parent].energy -= 12 }
    let donor = parent.map { animals[$0] }
    if var newborn = ecology?.offspring(kind: kind, at: spot, parent: donor, biome: biome) {
      if let birthplace {
        newborn.settle(birthplace, site: birthplace.nest(i), move: true)
        regions?[birthplace].births += 1
      }
      animals[i] = newborn
      ecology?.web?.arrive(newborn, residents: animals)
    }
  }
}
