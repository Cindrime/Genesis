import XCTest

@testable import GenesisCore

final class FoodWebTests: XCTestCase {
  private func pond(_ residents: [Animal]) -> World {
    var w = World(seed: 518)
    w.animals = [w.player] + residents
    w.seen = Array(Set(residents.map(\.kind))).sorted { $0.rawValue < $1.rawValue }
    w.updateEcology(6)
    return w
  }

  private func school() -> World {
    pond([
      Animal(.grazer, [18, 1]), Animal(.stalker, [-14, 0]),
      Animal(.stalker, [-14, 2]), Animal(.stalker, [-14, 4]),
    ])
  }

  func testActualPulseSelectsOnlyTheExposedSpeciesAndPersists() throws {
    var w = pond([
      Animal(.dart, [0, -0.8]), Animal(.dart, [0, -1.1]), Animal(.dart, [0, -1.4]),
      Animal(.dart, [0, -1.7]), Animal(.dart, [15, 2]),
      Animal(.grazer, [-13, 1]), Animal(.grazer, [12, 0]),
    ])
    w.animals[0].dna.ranks[Gene.volt.rawValue] = 1
    w.attack(0)
    XCTAssertEqual(w.kills, 4)
    XCTAssertEqual(w.ecology?.web?[.dart].pressure.dominant, .pulse)
    XCTAssertEqual(w.ecology?.web?[.grazer].pressure.peak, 0)
    XCTAssertEqual(w.animals[5].shockFactor, 1)
    w.hurt(6, 100, .zero)
    let archive = try Archive.pack(w)
    var resumed = try XCTUnwrap(Archive.restore(archive))
    for _ in 0..<550 {
      _ = w.step(Input())
      _ = resumed.step(Input())
    }
    XCTAssertEqual(try Archive.pack(w), try Archive.pack(resumed))
    XCTAssertEqual(w.ecology?.web?[.dart].living, 2)
    XCTAssertEqual(w.foodWebSurvey.entries.first?.insulated, 1)
    XCTAssertEqual(w.animals[1].shockFactor, 0.65, accuracy: 0.001)
    XCTAssertEqual(w.animals[6].shockFactor, 1)
    XCTAssertTrue(w.foodWebNotice?.contains("scariche") == true)
    XCTAssertLessThan(w.animals[1].swimSpeed, w.animals[5].swimSpeed)
  }

  func testActualElectricGripStunsResistantPreyLess() throws {
    var w = pond([Animal(.warden, [0, -1.1]), Animal(.warden, [0, 1.1])])
    w.animals[0].dna.ranks[Gene.volt.rawValue] = 1
    w.animals[0].dna.ranks[Gene.tendril.rawValue] = 1
    w.animals[1].temperament?.insulation = 0.7
    w.attack(0)
    let full = try XCTUnwrap(w.animals[2].wounds?.stun)
    XCTAssertGreaterThan(full, 0)
    XCTAssertEqual(try XCTUnwrap(w.animals[1].wounds?.stun), full * 0.3, accuracy: 0.001)
  }

  func testLungesSelectSidestepWithEnergyCommitment() throws {
    var w = pond((1...3).map { _ in Animal(.grazer, [0, -1.3]) } + [Animal(.grazer, [8, 0])])
    for _ in 0..<3 {
      w.animals[0].cooldown = 0
      w.attack(0, charge: 1)
    }
    XCTAssertEqual(w.kills, 3)
    XCTAssertEqual(w.ecology?.web?[.grazer].pressure.dominant, .lunge)
    XCTAssertFalse(w.animals[4].canSidestep)
    w.reproduce(1, at: [0.2, -1.3])
    XCTAssertTrue(w.animals[1].canSidestep)
    XCTAssertEqual(w.animals[1].dna[.fin], 1)
    w.storedCharge = 0.55
    let before = w.animals[1].energy
    w.think(1)
    XCTAssertEqual(w.animals[1].intent, [1, 0])
    XCTAssertEqual(w.animals[1].energy, before - 6)
    XCTAssertEqual(w.animals[1].action, .escape)
    XCTAssertNil(w.sidestep(of: w.animals[1]))
    w.animals[1].rest = 0
    w.animals[1].wounds = Wounds()
    w.animals[1].wounds?.tether = 0.2
    XCTAssertNil(w.sidestep(of: w.animals[1]))
    w.animals[1].wounds = nil
    w.animals[1].pos = [0, 1.4]
    XCTAssertNil(w.sidestep(of: w.animals[1]))
  }

