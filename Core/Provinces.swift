import Foundation

/// A province is a vertical column of water. Its inhabitants persist when
/// diving to a different biome. A species may survive the loss of its local form.
enum Province: Int, Codable, CaseIterable {
  case amber, iris, cobalt, dawn

  static let radius: Float = 4.3
  var center: V {
    switch self {
    case .amber: return [4, 14]
    case .iris: return [-15, -1]
    case .cobalt: return [6, -14]
    case .dawn: return [15, -4]
    }
  }

  var name: String { ["Ambra", "Iride", "Cobalto", "Aurora"][rawValue] }
  var form: String { ["Filtratore aureo", "Freccia velata", "Cacciatore blu", "Guardiano alato"][rawValue] }
  var species: Species { [Species.grazer, .dart, .stalker, .warden][rawValue] }
  var adaptation: Gene { [Gene.antenna, .veil, .shell, .fin][rawValue] }
  var pigment: V3 {
    switch self {
    case .amber: return [1, 0.63, 0.12]
    case .iris: return [0.83, 0.29, 1]
    case .cobalt: return [0.17, 0.51, 1]
    case .dawn: return [0.19, 1, 0.72]
    }
  }

  func contains(_ point: V) -> Bool { (point - center).length <= Self.radius }
  func nest(_ index: Int) -> V {
    let a = Float(index) * 2.399963
    return center + V(cos(a), sin(a)) * 1.37
  }
}

struct ProvinceLedger: Codable, Equatable {
  enum Phase: Int, Codable {
    case resting, bloom, bleached, extinct
    var name: String { ["Quiete", "Fioritura", "Sbiancamento", "Estinzione"][rawValue] }
    var effect: String {
      ["Acqua stabile", "Recuperi energia", "Perdi energia", "Forma locale perduta"][rawValue]
    }
    var exchange: Float { [0, 1.85, -0.95, 0][rawValue] }
  }
  struct Entry: Codable, Equatable {
    var phase: Phase = .resting
    var reserve: Float = 0.61
    var founders = 0
    var births = 0
    var losses = 0
    var visits = 0
    var changed = 0
    var lastCause: Defeat?
    var residents: Int { founders + births - losses }
    func valid(_ tick: Int) -> Bool {
      guard (0...2).contains(founders), (0...100_000_000).contains(births),
        (0...100_000_000).contains(losses), (0...1).contains(reserve),
        (0...tick).contains(changed), (0...tick + 1).contains(visits)
      else { return false }
      guard (0...founders).contains(residents), (phase == .extinct) == (residents == 0)
      else { return false }
      switch phase {
      case .extinct: return reserve == 0
      case .resting: return reserve > 0.3 && reserve < 0.8
      case .bloom: return reserve > 0.64
      case .bleached: return reserve < 0.5
      }
    }

    /// Hysteresis prevents repeated notices near a threshold.
    mutating func shift(_ amount: Float, tick: Int) {
      let old = phase
      reserve = min(1, max(0, reserve + amount))
      if residents == 0 { reserve = 0; phase = .extinct }
      else if reserve <= 0.3 { phase = .bleached }
      else if reserve >= 0.8 { phase = .bloom }
      else if phase == .bleached && reserve >= 0.5 || phase == .bloom && reserve <= 0.64 {
        phase = .resting
      }
      if phase != old { changed = tick }
    }
  }

  var records = Array(repeating: Entry(), count: Province.allCases.count)
  var inside: Province?
  var arrived = 0

  subscript(_ zone: Province) -> Entry {
    get { records[zone.rawValue] }
    set { records[zone.rawValue] = newValue }
  }

  func valid(in w: World) -> Bool {
    guard records.count == Province.allCases.count, (0...w.tick).contains(arrived),
      records.allSatisfy({ $0.valid(w.tick) }), w.player.province == nil
    else { return false }
    var living = Array(repeating: 0, count: records.count)
    for animal in w.animals.dropFirst() {
      guard let zone = animal.province else { continue }
      guard animal.kind == zone.species, zone.contains(animal.home),
        animal.dna[zone.adaptation] > zone.species.genome[zone.adaptation]
      else { return false }
      if animal.hp > 0 { living[zone.rawValue] += 1 }
    }
    return Province.allCases.allSatisfy { self[$0].residents == living[$0.rawValue] }
  }

  mutating func advance(_ dt: Float, field: PelagicWeather, hero: V, tick: Int) {
    var here: Province?
    for zone in Province.allCases {
      if zone.contains(hero) { here = zone }
      guard self[zone].phase != .extinct else { continue }
      let growth: Float = self[zone].residents == 2 ? 0.011 : 0.005
      let food = field.shoal(at: zone.center) * 0.31
      let harm = field.storm(at: zone.center) * 0.38
      self[zone].shift((growth + food - harm) * dt, tick: tick)
    }
    if here != inside {
      inside = here
      arrived = tick
      if let here { self[here].visits += 1 }
    }
  }
}

