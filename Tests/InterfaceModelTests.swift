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