  func testSelectiveAdvantageAndFadingPressure() {
    var w = school()
    w.animals[4].temperament?.insulation = 0.35
    w.animals[4].dna.ranks[Gene.shell.rawValue] = 1
    let parent = w.animals[4].temperament?.lineage
    w.animals[0].dna.ranks[Gene.volt.rawValue] = 1
    for _ in 0..<6 { w.witnessAttack(2, by: 0) }
    w.hurt(2, 100, .zero)
    w.reproduce(2, at: [-12, 0])
    XCTAssertEqual(w.animals[2].temperament?.lineage, parent)
    XCTAssertEqual(w.animals[2].shockFactor, 0.3, accuracy: 0.001)
    w.animals[0].dna.ranks[Gene.volt.rawValue] = 0
    for _ in 0..<6 { w.witnessAttack(3, by: 0) }
    XCTAssertEqual(w.ecology?.web?[.stalker].pressure.dominant, .bite)
    for _ in 0..<75 { w.updateEcology(1) }
    XCTAssertEqual(w.ecology?.web?[.stalker].pressure.peak, 0)
    XCTAssertEqual(w.animals[2].shockFactor, 0.3, accuracy: 0.001)
  }

  func testExtirpationThenStaggeredReturnAndResourceRecovery() throws {
    var w = school()
    let old = Set(w.animals.compactMap { $0.temperament?.lineage })
    for i in 2...4 { w.hurt(i, 100, .zero, cause: .attack(.genesis)) }
    XCTAssertEqual(w.ecology?.web?[.stalker].nextArrival, 18)
    XCTAssertTrue(w.foodWebNotice?.contains("Scomparsa") == true)
    for _ in 0..<320 { _ = w.step(Input()) }
    let stock = try XCTUnwrap(w.ecology?.web?[.stalker])
    XCTAssertTrue(stock.absent)
    XCTAssertEqual(stock.taken, 3)
    XCTAssertEqual(stock.localLosses, 1)
    XCTAssertEqual(w.food.count, 100)
    XCTAssertEqual(w.activeFood.count, 82)
    XCTAssertEqual(w.foodWebSurvey.entries.first?.stock, stock)
    w = try XCTUnwrap(Archive.restore(Archive.pack(w)))
    for _ in 0..<780 { _ = w.step(Input()) }
    XCTAssertEqual(w.ecology?.web?[.stalker].living, 1)
    XCTAssertEqual(w.animals[2].temperament?.generation, 0)
    XCTAssertFalse(old.contains(try XCTUnwrap(w.animals[2].temperament?.lineage)))
    XCTAssertTrue(w.foodWebNotice?.contains("Nuova colonia") == true)
    XCTAssertTrue(w.activeFood.count > 82 && w.activeFood.count < 100)
    XCTAssertGreaterThan((w.animals[2].pos - w.player.pos).length, 7)
    // Keep this experiment free of new kills after immigration.
    for _ in 0..<510 {
      for i in 2...4 { w.animals[i].cooldown = 1 }
      _ = w.step(Input())
    }
    XCTAssertEqual(w.ecology?.web?[.stalker].living, 3)
    XCTAssertEqual(w.ecology?.web?[.stalker].arrivals, 3)
    XCTAssertEqual(w.activeFood.count, 100)
    XCTAssertFalse(w.ecology?.web?[.stalker].recovering ?? true)
  }

