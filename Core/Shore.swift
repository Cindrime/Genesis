import Foundation

/// A margin between two habitats. Only one community advances at a time.
/// The traveller's health, genes, wounds and food reserves always travel together.
struct Shore: Codable {
  static let pools: [V] = [[0, 0], [9, -7], [-8, -11], [-9, 9], [10, 11]]
  static let hazards: [V] = [[4, -4], [-3, -7], [-11, 2], [6, 5]]
  static let poolRadius: Float = 2.45
  static let hazardRadius: Float = 1.65
  static let nest: V = [1, -17]
  static let shockRadius: Float = 4.1
  static let chargeTime: Float = 1.4
  static let rootRadius: Float = 2.3
  static let rootTime: Float = 3

  // Keep the resident slots stable. The alpha owns slot one for the entire visit.
  static let residents: [(Species, V)] = [
    (.frenzy, nest), (.grazer, [-3.6, -2.5]), (.dart, [3, -6.5]),
    (.grazer, [-6, -10]), (.grazer, [7, -9]), (.dart, [-10, 6]),
    (.grazer, [7.6, 11]), (.dart, [11, 3]), (.stalker, [-5.7, 4]),
    (.stalker, [6, -11]), (.warden, [-10, -8]), (.warden, [9, 7]),
    (.stalker, [-5, -14]), (.grazer, [2, 8]), (.grazer, [14, -4]),
    (.dart, [5, 14]), (.warden, [-12, 11]),
  ]

  private var reserve: Refuge
  var adaptation = 0
  var molting = false
  var elapsed: Float = 0
  var oxygen: Float = 100
  var fruits = 0
  var hunts = 0
  private var sites = [0]
  var visited: Set<Int> {
    get { Set(sites) }
    set { sites = newValue.sorted() }
  }
  var alphaDefeated = false
  var windup: Float = 0
  var respite: Float = 0
  var roots: Float = 0
  var clutch: Clutch?
  var settled: Bool { roots >= Self.rootTime }

  var title: String {
    ["I   Emersione", "II   Polmoni", "III   Arti", "IV   Scheletro e pelle"][adaptation]
  }
  var nextOrgan: String { ["Polmoni", "Arti", "Scheletro", "Compiuto"][adaptation] }
  var cost: Int { [3, 4, 5, 0][adaptation] }
  var needsFruit: Int { [3, 7, 10, 0][adaptation] }
  var needsPools: Int { [1, 2, 3, 0][adaptation] }
  var needsHunt: Bool { adaptation == 2 && hunts == 0 }
  var milestones: Bool {
    adaptation < 3 && fruits >= needsFruit && sites.count >= needsPools && !needsHunt
  }
  var stride: Float { [0.52, 0.65, 0.93, 1.10][adaptation] }

  static func pool(at p: V) -> Int? {
    pools.firstIndex { ($0 - p).length <= poolRadius }
  }
  static func acid(at p: V) -> Bool { hazards.contains { ($0 - p).length < hazardRadius } }
  mutating func visit(_ index: Int) {
    if !sites.contains(index) {
      sites.append(index)
      sites.sort()
    }
  }

  /// The submerged reserve is validated with the exact same archive checks as the active
  /// world. It contains no nested world or second set of player stats.
  fileprivate init(fromSea world: World) {
    reserve = Refuge(world)
  }
  fileprivate mutating func exchange(with world: inout World) {
    let leaving = Refuge(world)
    reserve.load(into: &world)
    reserve = leaving
    molting = false
    elapsed = 0
    windup = 0
  }

  func dormantCommunity(_ world: World) -> World {
    var other = world
    other.shore = nil
    other.dormantShore = nil
    reserve.load(into: &other)
    return other
  }

  func valid(in w: World) -> Bool {
    guard w.shore == nil || w.dormantShore == nil,
      let done = w.homecoming, w.player.dna.stage == 3,
      (0...3).contains(adaptation), (0...100).contains(oxygen),
      (0...20_000_000).contains(elapsed), (0...100_000_000).contains(fruits),
      hunts >= 0, done.kills >= 0, done.kills <= w.kills, hunts <= w.kills - done.kills,
      (0...Self.chargeTime).contains(windup), (0...5).contains(respite),
      clutch?.valid(self, tick: w.tick) ?? true,
      (0...Self.rootTime).contains(roots), roots == 0 || (alphaDefeated && adaptation == 3),
      !molting || (w.onLand && adaptation > 0),
      !w.onLand || w.ocean.depth < 10,
      sites.count <= Self.pools.count, sites.first == 0,
      sites.allSatisfy({ Self.pools.indices.contains($0) }), sites == visited.sorted(),
      adaptation < 1 || fruits >= 3, adaptation < 2 || (fruits >= 7 && sites.count >= 2),
      adaptation < 3 || (fruits >= 10 && sites.count >= 3 && hunts >= 1),
      reserve.position.length <= 22.01, reserve.yaw.isFinite
    else { return false }
    let land = w.onLand ? w : dormantCommunity(w)
    guard land.regions == nil, land.ecology == nil,
      land.animals.count == Self.residents.count + 1,
      land.food.count == Self.crop.count,
      (land.animals[1].hp <= 0) == alphaDefeated, windup == 0 || !alphaDefeated
    else { return false }
    return zip(land.animals.dropFirst(), Self.residents).allSatisfy { a, origin in
      a.kind == origin.0 && a.home == origin.1
    }
  }

