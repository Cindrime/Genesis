import XCTest

@testable import GenesisCore

final class Endurance: XCTestCase {
  func testMultipleSeeds() throws {
    for seed in [UInt64.min, 1, 2026, 99999, UInt64.max] {
      var w = World(seed: seed)
      for i in 0..<1200 {
        let t = Float(i) / 63
        _ = w.step(Input(move: [sin(t), cos(t)], attack: i % 40 == 0, dash: i % 103 == 0))
        if i % 120 == 0 { w = try XCTUnwrap(Archive.restore(Archive.pack(w))) }
        XCTAssertTrue((0...100).contains(w.player.hp))
        XCTAssertTrue((0...100).contains(w.player.energy))
        XCTAssertTrue(w.animals.allSatisfy { $0.pos.length <= 22.001 })
        XCTAssertEqual(w.food.count, 100)
        if w.dead { break }
      }
    }
  }
  func testRejectInvalidGeneTable() throws {
    var world = World(seed: 0)
    world.animals[0].dna.ranks = [7]
    XCTAssertNil(Archive.restore(try Archive.pack(world)))
  }
  func testProgressionGate() {
    var w = World(seed: 0)
    w.mass = 100
    for g in [Gene.fin, .thorn, .volt, .tendril] { XCTAssertTrue(w.evolve(g)) }
    let m = w.mass
    XCTAssertFalse(w.evolve(.repair))
    XCTAssertEqual(w.mass, m)
    w.kills = 2
    XCTAssertTrue(w.evolve(.repair))
    XCTAssertEqual(w.player.dna.stage, 2)
  }
}