  func testBothChainsUseSameSupplyAndPreserveNursery() {
    var w = pond([
      Animal(.grazer, [12, 4]), Animal(.dart, [12, 6]),
      Animal(.stalker, [-17, 0]), Animal(.siphon, [-16, 0]),
    ])
    w.hurt(3, 100, .zero)
    w.hurt(4, 100, .zero)
    for _ in 0..<48 { w.updateEcology(0.25) }
    XCTAssertEqual(w.activeFood.count, 64)
    XCTAssertEqual(Array(w.activeFood.prefix(4)), World.germinalSeeds)
    w.food = Array(repeating: V(18, 0), count: 100)
    w.food[99] = [1, 0]
    w.animals[0].energy = 10
    XCTAssertNil(w.seedGuide)
    w.food[99] = .zero
    XCTAssertFalse(w.step(Input()).contains(.feed))
    w.food[63] = [1, 0]
    XCTAssertEqual(w.seedGuide?.point, [1, 0])
    w.food[63] = .zero
    XCTAssertTrue(w.step(Input()).contains(.feed))
  }

  func testFewerGrazersImproveSeedEnergyAndCostHuntersEnergy() {
    var w = school()
    let healthyDrain = w.animals[2].energy
    w.hurt(1, 100, .zero)
    for _ in 0..<20 { w.updateEcology(0.25) }
    XCTAssertEqual(w.seedEnergy, 22)
    XCTAssertEqual(healthyDrain - w.animals[2].energy, 5 * (1.15 + 1.6), accuracy: 0.002)
    w.animals[0].energy = 20
    w.food = [.zero]
    XCTAssertTrue(w.step(Input()).contains(.feed))
    XCTAssertEqual(w.player.energy, 42, accuracy: 0.1)
    w.hurt(2, 100, .zero)
    XCTAssertEqual(w.ecology?.web?[.stalker].nextArrival, 5)
    XCTAssertEqual(w.foodWebSurvey.entries.first { $0.kind == .stalker }?.hunger, 1)
  }

  func testHuntersPreferDietWithinSightAndCanSwitch() {
    var w = pond([Animal(.stalker, .zero), Animal(.grazer, [4, 0]), Animal(.dart, [-3, 0])])
    w.animals[0].pos = [16, 0]
    w.think(1)
    XCTAssertEqual(w.animals[1].intent, [1, 0])
    w.animals[2].pos = [12, 0]
    w.think(1)
    XCTAssertEqual(w.animals[1].intent, [-1, 0])
    w.animals[1].energy = 45
    w.food = [[0, 2]]
    w.hurt(2, 100, .zero)
    w.think(1)
    XCTAssertEqual(w.animals[1].intent, [0, 1])
  }

  func testBitesSelectFinOrVeilWithoutRewritingParents() {
    var w = pond([
      Animal(.grazer, [0, -0.8]), Animal(.grazer, [0, -0.95]),
      Animal(.grazer, [0, -1.05]), Animal(.grazer, [0, -1.15]), Animal(.grazer, [10, 0]),
    ])
    for _ in 0..<4 {
      w.animals[0].cooldown = 0
      w.attack(0)
    }
    XCTAssertEqual(w.ecology?.web?[.grazer].pressure.dominant, .bite)
    w.reproduce(1, at: [18, 0])
    XCTAssertEqual(w.animals[1].dna[.fin] + w.animals[1].dna[.veil], 1)
    XCTAssertFalse(w.animals[1].canSidestep)
    XCTAssertEqual(w.animals[5].dna.total, 0)
    XCTAssertEqual(w.foodWebSurvey.entries.first?.cause, "Ultima perdita · Il tuo attacco")
    w.ecology?.dissipate(80)
    XCTAssertEqual(w.ecology?.web?[.grazer].pressure.peak, 0)
  }

  func testLegacyArchiveAndMalformedState() throws {
    var w = school()
    XCTAssertNil(w.ecology?.web)
    let legacy = try Archive.pack(w)
    w = try XCTUnwrap(Archive.restore(legacy))
    w.hurt(2, 100, .zero)
    let modern = try Archive.pack(w)
    var text = String(decoding: modern, as: UTF8.self)
    XCTAssertTrue(text.contains("\"dormant\":0"))
    text = text.replacingOccurrences(of: "\"dormant\":0", with: "\"dormant\":600")
    XCTAssertNil(Archive.restore(Data(text.utf8)))
  }
}
