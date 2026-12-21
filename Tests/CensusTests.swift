import XCTest

@testable import GenesisCore

final class CensusTests: XCTestCase {
  func testSnapshotCountsLivingRelativesAndExcludesInnateOrgans() throws {
    var w = World(seed: 55)
    w.animals = [
      w.player, Animal(.warden, [0, 1]), Animal(.grazer, [2, 0]),
      Animal(.grazer, [4, 0]), Animal(.grazer, [6, 0]),
    ]
    w.updateEcology(6)
    w.animals[2].dna.ranks[Gene.fin.rawValue] = 2
    w.animals[3].hp = 0
    w.animals[4].hp = 0
    w.reproduce(3, at: [18, 0])
    let saved = try Archive.pack(w)
    let census = Census(w)
    XCTAssertEqual(census.living, 3)
    XCTAssertEqual(census.families, 2)
    XCTAssertEqual(census.entries, 1)
    XCTAssertEqual(census.oldestGeneration, 1)
    XCTAssertEqual(census.carriers[.fin], 2)
    XCTAssertEqual(Census(w, only: .warden).carriers[.shell], nil)
    XCTAssertEqual(Census(w, only: .grazer).families, 1)
    XCTAssertNil(census.favored)
    XCTAssertEqual(try Archive.pack(w), saved)
    XCTAssertEqual(Census(try XCTUnwrap(Archive.restore(saved))), census)
  }

  func testNoInventedFamiliesInLegacyWorldAndNoDivisionByZero() {
    var w = World(seed: 42)
    XCTAssertEqual(Census(w).families, 0)
    w.animals = [w.player]
    XCTAssertEqual(Census(w).living, 0)
    XCTAssertTrue(Census(w).carriers.isEmpty)
  }

  func testInsulationIsDistinctFromShellCountAndFollowsPressure() {
    var w = World(seed: 55)
    w.animals = [w.player, Animal(.warden, [0, 1]), Animal(.warden, [2, 0])]
    w.updateEcology(6)
    w.ecology?.shockPressure = 1
    w.animals[2].hp = 0
    w.reproduce(2, at: [15, 0])
    XCTAssertEqual(Census(w).insulated, 1)
    XCTAssertNil(Census(w).carriers[.shell])
    w.animals[2].hp = 0
    XCTAssertEqual(Census(w).insulated, 0)
  }
}