extension Animal {
  /// One native trait is fixed. Other acquired traits still compete for the
  /// remaining accessory slot. Never take away the species' base organs.
  mutating func settle(_ zone: Province, site: V, move: Bool) {
    province = zone
    home = site
    if move { pos = site }
    let base = kind.genome
    guard dna[zone.adaptation] == base[zone.adaptation] else { return }
    if dna.total >= base.total + 2 {
      guard let spare = Gene.allCases.first(where: { dna[$0] > base[$0] }) else { return }
      dna.ranks[spare.rawValue] -= 1
      if spare == .shell, let old = temperament?.insulation {
        temperament?.insulation = min(old, dna[.shell] * 0.35)
      }
      if spare == .fin && dna[.fin] == 0 { temperament?.sidestep = nil }
    }
    dna.ranks[zone.adaptation.rawValue] += 1
  }
}

extension World {
  /// Retrofitting an old save must not teleport living creatures, displace
  /// a grapple or consume the position/food PRNG. Small isolated encounters
  /// without a whole ecosystem have no founding population.
  mutating func surveyCoast() {
    guard regions == nil, animals.count >= 25 else { return }
    var ledger = ProvinceLedger()
    for zone in Province.allCases {
      let candidates = animals.indices.dropFirst().filter {
        animals[$0].kind == zone.species && animals[$0].hp > 0
      }.sorted { a, b in
        let x = (animals[a].pos - zone.center).length
        let y = (animals[b].pos - zone.center).length
        return x == y ? a < b : x < y
      }
      for i in candidates.prefix(2) {
        animals[i].settle(zone, site: zone.nest(i), move: tick <= 1)
        ledger[zone].founders += 1
      }
      ledger[zone].shift(0, tick: tick)
    }
    regions = ledger
  }

  mutating func tendCoast(_ dt: Float) {
    if regions == nil { surveyCoast() }
    guard regions != nil else { return }
    let field = pelagic
    let pos = player.pos
    regions?.advance(dt, field: field, hero: pos, tick: tick)
    guard let atlas = regions else { return }
    for i in animals.indices where animals[i].hp > 0 {
      let location = animals[i].pos
      guard let zone = Province.allCases.first(where: { $0.contains(location) }) else { continue }
      let native: Float = animals[i].province == zone ? 1.1 : 0
      let rate = atlas[zone].phase.exchange + native
      if rate != 0 { animals[i].energy = min(100, max(0, animals[i].energy + dt * rate)) }
    }
  }

  mutating func mournNative(_ index: Int, _ cause: Defeat?) {
    guard let zone = animals[index].province, var local = regions?[zone], local.residents > 0 else { return }
    local.losses += 1
    local.lastCause = cause
    local.shift(-0.39, tick: tick)
    regions?[zone] = local
  }

  /// Losing the last native closes the local genealogy permanently. The
  /// general species can still recolonise through the normal food web.
  func districtForBirth(_ i: Int) -> Province? {
    guard let zone = animals[i].province, let local = regions?[zone], local.residents > 0
    else { return nil }
    return zone
  }

  func maySettle(_ i: Int) -> Bool {
    guard let zone = districtForBirth(i) else { return true }
    guard (zone.nest(i) - player.pos).length > 7 else { return false }
    return animals.contains {
      $0.province == zone && $0.hp > 0 && $0.energy >= 30 && ($0.temperament?.age ?? 0) >= 5
    }
  }

  var provinceNotice: String? {
    guard let atlas = regions else { return nil }
    if let zone = Province.allCases.first(where: {
      let local = atlas[$0]
      return local.phase == .extinct && local.founders > 0 && tick - local.changed < 210
    }) {
      return zone.form + " · Estinzione locale"
    }
    guard let zone = atlas.inside else { return nil }
    let local = atlas[zone]
    if tick - max(atlas.arrived, local.changed) >= 210 && local.phase != .bleached { return nil }
    return zone.name + " · " + local.phase.effect
  }
}

extension World {
  /// In a healthy rosette, filter feeders mimic the luminous stamens.
  /// Wild hunters lose them even on contact. Bleaching exposes the shoal.
  func shelteredInAmber(_ a: Animal) -> Bool {
    guard a.province == .amber, Province.amber.contains(a.pos),
      let bed = regions?[.amber] else { return false }
    return bed.phase == .resting || bed.phase == .bloom
  }

  func filterPath(_ i: Int) -> V {
    let a = animals[i]
    let center = Province.amber.center
    let theta = clock * 0.33 + Float(i) * 1.31
    var bud = center + V(cos(theta), sin(theta)) * 1.54
    var shortest: Float = 2.8
    for p in activeFood where (p - center).length < 2.65 {
      let d = (p - a.pos).length
      if d < shortest { shortest = d; bud = p }
    }
    return (bud - a.pos).limited(1)
  }
}
