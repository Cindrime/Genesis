import XCTest
@testable import GenesisCore

final class PhysiologyTests: XCTestCase {
  private func pond(_ genes: [Gene] = []) -> World {
    var w = World(seed: 812)
    w.animals = [w.player]
    w.mass = 1000
    w.kills = 5
    w.food = []
    for gene in genes { XCTAssertTrue(w.evolve(gene)) }
    return w
  }

  func testBodyFramePersistsThroughHealingMoltAndSave() throws {
    var w = pond([.tendril, .repair])
    w.animals[0].yaw = .pi / 2
    w.hurt(0, 30, [0, -2])
    let injured = try XCTUnwrap(w.player.physiology)
    XCTAssertEqual(injured.scars.count, 1)
    XCTAssertEqual(injured.scars[0].side, -1)
    XCTAssertEqual(injured.scars[0].t, 0.5, accuracy: 0.0001)
    XCTAssertEqual(injured.loss(side: -1), 1, accuracy: 0.0001)
    XCTAssertEqual(injured.loss(side: 1), 0)
    w.hurt(0, 30, [0, 2])
    XCTAssertEqual(w.player.physiology, injured, "Immunity suppresses both scar and amputation")
    for _ in 0..<399 { w.recover(0, 1 / 60) }
    XCTAssertEqual(w.player.physiology?.leftLoss, 0)
    XCTAssertTrue(w.evolve(.antenna))
    let copy = try XCTUnwrap(Archive.restore(Archive.pack(w)))
    XCTAssertEqual(copy.player.physiology?.scars, injured.scars)
    XCTAssertEqual(copy.player.physiology, w.player.physiology)
    XCTAssertNil(copy.ancestor(0)?.player.physiology)
  }

  func testFeedingAndKillTravelBeyondMotionAndSurviveReload() throws {
    var w = pond()
    w.food = [w.player.pos]
    XCTAssertTrue(w.step(Input()).contains(.feed))
    w.food = []
    for _ in 0..<45 { _ = w.step(Input()) }
    XCTAssertNotEqual(w.player.action, .feed)
    let digest = try XCTUnwrap(w.player.physiology).digestion
    XCTAssertEqual(digest, 0.4555, accuracy: 0.002)
    var copy = try XCTUnwrap(Archive.restore(Archive.pack(w)))
    XCTAssertEqual(copy.player.physiology, w.player.physiology)
    for _ in 0..<60 { _ = copy.step(Input()) }
    XCTAssertEqual(copy.player.physiology?.digestion, 0)
    copy.animals.append(Animal(.grazer, copy.player.pos + [0, -1]))
    copy.attack(0)
    XCTAssertEqual(copy.animals[1].hp, 0)
    XCTAssertGreaterThan(copy.player.physiology?.digestion ?? 0, 0)
    XCTAssertEqual(copy.player.action, .bite)
  }

  func testEnergyReservesBoundRegrowthAndRepairAcceleratesIt() throws {
    var damaged = pond([.tendril])
    damaged.hurt(0, 36, [1, 0])
    var repaired = damaged
    XCTAssertTrue(repaired.evolve(.repair))
    for _ in 0..<120 {
      damaged.recover(0, 1 / 60)
      repaired.recover(0, 1 / 60)
    }
    let natural = try XCTUnwrap(damaged.player.physiology)
    let stronger = try XCTUnwrap(repaired.player.physiology)
    XCTAssertLessThan(stronger.leftLoss, natural.leftLoss)
    XCTAssertEqual(repaired.player.energy, 100 - 4 * (1 - stronger.leftLoss), accuracy: 0.001)
    repaired.animals[0].energy = 22.125
    repaired.recover(0, 5)
    XCTAssertEqual(repaired.player.energy, 22)
    let paused = try XCTUnwrap(repaired.player.physiology)
    XCTAssertEqual(stronger.leftLoss - paused.leftLoss, 0.03125, accuracy: 0.0001)
    repaired.recover(0, 5)
    XCTAssertEqual(repaired.player.physiology?.leftLoss, paused.leftLoss)
    repaired.animals[0].energy = 35
    repaired.recover(0, 5)
    XCTAssertEqual(repaired.player.physiology?.leftLoss, 0)
  }

  func testArmLengthChangesPhysicalReachAndGrasp() {
    var w = pond([.tendril])
    w.animals.append(Animal(.warden, [0, -2.35]))
    XCTAssertEqual(w.attackTargets(0, charge: 0).count, 1)
    let intact = w.player.physicalRange(0)
    w.hurt(0, 30, [1, 0])
    XCTAssertEqual(w.player.physicalRange(0), intact - 0.34, accuracy: 0.0001)
    XCTAssertTrue(w.attackTargets(0, charge: 0).isEmpty)
    w.animals[0].immunity = 0
    w.hurt(0, 30, [-1, 0])
    XCTAssertEqual(w.player.workingTendrils, 0)
    w.animals[1].pos = [0, -1]
    w.attack(0)
    XCTAssertEqual(w.player.action, .bite)
    XCTAssertNil(w.heldPrey)
    XCTAssertNil(w.animals[1].wounds?.tether)
    XCTAssertLessThan(w.animals[1].vel.y, 0)
  }

  func testPullingAttackLeavesScarOnCorrectFlank() throws {
    var w = pond()
    w.animals.append(Animal(.stalker, [-1, 0]))
    w.attack(1)
    XCTAssertLessThan(w.player.vel.x, 0)
    let scar = try XCTUnwrap(w.player.physiology?.scars.first)
    XCTAssertEqual(scar.side, -1)
    XCTAssertEqual(w.player.physiology?.leftLoss, 0)
  }

  func testExertionRisesQuicklyAndRecoversGradually() throws {
    var w = pond()
    for _ in 0..<12 { _ = w.step(Input(move: [0, -1], dash: true)) }
    let fast = try XCTUnwrap(w.player.physiology).effort
    XCTAssertGreaterThan(fast, 0.65)
    for _ in 0..<24 { _ = w.step(Input()) }
    let slowing = try XCTUnwrap(w.player.physiology).effort
    XCTAssertGreaterThan(slowing, 0.3)
    for _ in 0..<180 { _ = w.step(Input()) }
    XCTAssertLessThan(w.player.physiology?.effort ?? 1, 0.03)
  }

  func testBoundedScarsAndInvalidRecords() throws {
    var a = Animal(.genesis, .zero)
    a.registerImpact(10, source: [-1, 0])
    let first = try XCTUnwrap(a.physiology?.scars.first)
    a.registerImpact(10, source: [-1, 0])
    XCTAssertEqual(a.physiology?.scars.count, 1)
    XCTAssertGreaterThan(a.physiology?.scars.first?.severity ?? 0, first.severity)
    for i in 0..<100 {
      a.registerImpact(10, source: [cos(Float(i)), sin(Float(i))])
    }
    XCTAssertEqual(a.physiology?.scars.count, Physiology.scarLimit)
    XCTAssertTrue(a.physiology?.valid == true)
    var w = pond()
    for invalid in [
      Physiology(effort: -0.02), Physiology(digestion: 1.01),
      Physiology(leftLoss: 2), Physiology(rightLoss: -1),
      Physiology(scars: [.init(side: 0, t: 0.5, severity: 1)]),
      Physiology(scars: [.init(side: 1, t: 1, severity: 1)]),
      Physiology(scars: [.init(side: 1, t: 0.5, severity: 0)]),
      Physiology(scars: Array(repeating: first, count: Physiology.scarLimit + 1)),
    ] {
      w.animals[0].physiology = invalid
      XCTAssertNil(Archive.restore(try Archive.pack(w)))
    }
  }
}
