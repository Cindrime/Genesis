import XCTest

@testable import GenesisCore

final class ExpeditionTests: XCTestCase {
  func testFourEncountersRequireSafeReturnOnce() throws {
    var w = World(seed: 2026)
    w.animals = [w.player]
    w.mass = 900
    w.kills = 8
    for gene in [Gene.fin, .thorn, .shell, .repair, .tendril, .shell, .volt, .antenna, .veil] {
      XCTAssertTrue(w.evolve(gene))
    }
    XCTAssertFalse(w.recordReturn())
    for target: Float in [44, 85, 123, 164] {
      let biome = Biome(depth: target)
      XCTAssertTrue(w.objective.contains(biome.name))
      for _ in 0..<650 {
        _ = w.step(Input(dive: w.ocean.depth < target ? 1 : 0))
        if w.ocean.encounters.contains(biome.guardian!) { break }
      }
      XCTAssertTrue(w.ocean.encounters.contains(biome.guardian!))
      w = try XCTUnwrap(Archive.restore(Archive.pack(w)))
    }
    XCTAssertNil(w.homecoming)
    XCTAssertTrue(w.objective.contains("Culla"))
    var corpse = w
    corpse.animals[0].hp = 0
    corpse.abyss?.depth = 0
    XCTAssertFalse(corpse.recordReturn())
    var returns = 0
    for _ in 0..<900 {
      if w.step(Input(dive: -1)).contains(.molt) { returns += 1 }
    }
    XCTAssertEqual(returns, 1)
    let record = try XCTUnwrap(w.homecoming)
    XCTAssertGreaterThanOrEqual(record.depth, 164)
    XCTAssertEqual(try Archive.restore(Archive.pack(w))?.homecoming, record)
    XCTAssertFalse(w.recordReturn())
    XCTAssertTrue(w.objective.contains("libera"))
  }
}
