import XCTest

@testable import GenesisCore

final class ShoreTests: XCTestCase {
  private func coast() throws -> World {
    var w = World(seed: 230)
    w.mass = 850
    w.kills = 8
    for g: Gene in [.fin, .shell, .repair, .thorn, .fin, .volt, .tendril, .shell, .antenna] {
      XCTAssertTrue(w.evolve(g))
    }
    w.animals[0].play(.idle, 0.1)
    w.abyss = Abyss()
    w.abyss?.deepest = 165
    for titan in Titan.allCases { w.abyss?.recordEncounter(titan) }
    XCTAssertTrue(w.recordReturn())
    XCTAssertTrue(w.emerge())
    return try XCTUnwrap(Archive.restore(Archive.pack(w)))
  }

  private func pauseMolt(_ w: inout World) {
    for _ in 0..<100 where w.player.transforming { _ = w.step(Input()) }
    XCTAssertFalse(w.player.transforming)
    XCTAssertFalse(w.shore?.molting == true)
  }

  private func mature() throws -> World {
    var w = try coast()
    w.shore?.fruits = 10
    w.shore?.visited = [0, 1, 2]
    w.shore?.hunts = 1
    w.kills += 1
    for _ in 0..<3 {
      XCTAssertTrue(w.adapt())
      pauseMolt(&w)
    }
    return w
  }

  func testCulturesTravelButCannotBypassLandMilestones() throws {
    var w = try coast()
    w.mass = 0
    let all = Set(Culture.allCases)
    for c in Culture.allCases { XCTAssertNotNil(w.firstDose(c, owned: all)) }
    var p = Incubator(.echo, .amber, seed: 33)
    p.begin()
    for symbol in p.sequence { p.tap(symbol) }
    XCTAssertEqual(p.settle(&w, owned: all), 9)
    XCTAssertEqual(w.mass, 23)
    XCTAssertFalse(w.adapt())
    XCTAssertTrue(w.submerge())
    w = try XCTUnwrap(Archive.restore(Archive.pack(w)))
    XCTAssertEqual(w.incubationWait, 25)
    XCTAssertTrue(w.emerge())
    XCTAssertEqual(w.mass, 23)
    for c in Culture.allCases { XCTAssertNil(w.firstDose(c, owned: all)) }
    XCTAssertFalse(w.adapt())
  }

  func testCrossingGateAndLegacyFields() throws {
    var w = World(seed: 9)
    XCTAssertFalse(w.emerge())
    XCTAssertFalse(w.submerge())
    XCTAssertNil(w.shore)
    XCTAssertNil(w.dormantShore)
    let bytes = try Archive.pack(w)
    XCTAssertFalse(String(decoding: bytes, as: UTF8.self).contains("\"shore\""))
    w = try XCTUnwrap(Archive.restore(bytes))
    XCTAssertFalse(w.canEmerge)
    let base = try coast()
    w = base
    XCTAssertFalse(w.emerge())
    XCTAssertTrue(w.submerge())
    XCTAssertTrue(w.canEmerge)
    w.abyss?.depth = 10
    XCTAssertFalse(w.emerge())
    w.abyss?.depth = 9.99
    w.animals[0].play(.molt, 1)
    XCTAssertFalse(w.emerge())
    w.animals[0].play(.idle, 1)
    w.animals[0].hp = 0
    XCTAssertFalse(w.emerge())
    w.animals[0].hp = 80
    w.homecoming = nil
    XCTAssertFalse(w.emerge())
  }

  func testCommunitiesFreezeAndResumeAcrossSaveAndLoad() throws {
    var w = try coast()
    XCTAssertTrue(w.submerge())
    _ = w.step(Input())
    w.animals[0].pos = [3.7, -2.5]
    w.animals[0].yaw = 0.91
    let sea = w
    let encoder = JSONEncoder()
    encoder.outputFormatting = .sortedKeys
    let natives = try encoder.encode(Array(w.animals.dropFirst()))
    XCTAssertTrue(w.emerge())
    XCTAssertNil(w.ecology)
    XCTAssertNil(w.regions)
    XCTAssertEqual(w.current([1, 1]), .zero)
    let depth = w.ocean.depth
    for _ in 0..<48 { _ = w.step(Input(move: [0, -1], dive: 1)) }
    XCTAssertEqual(w.ocean.depth, depth)
    XCTAssertGreaterThan(w.shore?.fruits ?? 0, 0)
    w = try XCTUnwrap(Archive.restore(Archive.pack(w)))
    w.animals[0].pos = [0, -1.2]
    w.animals[0].hp = 72
    let land = w
    XCTAssertTrue(w.submerge())
    XCTAssertEqual(w.seed, sea.seed)
    XCTAssertEqual(w.regions, sea.regions)
    XCTAssertEqual(w.food, sea.food)
    XCTAssertEqual(w.player.pos, sea.player.pos)
    XCTAssertEqual(w.player.yaw, sea.player.yaw)
    XCTAssertEqual(try encoder.encode(Array(w.animals.dropFirst())), natives)
    XCTAssertEqual(w.player.hp, 72)
    w = try XCTUnwrap(Archive.restore(Archive.pack(w)))
    XCTAssertTrue(w.emerge())
    XCTAssertEqual(w.food, land.food)
    XCTAssertEqual(w.seed, land.seed)
    XCTAssertEqual(w.player.pos, land.player.pos)
    XCTAssertEqual(w.shore?.fruits, land.shore?.fruits)
    XCTAssertEqual(
      try encoder.encode(Array(w.animals.dropFirst())),
      try encoder.encode(Array(land.animals.dropFirst())))
    w.animals[0].pos = Shore.pools[2]
    XCTAssertFalse(w.submerge())
    XCTAssertFalse(w.tendNest())
  }

