import XCTest
@testable import GenesisCore

final class ProvinceTests: XCTestCase {
  private func stock(_ zone: Province, _ world: World) -> [Int] {
    world.animals.indices.filter { world.animals[$0].province == zone && world.animals[$0].hp > 0 }
  }

  private func specimen() -> World {
    var w = World(seed: 1291)
    w.surveyCoast()
    w.updateEcology(0)
    return w
  }

  func testFoundersAndOldSaveAttachWithoutTeleportOrRandomDraws() throws {
    let w = specimen()
    XCTAssertTrue(w.regions?.valid(in: w) == true)
    for zone in Province.allCases {
      XCTAssertEqual(stock(zone, w).count, 2)
      for i in stock(zone, w) {
        let a = w.animals[i]
        XCTAssertEqual(a.kind, zone.species)
        XCTAssertEqual(a.dna[zone.adaptation], 1)
        XCTAssertTrue(zone.contains(a.pos))
        XCTAssertEqual(a.home, a.pos)
      }
    }
    var old = World(seed: 55)
    old.tick = 591
    let seed = old.seed
    let positions = old.animals.map(\.pos)
    var resumed = try XCTUnwrap(Archive.restore(Archive.pack(old)))
    XCTAssertNil(resumed.regions)
    resumed.surveyCoast()
    XCTAssertEqual(resumed.seed, seed)
    XCTAssertEqual(resumed.animals.map(\.pos), positions)
    XCTAssertTrue(resumed.regions?.valid(in: resumed) == true)
    try XCTAssertNotNil(Archive.restore(Archive.pack(resumed)))
  }

  func testEndemicBirthRequiresSurvivorAndFreeNursery() throws {
    var w = specimen()
    let ids = stock(.amber, w)
    let parent = ids[1], vacancy = ids[0]
    w.hurt(vacancy, 800, .zero, cause: .vent)
    XCTAssertEqual(w.regions?[.amber].residents, 1)
    XCTAssertEqual(w.regions?[.amber].phase, .bleached)
    XCTAssertFalse(w.maySettle(vacancy))
    w.updateEcology(6)
    w.animals[0].pos = Province.amber.center
    XCTAssertFalse(w.maySettle(vacancy))
    w.animals[0].pos = .zero
    XCTAssertTrue(w.maySettle(vacancy))
    w.reproduce(vacancy, at: [-12,9])
    let newborn = w.animals[vacancy]
    XCTAssertEqual(newborn.temperament?.lineage, w.animals[parent].temperament?.lineage)
    XCTAssertEqual(newborn.temperament?.generation, 1)
    XCTAssertEqual(newborn.province, .amber)
    XCTAssertTrue(Province.amber.contains(newborn.pos))
    XCTAssertGreaterThan(newborn.dna[.antenna], 0)
    XCTAssertEqual(w.regions?[.amber].births, 1)
    XCTAssertEqual(w.regions?[.amber].residents, 2)
    try XCTAssertNotNil(Archive.restore(Archive.pack(w)))
  }

  func testPermanentLocalExtinctionSurvivesOrdinaryImmigration() throws {
    var w = specimen()
    let ids = stock(.iris, w)
    for i in ids { w.hurt(i, 1000, .zero, cause: .attack(.genesis)) }
    XCTAssertEqual(w.regions?[.iris].phase, .extinct)
    XCTAssertTrue(w.provinceNotice?.contains("Estinzione") == true)
    var resumed = try XCTUnwrap(Archive.restore(Archive.pack(w)))
    for i in ids { resumed.reproduce(i, at: [-13,9]) }
    XCTAssertTrue(stock(.iris, resumed).isEmpty)
    XCTAssertTrue(ids.allSatisfy { resumed.animals[$0].kind == .dart })
    XCTAssertEqual(resumed.regions?[.iris].losses, 2)
    XCTAssertEqual(resumed.regions?[.iris].lastCause, .attack(.genesis))
    XCTAssertEqual(resumed.regions?[.iris].residents, 0)
    XCTAssertEqual(resumed.regions?[.iris].phase, .extinct)
    XCTAssertTrue(resumed.regions?.valid(in: resumed) == true)
    try XCTAssertNotNil(Archive.restore(Archive.pack(resumed)))
  }

  func testActualStormBleachesBloomAndChangesEnergy() throws {
    var w = specimen()
    let pos = Province.amber.center
    w.animals[0].pos = pos
    w.animals[0].energy = 55
    for s in 1...34 {
      w.clock = Float(s)
      w.tick = s * 60
      w.tendCoast(1)
    }
    XCTAssertEqual(w.regions?[.amber].phase, .bloom)
    XCTAssertGreaterThan(w.player.energy, 72)
    XCTAssertEqual(w.regions?[.amber].visits, 1)
    for i in 350...489 {
      w.clock = Float(i) / 10
      w.tick = i * 6
      w.tendCoast(0.1)
    }
    XCTAssertEqual(w.regions?[.amber].phase, .bleached)
    let before = w.player.energy
    w.tendCoast(1)
    XCTAssertLessThan(w.player.energy, before)
    w.animals[0].pos = .zero
    w.tick += 1
    w.tendCoast(1)
    XCTAssertNil(w.regions?.inside)
    w.animals[0].pos = pos
    w.tick += 1
    w.tendCoast(1)
    XCTAssertEqual(w.regions?[.amber].visits, 2)
    var resumed = try XCTUnwrap(Archive.restore(Archive.pack(w)))
    for _ in 0..<90 {
      _ = w.step(Input())
      _ = resumed.step(Input())
    }
    XCTAssertEqual(try Archive.pack(w), try Archive.pack(resumed))
  }

