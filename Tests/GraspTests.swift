import XCTest

@testable import GenesisCore

final class GraspTests: XCTestCase {
  func testContactOnRotatedMantleAndFixedRoot() throws {
    for turn: Float in [0, 0.53, -1.32, .pi] {
      var hunter = Animal(.genesis, [-0.31, 0.8])
      hunter.dna.ranks[Gene.tendril.rawValue] = 2
      hunter.yaw = turn
      var prey = Animal(.warden, hunter.pos + V(-sin(turn), -cos(turn)) * 1.52)
      prey.yaw = -0.83
      let g = Grasp(index: 1, hunter: hunter, prey: prey, height: 0.07, remaining: 0.16)
      XCTAssertEqual(g.weight, 1)
      for part in hunter.dna.anatomy().filter({ $0.organ == .tendril }) {
        var mesh = Anatomy(parts: [part], detailed: true)
        var free = mesh
        mesh.grasp = g
        for i in 0..<4 {
          let t = 0.2 + Float(i) / 60
          mesh.pose(t, .bite, 0.42, 0.3)
          free.pose(t, .bite, 0.42, 0.3)
          XCTAssertEqual(mesh.vertices.first?.p, free.vertices.first?.p)
          let tip = try XCTUnwrap(mesh.vertices.last?.p) * hunter.size
          let x = cos(turn) * tip.x + sin(turn) * tip.z + hunter.pos.x - prey.pos.x
          let z = -sin(turn) * tip.x + cos(turn) * tip.z + hunter.pos.y - prey.pos.y
          let u = (cos(prey.yaw) * x - sin(prey.yaw) * z) / (0.43 * prey.size)
          let v = (sin(prey.yaw) * x + cos(prey.yaw) * z) / (0.69 * prey.size)
          XCTAssertEqual(tip.y, 0.07, accuracy: 0.0001)
          XCTAssertEqual(u * u + v * v, 1, accuracy: 0.0001)
        }
        mesh.grasp = nil
        free.pose(0.28, .swim, 0, 0)
        mesh.pose(0.28, .swim, 0, 0)
        XCTAssertEqual(mesh.vertices.map(\.p), free.vertices.map(\.p))
      }
    }
  }

  func testLatchReleaseAndSave() throws {
    var w = World(seed: 6)
    w.animals = [w.player, Animal(.warden, [0, -1.62]), Animal(.warden, [0, -1.85])]
    w.food = []
    w.animals[0].dna.ranks = [0, 1, 0, 0, 1, 0, 0, 0]
    w.attack(0)
    XCTAssertEqual(w.heldPrey?.index, 1)
    for _ in 0..<7 { _ = w.step(Input()) }
    let g = try XCTUnwrap(w.grasp(at: 0.13))
    XCTAssertEqual(g.weight, 1)
    let resumed = try XCTUnwrap(Archive.restore(Archive.pack(w)))
    XCTAssertEqual(resumed.grasp(at: 0.13)?.center, g.center)
    w.animals[2].pos = [0, -0.5]
    XCTAssertEqual(w.grasp(at: 0.13)?.index, 1)
    for _ in 0..<11 { _ = w.step(Input()) }
    XCTAssertNil(w.grasp(at: 0.30))
    XCTAssertNil(w.heldPrey)
    w.heldPrey = GripLock(index: Int.max, behind: false)
    XCTAssertNil(Archive.restore(try Archive.pack(w)))
  }

  func testCrossingTheShoulderDoesNotExchangeTips() throws {
    var w = World(seed: 0)
    w.animals = [w.player, Animal(.stalker, [1.4, 0.01])]
    w.animals[0].dna.ranks[1] = 2
    w.attack(0)
    w.animals[1].wounds?.tether = 0.15
    let a = try XCTUnwrap(w.grasp(at: 0.1)).contact(side: 1, span: 1.6)
    w.animals[1].pos.y = -0.01
    let b = try XCTUnwrap(w.grasp(at: 0.1)).contact(side: 1, span: 1.6)
    XCTAssertLessThan(((a - b) * (a - b)).sum(), 0.01)
  }

  func testTensionAndAnatomicalLimits() {
    var hunter = Animal(.genesis, .zero)
    hunter.dna.ranks[1] = 1
    let prey = Animal(.frenzy, [0, -hunter.size * 3.1])
    XCTAssertEqual(
      Grasp(index: 1, hunter: hunter, prey: prey, height: 0, remaining: 0.15).weight, 0)
    for t: Float in [0, 0.28] {
      let close = Animal(.stalker, [0, -1.0])
      XCTAssertEqual(
        Grasp(index: 1, hunter: hunter, prey: close, height: 0, remaining: t).weight, 0)
    }
  }
}