  func testAdaptationsSpendBiomassOnlyAfterFieldMilestones() throws {
    var w = try coast()
    let history = w.history
    let dna = w.player.dna
    w.mass = 2
    w.shore?.fruits = 3
    XCTAssertFalse(w.adapt())
    XCTAssertEqual(w.mass, 2)
    w.mass = 12
    w.shore?.fruits = 2
    XCTAssertFalse(w.adapt())
    w.shore?.fruits = 3
    XCTAssertTrue(w.adapt())
    XCTAssertEqual(w.mass, 9)
    XCTAssertFalse(w.adapt())
    XCTAssertFalse(w.submerge())
    w = try XCTUnwrap(Archive.restore(Archive.pack(w)))
    XCTAssertTrue(w.player.transforming)
    XCTAssertTrue(w.shore?.molting == true)
    pauseMolt(&w)
    w.shore?.fruits = 7
    XCTAssertFalse(w.adapt())
    w.animals[0].pos = Shore.pools[1]
    _ = w.step(Input())
    XCTAssertTrue(w.adapt())
    XCTAssertEqual(w.mass, 6)  // one amber fruit at the oasis
    pauseMolt(&w)
    w.shore?.fruits = 10
    w.shore?.visited = [0, 1, 3]
    XCTAssertFalse(w.adapt())
    w.shore?.hunts = 1
    w.kills += 1
    XCTAssertTrue(w.adapt())
    pauseMolt(&w)
    XCTAssertFalse(w.adapt())
    XCTAssertEqual(w.player.dna, dna)
    XCTAssertEqual(w.history, history)
    XCTAssertEqual(w.shore?.adaptation, 3)
    XCTAssertNotNil(Archive.restore(try Archive.pack(w)))
  }

  func testBreathingLocomotionAndCorrosion() throws {
    var soft = try coast()
    var armored = try mature()
    let site = V(-18, 0)
    soft.animals[0].pos = site
    armored.animals[0].pos = site
    for _ in 0..<36 {
      _ = soft.step(Input(move: [0, -1]))
      _ = armored.step(Input(move: [0, -1]))
    }
    XCTAssertGreaterThan(armored.player.vel.length, 1.6 * soft.player.vel.length)
    XCTAssertGreaterThan(try XCTUnwrap(armored.shore?.oxygen), try XCTUnwrap(soft.shore?.oxygen))
    armored.shore?.oxygen = 50
    _ = armored.step(Input())
    XCTAssertGreaterThan(armored.shore?.oxygen ?? 0, 50)
    soft.animals[0].pos = Shore.hazards[0]
    armored.animals[0].pos = Shore.hazards[0]
    _ = soft.step(Input())
    _ = armored.step(Input())
    XCTAssertTrue(soft.shoreGuide?.danger == true)
    XCTAssertGreaterThan(armored.player.hp, soft.player.hp)
    soft.animals[0].pos = Shore.pools[4]
    soft.shore?.oxygen = 12
    _ = soft.step(Input())
    XCTAssertGreaterThan(soft.shore?.oxygen ?? 0, 12)
    XCTAssertEqual(soft.shore?.visited, [0, 4])
    XCTAssertTrue(soft.shoreObjective.contains("Respira"))
  }

