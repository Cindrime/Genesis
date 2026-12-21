import XCTest

@testable import GenesisCore

final class AncestorTests: XCTestCase {
  func testEveryRecordedStageSurvivesRoundTripWithTheOriginalSpecialization() throws {
    for fin in FinPath.allCases {
      for first in Gene.allCases {
        var world = World(seed: 731)
        world.mass = 3000
        world.kills = 10
        var genomes = [world.player.dna]
        let sequence = [first] + Gene.allCases.filter { $0 != first } + Gene.allCases.reversed()
        for gene in sequence {
          XCTAssertTrue(world.evolve(gene, fins: fin))
          genomes.append(world.player.dna)
        }
        let loaded = try XCTUnwrap(Archive.restore(Archive.pack(world)))
        XCTAssertEqual(loaded.lineageMilestones, [0, 1, 5, 9, 16])
        for i in genomes.indices.reversed() {
          let sample = try XCTUnwrap(loaded.ancestor(i))
          XCTAssertEqual(sample.player.dna, genomes[i])
          XCTAssertEqual(sample.history, Array(sequence.prefix(i)))
          XCTAssertEqual(sample.imprint, i == 16 ? first : nil)
          XCTAssertEqual(sample.player.dna.anatomy(), genomes[i].anatomy())
          XCTAssertEqual(sample.lineageMilestones, loaded.lineageMilestones.filter { $0 <= i })
        }
      }
    }
  }

  func testPreviewRestoresNeutralPoseWithoutAlteringCombatOrPersistence() throws {
    var world = World(seed: 86)
    world.mass = 80
    XCTAssertTrue(world.evolve(.tendril))
    XCTAssertTrue(world.evolve(.fin))
    world.animals[0].pos = [3, -4]
    world.animals[0].hp = 25
    world.animals[0].vel = [-3, 1]
    world.animals[0].intent = [0, 1]
    world.animals[0].bend = -0.8
    world.animals[0].yaw = 1.2
    world.animals[0].boost = 0.1
    world.animals[0].wounds = Wounds(fin: 0.6)
    world.animals[1].wounds = Wounds(tether: 0.1)
    world.heldPrey = GripLock(index: 1, behind: true)
    world.storedCharge = 0.71
    world.threats = true
    let original = try Archive.pack(world)
    for i in [2, 0, 1, 2] {
      let view = try XCTUnwrap(world.ancestor(i))
      XCTAssertEqual(view.player.action, .idle)
      XCTAssertEqual(view.player.vel, .zero)
      XCTAssertEqual(view.player.intent, .zero)
      XCTAssertEqual(view.player.bend, 0)
      XCTAssertEqual(view.player.yaw, 0)
      XCTAssertEqual(view.player.injury, 0)
      XCTAssertEqual(view.player.boost, 0)
      XCTAssertEqual(view.player.hp, 100)
      XCTAssertEqual(view.player.pos, world.player.pos)
      XCTAssertEqual(view.chargeLevel, 0)
      XCTAssertNil(view.heldPrey)
      XCTAssertFalse(view.threats)
      XCTAssertEqual(view.seed, world.seed)
      XCTAssertEqual(view.tick, world.tick)
    }
    XCTAssertEqual(original, try Archive.pack(world))
  }

  func testNoRetroactiveFinChoiceWhenTheRecordIsIncomplete() {
    var world = World(seed: 77)
    world.mass = 200
    XCTAssertTrue(world.evolve(.fin))
    world.animals[0].dna.finPath = .sail
    XCTAssertNil(world.ancestor(1))
    world.animals[0].dna.finPath = nil
    XCTAssertTrue(world.evolve(.fin, fins: .jet))
    XCTAssertEqual(world.ancestor(2)?.player.dna.finPath, .jet)
    world.animals[0].dna.finPath = nil
    XCTAssertNil(world.ancestor(2))
    XCTAssertTrue(world.lineageMilestones.isEmpty)
  }

  func testNoInventedTimelineOrOutOfRangeSelections() {
    var world = World(seed: 32)
    XCTAssertEqual(world.lineageMilestones, [0])
    XCTAssertNotNil(world.ancestor(0))
    XCTAssertNil(world.ancestor(-1))
    XCTAssertNil(world.ancestor(1))
    world.mass = 80
    XCTAssertTrue(world.evolve(.shell))
    XCTAssertTrue(world.evolve(.veil))
    XCTAssertNil(world.ancestor(3))
    for sequence: [Gene]? in [nil, [], [.shell], [.shell, .shell], [.veil, .repair]] {
      world.mutations = sequence
      XCTAssertNil(world.ancestor(0))
      XCTAssertNil(world.ancestor(world.history.count))
      XCTAssertTrue(world.lineageMilestones.isEmpty)
    }
    world.animals.removeAll()
    XCTAssertNil(world.ancestor(0))
  }
}
