import XCTest

@testable import GenesisCore

final class InterfaceModelTests: XCTestCase {
  func testMutationPromptPrecedence() {
    var dna = DNA()
    let g = Gene.fin
    func offer(_ mass: Int, _ kills: Int) -> MutationOffer {
      MutationOffer(g, dna: dna, mass: mass, kills: kills, goal: 2)
    }
    XCTAssertEqual(offer(0, 0), .hunt(2))
    XCTAssertEqual(offer(0, 2), .gather(g.cost))
    XCTAssertTrue(offer(g.cost, 2).ready)
    dna.ranks[g.rawValue] += 1
    XCTAssertEqual(offer(g.cost, 2), .gather(dna.price(g) - g.cost))
    dna.ranks[g.rawValue] += 1
    XCTAssertEqual(offer(0, 0), .maxed)
    XCTAssertFalse(offer(9999, 4).ready)
  }

  func testAnalogStickAndRadialClamp() {
    XCTAssertEqual(SwimStick.movement([2, 2]), .zero)
    XCTAssertEqual(SwimStick.movement([0, -24]), [0, -0.5])
    let output = SwimStick.movement([300, 400])
    XCTAssertEqual(output.x, 0.6, accuracy: 0.00001)
    XCTAssertEqual(output.y, 0.8, accuracy: 0.00001)
    XCTAssertEqual(SwimStick.movement([.infinity, 0]), .zero)
  }

  func testLineageAndSpecies() {
    let path: [Gene] = [.fin, .veil, .thorn, .fin, .shell, .repair, .volt, .antenna, .tendril]
    let steps = LineageStep.trace(path)
    XCTAssertEqual(steps.map(\.gene), path)
    XCTAssertEqual(steps[3].rank, 2)
    XCTAssertEqual(steps.filter { $0.arrival != nil }.map(\.id), [0, 4, 8])
    XCTAssertTrue(LineageStep.trace([]).isEmpty)
    XCTAssertEqual(Set(Species.allCases.map(\.displayName)).count, Species.allCases.count)
    XCTAssertFalse(Species.allCases.contains { $0.fieldNote.isEmpty })
  }
}

extension InterfaceModelTests {
  func testOffersAgreeWithActualSimulationThroughEveryUpgrade() {
    var w = World(seed: 124)
    w.mass = 5000
    w.kills = 10
    for _ in 0..<2 {
      for gene in Gene.allCases {
        let offer = MutationOffer(
          gene, dna: w.player.dna, mass: w.mass, kills: w.kills, goal: w.requiredKills)
        XCTAssertTrue(offer.ready)
        let before = w.mass
        XCTAssertTrue(w.evolve(gene))
        XCTAssertEqual(offer, .available(before - w.mass))
        let timeline = LineageStep.trace(w.history)
        XCTAssertEqual(timeline.last?.gene, gene)
        XCTAssertEqual(timeline.last?.rank, Int(w.player.dna[gene]))
      }
    }
    XCTAssertTrue(
      Gene.allCases.allSatisfy {
        MutationOffer($0, dna: w.player.dna, mass: w.mass, kills: w.kills, goal: w.requiredKills)
          == .maxed
      })
  }
}

extension InterfaceModelTests {
  func testTemporaryPowerReductionAndThermalCooldown() {
    var policy = FrameGuide()
    XCTAssertFalse(policy.reduced(at: 0, hot: false, lowPower: false))
    XCTAssertTrue(policy.reduced(at: 1, hot: false, lowPower: true))
    XCTAssertFalse(policy.reduced(at: 2, hot: false, lowPower: false))
    XCTAssertTrue(policy.reduced(at: 3, hot: true, lowPower: false))
    XCTAssertTrue(policy.reduced(at: 29, hot: true, lowPower: false))
    XCTAssertTrue(policy.reduced(at: 58, hot: false, lowPower: false))
    XCTAssertFalse(policy.reduced(at: 59, hot: false, lowPower: false))
  }
}