  func testAsphyxiaDeathAndMarineHatch() throws {
    var w = try coast()
    XCTAssertTrue(w.submerge())
    XCTAssertTrue(w.tendNest())
    XCTAssertTrue(w.tendNest())
    var sounds = [Sound]()
    w.incubate(BroodEgg.duration, &sounds)
    XCTAssertTrue(w.family?.eggs.first?.ripe == true)
    let sea = w
    XCTAssertTrue(w.emerge())
    w.animals[0].pos = [-18, 0]
    w.animals[0].hp = 0.01
    w.shore?.oxygen = 0
    _ = w.step(Input())
    XCTAssertTrue(w.dead)
    XCTAssertEqual(w.defeat, .suffocation)
    XCTAssertFalse(w.submerge())
    w = try XCTUnwrap(Archive.restore(Archive.pack(w)))
    let heir = try XCTUnwrap(w.hatch(0))
    XCTAssertNil(heir.shore)
    XCTAssertNil(heir.dormantShore)
    XCTAssertNil(heir.homecoming)
    XCTAssertEqual(heir.food, sea.food)
    XCTAssertEqual(heir.player.pos, sea.family?.nest)
    XCTAssertEqual(heir.animals.count, sea.animals.count)
    XCTAssertNotNil(Archive.restore(try Archive.pack(heir)))
  }

  func testAlphaCuePulseEscapeAndInterruptedRooting() throws {
    var w = try mature()
    w.animals[1].cooldown = 10
    w.animals[0].pos = Shore.nest + [0, 3.8]
    XCTAssertTrue(w.step(Input()).contains(.ancientWarning))
    XCTAssertEqual(w.shore?.windup, Shore.chargeTime)
    XCTAssertEqual(w.player.hp, 100)
    w.shore?.windup = 0.01
    var dodge = try XCTUnwrap(Archive.restore(Archive.pack(w)))
    dodge.animals[0].pos = Shore.nest + [0, 5]
    _ = dodge.step(Input())
    XCTAssertEqual(dodge.player.hp, 100)
    _ = w.step(Input())
    XCTAssertLessThan(w.player.hp, 100)
    XCTAssertEqual(w.shore?.windup, 0)
    w.animals[0].pos = Shore.nest
    w.animals[0].vel = .zero
    w.hurt(1, 500, .zero, cause: .attack(.genesis))
    _ = w.step(Input())
    XCTAssertTrue(w.shore?.alphaDefeated == true)
    XCTAssertGreaterThan(w.shore?.roots ?? 0, 0)
    w.animals[0].pos = Shore.nest + [0, 3.5]
    _ = w.step(Input())
    XCTAssertEqual(w.shore?.roots, 0)
    w.animals[0].pos = Shore.nest
    for _ in 0..<185 { _ = w.step(Input()) }
    XCTAssertTrue(w.shore?.settled == true)
    XCTAssertTrue(w.shoreObjective.contains("nido"))
  }

  func testInconsistentShoreOrFrozenCommunityRejected() throws {
    let source = try coast()
    var w = source
    w.shore?.oxygen = 101
    XCTAssertNil(Archive.restore(try Archive.pack(w)))
    w = source
    w.shore?.visited = [0, 5]
    XCTAssertNil(Archive.restore(try Archive.pack(w)))
    w = source
    w.shore?.adaptation = 3
    XCTAssertNil(Archive.restore(try Archive.pack(w)))
    w = source
    w.shore?.roots = 1
    XCTAssertNil(Archive.restore(try Archive.pack(w)))
    w = source
    w.shore?.alphaDefeated = true
    XCTAssertNil(Archive.restore(try Archive.pack(w)))
    w = source
    w.shore?.windup = 1.55
    XCTAssertNil(Archive.restore(try Archive.pack(w)))
    w = source
    w.dormantShore = w.shore
    XCTAssertNil(Archive.restore(try Archive.pack(w)))
    w = source
    w.food.removeLast()
    XCTAssertTrue(w.submerge())
    XCTAssertNil(Archive.restore(try Archive.pack(w)))
    w = source
    w.homecoming = nil
    XCTAssertNil(Archive.restore(try Archive.pack(w)))
  }

  #if DEBUG
    func testPilotFromLandingThroughThreeMoltsAndSettlement() throws {
      var w = try Pilot.sample()
      XCTAssertTrue(w.emerge())
      var stages = [Int]()
      var battled = false
      for frame in 0..<3600 {
        if w.canAdapt {
          XCTAssertTrue(w.adapt())
          stages.append(try XCTUnwrap(w.shore).adaptation)
        }
        _ = w.step(Pilot.next(w))
        if frame % 120 == 0 { w = try XCTUnwrap(Archive.restore(Archive.pack(w))) }
        if w.animals[1].hp < 100 { battled = true }
        if w.dead || w.shore?.settled == true { break }
      }
      let land = try XCTUnwrap(w.shore)
      XCTAssertEqual(stages, [1, 2, 3])
      XCTAssertTrue(battled)
      XCTAssertTrue(land.alphaDefeated)
      XCTAssertTrue(land.settled)
      XCTAssertGreaterThanOrEqual(land.visited.count, 3)
      XCTAssertGreaterThanOrEqual(land.fruits, 10)
      XCTAssertGreaterThan(land.oxygen, 0)
      XCTAssertFalse(w.dead)
      XCTAssertEqual(Archive.restore(try Archive.pack(w))?.shore?.settled, true)
    }
  #endif
}