  func testRejectsBrokenCountsAndMissingRegion() throws {
    let w = specimen()
    var bad = w
    bad.regions?.records.removeLast()
    XCTAssertNil(try Archive.restore(Archive.pack(bad)))
    bad = w
    bad.regions?[.amber].losses = Int.min
    XCTAssertNil(try Archive.restore(Archive.pack(bad)))
    bad = w
    bad.regions?[.dawn].phase = .extinct
    XCTAssertNil(try Archive.restore(Archive.pack(bad)))
    bad = w
    bad.regions = nil
    XCTAssertNil(try Archive.restore(Archive.pack(bad)))
    bad = w
    bad.animals[0].province = .cobalt
    XCTAssertNil(try Archive.restore(Archive.pack(bad)))
  }
}

extension ProvinceTests {
  func testActualPulseEliminatesOnlyLocalFormAndRestoresLedger() throws {
    var w = specimen()
    let zone = Province.amber
    let ids = stock(zone, w)
    w.animals[0].pos = zone.center + V(0, 0.79)
    w.animals[0].energy = 56
    w.mass = 10
    XCTAssertTrue(w.evolve(.volt))
    w.animals[0].play(.idle, 0.25)
    for i in 1...493 {
      w.tick = i * 6
      w.clock = Float(i) / 10
      w.tendCoast(0.1)
      if i == 280 { XCTAssertEqual(w.regions?[zone].phase, .bloom) }
    }
    XCTAssertEqual(w.regions?[zone].phase, .bleached)
    w.animals[ids[0]].pos = zone.center + V(-0.49, 0)
    w.animals[ids[1]].pos = zone.center + V(0.49, 0)
    w.attack(0)
    XCTAssertTrue(ids.allSatisfy { w.animals[$0].hp <= 0 })
    let resumed = try XCTUnwrap(Archive.restore(Archive.pack(w)))
    XCTAssertEqual(resumed.regions?[zone].phase, .extinct)
    XCTAssertEqual(resumed.regions?[zone].losses, 2)
    XCTAssertEqual(resumed.regions?[zone].lastCause, .attack(.genesis))
    XCTAssertTrue(resumed.animals.contains { $0.kind == .grazer && $0.hp > 0 })
  }

  func testDistantResidentReturnsAfterThreatGone() {
    var w = specimen()
    let i = stock(.amber, w)[0]
    let visitor = w.animals[i]
    w.animals = [w.player, visitor]
    w.animals[1].pos = visitor.home + V(8,0)
    w.think(1)
    XCTAssertEqual(w.animals[1].intent, [-1,0])
    w.animals[0].pos = w.animals[1].pos + V(-1,0)
    w.think(1)
    XCTAssertEqual(w.animals[1].action, .escape)
    XCTAssertEqual(w.animals[1].intent, [1,0])
  }

  func testPopulationLedgerMatchesEveryTurnoverInLiveWater() throws {
    var w = World(seed: 843)
    for i in 0..<4800 {
      w.animals[0].hp = 100
      w.animals[0].energy = 100
      _ = w.step(Input())
      if i.isMultiple(of: 300) {
        XCTAssertTrue(w.regions?.valid(in: w) == true)
        w = try XCTUnwrap(Archive.restore(Archive.pack(w)))
      }
    }
    XCTAssertGreaterThan(w.ecology?.births ?? 0, 0)
    XCTAssertTrue(w.regions?.valid(in: w) == true)
  }
}

extension ProvinceTests {
  func testShadedGrazersExposedWhenFlowerBleaches() {
    var w = specimen()
    let grazer = stock(.amber, w)[0]
    let attacker = w.animals.firstIndex(where: { $0.kind == .stalker })!
    w.animals[attacker].pos = w.animals[grazer].pos + V(0.33,0)
    XCTAssertTrue(w.shelteredInAmber(w.animals[grazer]))
    XCTAssertFalse(w.attackTargets(attacker, charge: 0).contains(where: { $0.id == grazer }))
    w.regions?[.amber].shift(-0.9, tick: 0)
    XCTAssertFalse(w.shelteredInAmber(w.animals[grazer]))
    XCTAssertTrue(w.attackTargets(attacker, charge: 0).contains(where: { $0.id == grazer }))
  }
}