  /// Pre-existing random sequences, local forms and ecosystem pressure stay in their habitat.
  private struct Refuge: Codable {
    let animals: [Animal]
    let food: [V]
    let regions: ProvinceLedger?
    let ecology: Ecology?
    let seed: UInt64
    let position: V
    let yaw: Float

    init(_ w: World) {
      animals = Array(w.animals.dropFirst())
      food = w.food
      regions = w.regions
      ecology = w.ecology
      seed = w.seed
      position = w.player.pos
      yaw = w.player.yaw
    }

    func load(into w: inout World) {
      w.animals = [w.player] + animals
      w.food = food
      w.regions = regions
      w.ecology = ecology
      w.seed = seed
      w.landfall(at: position, yaw: yaw)
    }
  }

  /// Three nearby fruit support the first breath, then two possible routes
  /// lead to the western or eastern watering hole.
  static let crop: [V] = [
    [0, -1.7], [0, -3.3], [0, -5.1],
    [2.4, -6.7], [4.5, -7.5], [7, -7], [9, -7], [11, -9],
    [-1.6, -9.1], [-3.5, -10.4], [-5.9, -11.2], [-8.4, -11.4],
    [-9, -7], [-12, -9], [-15, -12], [-14.6, 1.2], [-8, 1],
    [3.2, 2], [8, 3], [10, 6.5], [11.4, 8.2], [10, 11.6],
    [-1.8, 4.3], [-3.4, 6.5], [-6.6, 8.4], [-9, 9], [-11.6, 7.7],
    [-5.7, 14.2], [0.4, 11], [4.6, 13.5], [14, 6], [14, -1.4],
    [7.6, -12.8], [-3.3, -14.1], [1.5, -12.3], [2, -16.7],
  ]
}

extension World {
  var onLand: Bool { shore != nil }

  var canEmerge: Bool {
    !onLand && homecoming != nil && player.dna.stage == 3 && ocean.depth < 10
      && !dead && !player.transforming
  }
  var canSubmerge: Bool {
    onLand && !dead && !player.transforming && Shore.pool(at: player.pos) == 0
  }
  var canAdapt: Bool {
    guard let shore, shore.milestones else { return false }
    return mass >= shore.cost && !dead && !player.transforming
  }

  @discardableResult
  mutating func emerge() -> Bool {
    guard canEmerge else { return false }
    clearPassage()
    if var returning = dormantShore {
      dormantShore = nil
      returning.exchange(with: &self)
      shore = returning
    } else {
      shore = Shore(fromSea: self)
      seed ^= 0x7ce5_3da6_190d_a390
      animals =
        [player]
        + Shore.residents.map { species, place in
          var resident = Animal(species, place)
          if species == .frenzy {
            resident.hp = 100
            resident.dna.ranks[Gene.shell.rawValue] = 2
            resident.dna.ranks[Gene.thorn.rawValue] = 2
            resident.dna.ranks[Gene.volt.rawValue] = 2
          }
          return resident
        }
      regions = nil
      ecology = nil
      food = Shore.crop
      landfall(at: .zero, yaw: 0)
    }
    return true
  }

  @discardableResult
  mutating func submerge() -> Bool {
    guard canSubmerge, var current = shore else { return false }
    clearPassage()
    current.exchange(with: &self)
    dormantShore = current
    shore = nil
    return true
  }

  @discardableResult
  mutating func adapt() -> Bool {
    guard canAdapt, let tier = shore else { return false }
    mass -= tier.cost
    cancelCharge()
    shore?.adaptation += 1
    shore?.molting = true
    animals[0].play(.molt, 1.6)
    return true
  }

  /// An aquatic egg always inherits its own community, including after death on land.
  mutating func restoreNatalWaters() {
    if var island = shore { island.exchange(with: &self) }
    shore = nil
    dormantShore = nil
  }

  private mutating func clearPassage() {
    if let held = heldPrey, animals.indices.contains(held.index) {
      animals[held.index].wounds?.tether = 0
    }
    releaseGrip()
    heldPrey = nil
    cancelCharge()
    focusLeft = nil
    threats = false
  }

  fileprivate mutating func landfall(at point: V, yaw: Float) {
    clearPassage()
    animals[0].pos = point
    animals[0].yaw = yaw
    animals[0].vel = .zero
    animals[0].intent = .zero
    animals[0].boost = 0
    animals[0].bend = 0
    animals[0].play(.idle, 0.1)
  }
}
