import XCTest

@testable import GenesisCore

final class SeedGuideTests: XCTestCase {
  private func specimen(_ food: [V]) -> World {
    var w = World(seed: 273)
    w.animals = [w.player]
    w.food = food
    w.animals[0].energy = 0
    return w
  }

  func testWarningBeforeExhaustionAndExit() {
    var w = specimen([[1.1, 0]])
    w.animals[0].energy = 22
    XCTAssertNil(w.seedGuide)
    w.animals[0].energy = 21.99
    XCTAssertEqual(w.seedGuide?.direction, "destra")
    for _ in 0..<45 {
      _ = w.step(Input(move: [1, 0]))
      if w.mass > 0 { break }
    }
    XCTAssertEqual(w.mass, 1)
    XCTAssertNil(w.seedGuide)
    w.animals[0].hp = 0
    w.animals[0].energy = 0
    XCTAssertNil(w.seedGuide)
  }

  func testBearingAndTieOrderAfterLoad() throws {
    let w = specimen([[-1, -1], [1, 1], [2, 0]])
    let before = try Archive.pack(w)
    let guide = try XCTUnwrap(w.seedGuide)
    XCTAssertEqual(guide.degrees, -135, accuracy: 0.001)
    XCTAssertEqual(guide.direction, "in alto a sinistra")
    XCTAssertEqual(guide.bearing.length, 1, accuracy: 0.001)
    XCTAssertEqual(guide.distance, sqrt(2), accuracy: 0.001)
    XCTAssertEqual(Archive.restore(before)?.seedGuide, guide)
    XCTAssertEqual(try Archive.pack(w), before)
  }

  func testLimitedByActualVisibilityAndSensors() {
    var w = specimen([[0, -5]])
    var sea = Abyss()
    sea.descend(1, 10, clock: 0)
    w.abyss = sea
    XCTAssertNil(w.seedGuide)
    w.animals[0].dna.ranks[Gene.antenna.rawValue] = 1
    XCTAssertEqual(w.seedGuide?.point, [0, -5])
    w.food = []
    XCTAssertNil(w.seedGuide)
  }

  func testSegmentThroughVentRejectsCloserSeed() {
    var w = specimen([[10, 5], [5, 11]])
    w.animals[0].pos = [5, 5]
    XCTAssertEqual(w.seedGuide?.point, [5, 11])
    w.animals[0].vel = [5, 0]
    XCTAssertNil(w.seedGuide)
  }

  func testNeverPointThroughTitanField() {
    var w = specimen([[6, 0], [0, -6.2]])
    var sea = Abyss()
    sea.giant = Colossus(kind: .ancient, center: [4, 0], yaw: 0, age: 1)
    w.abyss = sea
    XCTAssertEqual(w.seedGuide?.point, [0, -6.2])
    sea.giant?.age = 3.5
    w.abyss = sea
    XCTAssertEqual(w.seedGuide?.point, [0, -6.2])
    sea.giant = Colossus(kind: .mother, center: [4, 0], yaw: 0, age: 8)
    w.abyss = sea
    XCTAssertEqual(w.seedGuide?.point, [6, 0])
  }

  func testTransverseAttackAndImmediateThreat() {
    var w = specimen([[4, 0], [0, -5]])
    var hunter = Animal(.frenzy, [2, 1.4])
    hunter.discharge = Discharge(axis: [0, -1])
    w.animals.append(hunter)
    XCTAssertEqual(w.seedGuide?.point, [0, -5])
    w.animals[1].discharge = Discharge(axis: (-hunter.pos).unit)
    XCTAssertNil(w.seedGuide)
  }
}
