import XCTest

@testable import GenesisCore

final class DischargeTests: XCTestCase {
  private func attack() -> World {
    var w = World(seed: 62)
    w.tick = 605
    w.animals = [w.player, Animal(.frenzy, [0, -2.6])]
    w.food = []
    w.predate(1, dt: 1 / 60)
    return w
  }

  func testSignalPrecedesStrikeAndLocksBearing() throws {
    var w = attack()
    let pending = try XCTUnwrap(w.animals[1].discharge)
    XCTAssertEqual(w.incoming, 1)
    XCTAssertEqual(pending.axis, [0, 1])
    XCTAssertEqual(w.player.hp, 100)
    for _ in 0..<32 { w.predate(1, dt: 1 / 60) }
    XCTAssertEqual(w.player.hp, 100)
    XCTAssertEqual(w.incoming, 1)
    w.predate(1, dt: 1 / 60)
    XCTAssertNil(w.incoming)
    XCTAssertNil(w.animals[1].discharge)
    XCTAssertEqual(w.player.hp, 84)
    XCTAssertEqual(w.animals[1].cooldown, 1.4)
  }

  func testSidestepAvoidsDamageAndMissStillCostsRecovery() {
    var w = attack()
    w.animals[0].pos = [2.4, -2.5]
    w.animals[1].intent = [1, 0]
    XCTAssertNil(w.incoming)
    for _ in 0..<33 { w.predate(1, dt: 1 / 60) }
    XCTAssertEqual(w.player.hp, 100)
    XCTAssertEqual(w.animals[1].cooldown, 1.4)
    XCTAssertGreaterThan(w.animals[1].vel.y, 0)
  }

  func testChargedPulseRestoresAndRespectsSecondaryTargets() throws {
    var w = attack()
    w.animals.append(Animal(.dart, [0, -0.5]))
    w.animals.append(Animal(.dart, [0, -3.9]))
    for _ in 0..<18 { w.predate(1, dt: 1 / 60) }
    var resumed = try XCTUnwrap(Archive.restore(Archive.pack(w)))
    for _ in 0..<15 {
      w.predate(1, dt: 1 / 60)
      resumed.predate(1, dt: 1 / 60)
    }
    XCTAssertEqual(try Archive.pack(w), try Archive.pack(resumed))
    XCTAssertLessThan(w.animals[2].hp, 21)
    XCTAssertEqual(w.animals[3].hp, 21)
    XCTAssertEqual(w.player.hp, 84)
  }

  func testMalformedSignalStunDeathAndConcealment() throws {
    var w = attack()
    w.animals[1].discharge = Discharge(axis: [0.3, 0])
    XCTAssertNil(try Archive.restore(Archive.pack(w)))
    w = attack()
    w.animals[1].wounds = Wounds(stun: 0.1)
    w.predate(1, dt: 1 / 60)
    XCTAssertNil(w.animals[1].discharge)
    XCTAssertGreaterThan(w.animals[1].cooldown, 0)
    w = attack()
    w.hurt(1, 100, .zero)
    XCTAssertNil(w.animals[1].discharge)
    w = attack()
    w.animals[0].dna.ranks = [0, 0, 0, 0, 0, 2, 2, 0]
    w.animals[0].cooldown = -1
    XCTAssertNil(w.incoming)
    w.animals[0].pos = [0, -1.5]
    XCTAssertEqual(w.incoming, 1)
  }

  func testActualFixedStepAllowsSideDash() throws {
    var w = attack()
    var copy = w
    for tick in 0..<33 {
      _ = w.step(Input(move: [1, 0], dash: tick == 0))
      _ = copy.step(Input())
      if tick < 32 { XCTAssertEqual(copy.player.hp, 100) }
    }
    XCTAssertEqual(w.player.hp, 100)
    XCTAssertLessThan(copy.player.hp, 100)
    XCTAssertNil(w.animals[1].discharge)
    XCTAssertGreaterThan(w.animals[1].cooldown, 1)
  }
}

extension DischargeTests {
  func testLateralDashWorksThroughoutWarningAtStartingRange() {
    // Includes the gap between escaping by distance and late dash immunity.
    for delay in 0..<33 {
      for side: Float in [-1, 1] {
        var w = attack()
        for tick in 0..<33 {
          _ = w.step(Input(move: tick < delay ? .zero : [side, 0], dash: tick == delay))
        }
        XCTAssertEqual(w.player.hp, 100, "delay \(delay), side \(side)")
        XCTAssertGreaterThan(w.animals[1].cooldown, 1)
      }
    }
  }

  func testBoltHasTwoNarrowEdgesAndRejectsOppositeBearing() {
    let bolt = Discharge(axis: [0, 1])
    for sign: Float in [-1, 1] {
      XCTAssertTrue(bolt.covers([0.14 * sign, 1]))
      XCTAssertFalse(bolt.covers([0.15 * sign, 1]))
    }
    XCTAssertFalse(bolt.covers([0, -1]))
  }
}
