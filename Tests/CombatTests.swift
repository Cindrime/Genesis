import XCTest

@testable import GenesisCore

final class CombatTests: XCTestCase {
  func arena(_ genes: [Gene] = []) -> World {
    var w = World(seed: 88)
    w.animals = [w.player]
    w.food = []
    w.mass = 1000
    w.kills = 5
    for g in genes { XCTAssertTrue(w.evolve(g)) }
    return w
  }

  func testChargeReleaseAndCancel() {
    var w = arena()
    for _ in 0..<60 { _ = w.step(Input(charge: true)) }
    XCTAssertEqual(w.chargeLevel, 1)
    w.cancelCharge()
    XCTAssertFalse(w.step(Input()).contains(.bite))
    for _ in 0..<60 { _ = w.step(Input(charge: true)) }
    let pos = w.player.pos
    w.animals += [Animal(.grazer, pos + [0, 1.8]), Animal(.grazer, pos + [0, -1.8])]
    XCTAssertTrue(w.step(Input(move: [0, -1])).contains(.bite))
    XCTAssertEqual(w.animals[2].hp, 0)
    XCTAssertGreaterThan(w.animals[1].hp, 0)
    XCTAssertEqual(w.chargeLevel, 0)
    XCTAssertFalse(w.step(Input()).contains(.bite))
  }

  func testChainHitsOneAdditionalPrey() {
    var w = arena([.volt])
    w.animals += [
      Animal(.grazer, [0, -2]), Animal(.grazer, [0, -4]), Animal(.grazer, [0, -4.5]),
    ]
    w.attack(0, charge: 1)
    XCTAssertEqual(w.kills, 7)
    XCTAssertGreaterThan(w.animals[3].hp, 0)
  }

  func testParalysisAndToxinExpire() {
    var w = arena([.volt, .tendril, .thorn])
    w.animals.append(Animal(.warden, [2, 0]))
    w.attack(0)
    let hp = w.animals[1].hp
    XCTAssertGreaterThan(w.animals[1].wounds?.stun ?? 0, 0)
    let afterSpines = w.player.hp
    XCTAssertEqual(afterSpines, 82.6, accuracy: 0.01)
    w.attack(1)
    XCTAssertEqual(w.player.hp, afterSpines)
    for _ in 0..<120 { w.recover(1, 1 / 60) }
    XCTAssertLessThan(w.animals[1].hp, hp)
    XCTAssertEqual(w.animals[1].wounds?.stun, 0)
    XCTAssertEqual(w.animals[1].wounds?.poison, 0)
  }

  func testInjuryImpairsSteeringAndHeals() {
    var w = arena([.fin, .repair])
    w.hurt(0, 20, [1, 0])
    XCTAssertEqual(w.player.injury, 0.8, accuracy: 0.001)
    w.animals[0].vel = .zero
    w.animals[0].intent = [0, -1]
    w.swim(0, 1 / 60, .zero)
    XCTAssertGreaterThan(w.player.vel.x, 0)
    for _ in 0..<500 { w.recover(0, 1 / 60) }
    XCTAssertEqual(w.player.injury, 0)
  }

  func testFinSpecializationsAndChronicle() throws {
    var jet = arena([.fin])
    var sail = jet
    XCTAssertTrue(jet.evolve(.fin, fins: .jet))
    XCTAssertTrue(sail.evolve(.fin, fins: .sail))
    let cmd = Input(move: [0, -1], dash: true)
    for _ in 0..<20 {
      _ = jet.step(cmd)
      _ = sail.step(cmd)
    }
    XCTAssertGreaterThan(jet.player.vel.length, sail.player.vel.length)
    XCTAssertNotEqual(jet.player.dna.anatomy(), sail.player.dna.anatomy())
    let saved = try XCTUnwrap(Archive.restore(Archive.pack(sail)))
    XCTAssertEqual(saved.history, [.fin, .fin])
    XCTAssertEqual(saved.player.dna.finPath, .sail)
  }

  func testLegacyArchive() throws {
    let url = try XCTUnwrap(
      Bundle.module.url(forResource: "v1", withExtension: "json", subdirectory: "Fixtures"))
    var w = try XCTUnwrap(Archive.restore(Data(contentsOf: url)))
    XCTAssertEqual(w.tick, 82)
    XCTAssertEqual(w.player.dna[.fin], 1)
    XCTAssertEqual(w.chargeLevel, 0)
    for _ in 0..<30 { _ = w.step(Input(dive: 1)) }
    XCTAssertNotNil(try Archive.restore(Archive.pack(w)))
    w.kills = Int.max
    XCTAssertNil(try Archive.restore(Archive.pack(w)))
  }
}
