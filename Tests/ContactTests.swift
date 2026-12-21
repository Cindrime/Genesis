import XCTest

@testable import GenesisCore

final class ContactTests: XCTestCase {
  private func arena(_ pos: V) -> World {
    var w = World(seed: 88)
    w.animals = [w.player, Animal(.stalker, pos)]
    w.food = []
    return w
  }

  func testOrientedClearanceAndGrazingSlide() {
    var w = arena([0.85, 0])
    let sum = w.player.size + w.animals[1].size
    w.animals[0].vel = [2, 1]
    w.animals[1].vel = [-1, -2]
    w.separateMantles()
    let d = w.animals[1].pos - w.player.pos
    XCTAssertEqual(d.length, 0.85, accuracy: 0.0001)
    w.animals[1].yaw = .pi / 2
    w.separateMantles()
    XCTAssertGreaterThan((w.animals[1].pos - w.player.pos).length, 0.6 * sum)
    XCTAssertEqual(w.player.vel.y, 1)
    XCTAssertEqual(w.animals[1].vel.y, -2)
    XCTAssertLessThan(w.player.vel.x, w.animals[1].vel.x)
    XCTAssertLessThan(w.player.bend, 0)
    XCTAssertEqual(w.player.hp, 100)
  }

  func testCoincidentBodiesSeparateAtBoundaryAndReplay() throws {
    for point in [V.zero, V(22, 0), V(0, -22)] {
      var w = arena(point)
      w.animals[0].pos = point
      var copy = try XCTUnwrap(Archive.restore(Archive.pack(w)))
      for _ in 0..<4 {
        w.separateMantles()
        copy.separateMantles()
      }
      XCTAssertEqual(try Archive.pack(w), try Archive.pack(copy))
      XCTAssertGreaterThan((w.animals[1].pos - w.player.pos).length, 0.7)
      XCTAssertTrue(w.animals.allSatisfy { $0.pos.length <= 22.001 })
    }
  }

  func testOutwardMomentumAndDeadBodies() {
    var w = arena([0.2, 0])
    w.animals[1].vel = [2, 1]
    w.separateMantles()
    XCTAssertEqual(w.animals[1].vel, [2, 1])
    XCTAssertEqual(w.player.vel, .zero)
    let p = w.player.pos
    w.animals[1].hp = 0
    w.animals[1].pos = p
    w.separateMantles()
    XCTAssertEqual(w.player.pos, p)
  }

  func testNurseryTrailGivesTheLarvaPriority() {
    var w = arena([0.38, 0])
    w.animals[1].vel = [-1, 0]
    w.separateMantles(protectingLarva: true)
    XCTAssertEqual(w.player.pos, .zero)
    XCTAssertEqual(w.player.vel, .zero)
    XCTAssertEqual(w.player.bend, 0)
    XCTAssertGreaterThan(w.animals[1].pos.x, 0.7)
    w = World(seed: 2149)
    for i in 0..<360 { _ = w.step(Input(move: i < 120 ? [0, -1] : .zero)) }
    XCTAssertGreaterThanOrEqual(w.mass, 4)
    XCTAssertEqual(w.player.hp, 100)
  }
}
