import XCTest

@testable import GenesisCore

final class MetamorphosisTests: XCTestCase {
  func testPreviewCannotPayForOrCommitAMutation() throws {
    var w = World(seed: 224)
    let initial = try Archive.pack(w)
    for gene in Gene.allCases {
      var study = MutationStudy(w.player.dna)
      study.gene = gene
      let sample = try XCTUnwrap(study.projection(of: w))
      XCTAssertEqual(sample.player.dna[gene], 1)
      XCTAssertEqual(sample.history, [gene])
      XCTAssertEqual(sample.mass, w.mass)
      XCTAssertFalse(w.evolve(gene))
      XCTAssertEqual(try Archive.pack(w), initial)
    }
  }

  func testPreviewAndCommitMatchIncludingCrown() throws {
    for fin in FinPath.allCases {
      for first in Gene.allCases {
        var world = World(seed: 2026)
        world.mass = 2000
        world.kills = 7
        for g in [first] + Gene.allCases.filter({ $0 != first }) + Gene.allCases {
          let cost = world.player.dna.price(g)
          let oldSize = world.player.size
          var study = MutationStudy(world.player.dna)
          study.gene = g
          study.fins = fin
          let preview = try XCTUnwrap(study.projection(of: world))
          XCTAssertTrue(world.evolve(g, fins: fin))
          XCTAssertEqual(preview.player.dna, world.player.dna)
          XCTAssertEqual(preview.history, world.history)
          XCTAssertEqual(preview.imprint, world.imprint)
          XCTAssertEqual(preview.mass - world.mass, cost)
          XCTAssertEqual(world.player.moltSize, oldSize, accuracy: 0.0001)
          world.animals[0].remaining = 0.24
          XCTAssertEqual(world.player.moltSize, world.player.size)
        }
        let maxed = MutationStudy(world.player.dna, imprint: world.imprint)
        XCTAssertEqual(maxed.gene, first)
        XCTAssertNil(maxed.projection(of: world))
      }
    }
  }

  func testScrubBackAndForthPreservesArchive() throws {
    let world = World(seed: 82)
    let before = try Archive.pack(world)
    var study = MutationStudy(world.player.dna)
    for t: Float in [0, -0.1, .nan, .infinity] {
      study.fraction = t
      XCTAssertNil(study.projection(of: world))
    }
    for t: Float in [0.1, 0.85, 0.5, 0.1] {
      study.fraction = t
      let preview = try XCTUnwrap(study.projection(of: world))
      XCTAssertEqual(preview.player.progress, t * 0.8, accuracy: 0.00001)
      XCTAssertTrue(preview.player.transforming)
      XCTAssertFalse(preview.growingParts(in: preview.player.dna.anatomy()).isEmpty)
    }
    XCTAssertEqual(try Archive.pack(world), before)
  }

  func testHandoffToSwimmingHasNoOrientationJump() {
    var animal = Animal(.genesis, .zero)
    for start: Float in [-5.8, -0.24, 0, 3.2, 8.7] {
      for target: Float in [-3.14, 0.3, 3.1] {
        animal.yaw = target
        animal.play(.molt, 1.6)
        XCTAssertEqual(animal.moltAngle(start: start, drift: 0.27), start + 0.27, accuracy: 0.0001)
        var previous = start
        for frame in 1...96 {
          animal.remaining = animal.duration * (1 - Float(frame) / 96)
          let angle = animal.moltAngle(start: start, drift: 0)
          XCTAssertGreaterThanOrEqual(angle, previous)
          previous = angle
        }
        animal.remaining = 0.001
        let final = animal.moltAngle(start: start, drift: -0.41)
        XCTAssertEqual(cos(final), cos(target), accuracy: 0.0001)
        XCTAssertEqual(sin(final), sin(target), accuracy: 0.0001)
        animal.remaining = 0
        XCTAssertFalse(animal.transforming)
      }
    }
  }
}
