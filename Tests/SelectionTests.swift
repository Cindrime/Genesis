import XCTest

@testable import GenesisCore

final class SelectionTests: XCTestCase {
  private func community() -> World {
    var w = World(seed: 55)
    w.animals = [w.player] + (1...4).map { Animal(.grazer, [Float($0), 0]) }
    w.updateEcology(6)
    w.animals[1].hp = 0
    return w
  }

  func testScarceLineHasOpportunityUnlessInjured() {
    var w = community()
    let common = w.animals[2].temperament!.lineage
    let scarce = w.animals[4].temperament!.lineage
    w.animals[3].temperament?.lineage = common
    w.animals[4].energy -= 10
    var injured = w
    injured.animals[4].hp = 1
    w.reproduce(1, at: [15, 2])
    injured.reproduce(1, at: [15, 2])
    XCTAssertEqual(w.animals[1].temperament?.lineage, scarce)
    XCTAssertEqual(injured.animals[1].temperament?.lineage, common)
  }

  func testLocalFitSelectsAmongEquallyHealthySurvivors() throws {
    for (depth, gene) in [(48, Gene.veil), (90, .shell), (132, .antenna), (174, .fin)] {
      var w = community()
      var layer = Abyss()
      layer.depth = Float(depth)
      layer.deepest = layer.depth
      w.abyss = layer
      w.animals[4].dna.ranks[gene.rawValue] = 1
      let winner = w.animals[4].temperament?.lineage
      let locationStream = w.seed
      let saved = try Archive.pack(w)
      var copy = try XCTUnwrap(Archive.restore(saved))
      w.reproduce(1, at: [15, 2])
      copy.reproduce(1, at: [15, 2])
      XCTAssertEqual(try Archive.pack(w), try Archive.pack(copy))
      XCTAssertEqual(w.animals[1].temperament?.lineage, winner)
      XCTAssertEqual(w.seed, locationStream)
    }
  }

  func testSustainedShockDisplacesOtherTraitsEvenInForest() {
    var e = Ecology(seed: 8)
    var a = e.offspring(kind: .dart, at: .zero, parent: nil)
    a.dna.ranks[Gene.veil.rawValue] = 2
    e.shockPressure = 1
    for degree in 1...2 {
      a = e.offspring(kind: .dart, at: .zero, parent: a, biome: .forest)
      XCTAssertEqual(a.dna[.shell], Float(degree))
      XCTAssertEqual(a.dna[.veil], Float(2 - degree))
      XCTAssertEqual(a.dna[.fin], 1)
      XCTAssertEqual(a.shockFactor, 1 - Float(degree) * 0.35, accuracy: 0.001)
      XCTAssertEqual(a.dna.total, 3)
    }
    e.shockPressure = 0
    e.chasePressure = 1
    a = e.offspring(kind: .dart, at: .zero, parent: a, biome: .forest)
    XCTAssertEqual(a.shockFactor, 0.65, accuracy: 0.001)
    XCTAssertEqual(a.dna[.shell], 1)
    XCTAssertEqual(a.dna.total, 3)
  }

  func testChaseCanSelectVeilWhenFinIsAlreadyFull() {
    var e = Ecology(seed: 85)
    e.chasePressure = 1
    let parent = e.offspring(kind: .frenzy, at: .zero, parent: nil)
    for _ in 0..<32 {
      let child = e.offspring(kind: .frenzy, at: .zero, parent: parent)
      XCTAssertEqual(child.dna[.veil], 1)
      XCTAssertEqual(child.dna[.fin], 2)
    }
  }

  func testSilentDriftHidesFromPreyAsWellAsHuntersUntilContact() {
    for kind in [Species.grazer, .frenzy] {
      var w = World(seed: 2)
      w.animals = [w.player, Animal(kind, .zero)]
      w.animals[0].dna.ranks = [0, 0, 0, 0, 0, 2, 2, 0]
      w.animals[0].cooldown = -1
      let contact = (w.animals[1].size + w.player.size) * 0.82
      w.animals[1].pos = [contact + 0.02, 0]
      w.food = kind == .grazer ? [[0, 0]] : [[4, 0]]
      let sign: Float = kind == .grazer ? 1 : -1
      w.think(1)
      XCTAssertLessThan(w.animals[1].intent.x * sign, 0)
      var revealed = w
      revealed.animals[0].intent = [1, 0]
      revealed.think(1)
      XCTAssertGreaterThan(revealed.animals[1].intent.x * sign, 0)
      w.animals[1].pos = [contact - 0.02, 0]
      w.think(1)
      XCTAssertGreaterThan(w.animals[1].intent.x * sign, 0)
    }
  }
}
