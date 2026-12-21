import XCTest

@testable import GenesisCore

final class EcologyTests: XCTestCase {
  private func habitat(_ residents: [Animal]) -> World {
    var w = World(seed: 531)
    w.animals = [w.player] + residents
    w.food = []
    w.updateEcology(0.1)
    return w
  }

  func testMemorySurvivesButExpiresAfterThreatDeparts() throws {
    var w = habitat([Animal(.grazer, [1, 0])])
    w.witnessAttack(1, by: 0)
    w.animals[0].pos = [16, 0]
    w.food = [[0, 0]]
    var loaded = try XCTUnwrap(Archive.restore(Archive.pack(w)))
    loaded.think(1)
    XCTAssertEqual(loaded.animals[1].intent, [1, 0])
    XCTAssertEqual(loaded.animals[1].action, .escape)
    loaded.updateEcology(3)
    loaded.think(1)
    XCTAssertLessThan(loaded.animals[1].intent.x, 0)
  }

  func testStarvationBreaksHuntAndCostsHealth() {
    var w = habitat([Animal(.stalker, [4, 0])])
    w.food = [[5, 0]]
    w.think(1)
    XCTAssertLessThan(w.animals[1].intent.x, 0)
    w.animals[1].energy = 20
    w.think(1)
    XCTAssertEqual(w.animals[1].intent, [1, 0])
    let hp = w.animals[1].hp
    w.animals[1].energy = 0
    w.updateEcology(0.5)
    XCTAssertLessThan(w.animals[1].hp, hp)
    XCTAssertEqual(w.player.hp, 100)
  }

  func testSelectionUsesFitParentsAndSeparatesMemory() {
    var w = habitat([Animal(.dart, [2, 0]), Animal(.dart, [4, 0]), Animal(.dart, [7, 0])])
    w.updateEcology(6)
    w.animals[1].hp = 0
    w.animals[2].hp = 1
    w.animals[3].dna.ranks[Gene.antenna.rawValue] = 1
    w.witnessAttack(3, by: 0)
    let parent = w.animals[3]
    let seed = w.seed
    w.reproduce(1, at: [14, 8])
    let child = w.animals[1]
    XCTAssertEqual(child.temperament?.lineage, parent.temperament?.lineage)
    XCTAssertEqual(child.temperament?.generation, 1)
    XCTAssertEqual(child.temperament?.fearRemaining, 0)
    XCTAssertEqual(child.home, [14, 8])
    XCTAssertEqual(child.dna[.antenna], 1)
    XCTAssertEqual(w.animals[3].energy, parent.energy - 12)
    XCTAssertEqual(w.seed, seed)
    XCTAssertEqual(w.ecology?.births, 1)
  }

  func testExtinctionBringsNewFounder() {
    var w = habitat([Animal(.dart, [2, 0]), Animal(.grazer, [1, 1])])
    let extinct = w.animals[1].temperament?.lineage
    w.animals[1].hp = 0
    w.reproduce(1, at: [12, 3])
    XCTAssertEqual(w.animals[1].kind, .dart)
    XCTAssertNotEqual(w.animals[1].temperament?.lineage, extinct)
    XCTAssertEqual(w.animals[1].temperament?.generation, 0)
  }

  func testSustainedShockPressureChangesNextGenerationOnly() throws {
    var w = habitat([Animal(.stalker, [3, 0]), Animal(.stalker, [5, 0])])
    w.updateEcology(6)
    w.animals[0].dna.ranks[Gene.volt.rawValue] = 1
    for _ in 0..<5 { w.witnessAttack(1, by: 0) }
    XCTAssertEqual(w.ecology?.shockPressure, 1)
    XCTAssertEqual(w.animals[2].shockFactor, 1)
    w.animals[1].hp = 0
    var copy = try XCTUnwrap(Archive.restore(Archive.pack(w)))
    w.reproduce(1, at: [14, 8])
    copy.reproduce(1, at: [14, 8])
    XCTAssertEqual(try Archive.pack(w), try Archive.pack(copy))
    XCTAssertEqual(w.animals[1].dna[.shell], 1)
    XCTAssertLessThan(w.animals[1].shockFactor, 1)
    XCTAssertLessThan(w.animals[1].swimSpeed, w.animals[2].swimSpeed)
    w.ecology?.dissipate(80)
    XCTAssertEqual(w.ecology?.shockPressure, 0)
  }

  func testVariationIsBoundedAcrossGenerations() {
    var e = Ecology(seed: 0)
    for species in Species.allCases where species != .genesis {
      let baseline = species.genome
      var a = e.offspring(kind: species, at: .zero, parent: nil)
      for n in 1...80 {
        e.observe(electric: n % 7 < 3)
        a = e.offspring(kind: species, at: .zero, parent: a)
        XCTAssertEqual(a.temperament?.generation, n)
        XCTAssertLessThanOrEqual(a.dna.total, baseline.total + 2)
        XCTAssertTrue((0.3...1).contains(a.shockFactor))
        for g in Gene.allCases { XCTAssertTrue((baseline[g]...2).contains(a.dna[g])) }
      }
    }
  }

  func testActualPulseDamageIncludesInsulation() {
    var w = habitat([Animal(.warden, [1, 0]), Animal(.warden, [-1, 0])])
    w.animals[0].dna.ranks[Gene.volt.rawValue] = 2
    w.animals[1].temperament?.insulation = 0.7
    w.attack(0)
    let protected = w.animals[1]
    let exposed = w.animals[2]
    XCTAssertEqual(protected.hp - exposed.hp, 7 * exposed.dna.armor, accuracy: 0.001)
    XCTAssertEqual(w.ecology?.shockPressure ?? 0, 0.48, accuracy: 0.001)
  }

  func testVacancyFilledOnlyAfterDeathAnimation() {
    var w = habitat([Animal(.grazer, [1, 0]), Animal(.grazer, [12, 0])])
    w.updateEcology(6)
    w.hurt(1, 100, .zero)
    let lineage = w.animals[2].temperament?.lineage
    for _ in 0..<30 { _ = w.step(Input()) }
    XCTAssertEqual(w.ecology?.births, 0)
    for _ in 0..<34 { _ = w.step(Input()) }
    XCTAssertEqual(w.ecology?.births, 1)
    XCTAssertEqual(w.animals.count, 3)
    XCTAssertEqual(w.animals[1].temperament?.lineage, lineage)
    XCTAssertGreaterThan((w.animals[1].pos - w.player.pos).length, 7)
  }

  func testRejectsImplausibleEcologyState() throws {
    let source = habitat([Animal(.grazer, [1, 0])])
    var agent = try XCTUnwrap(source.animals[1].temperament)
    var ecology = try XCTUnwrap(source.ecology)
    XCTAssertTrue(agent.valid && ecology.valid)
    agent.insulation = 1.1
    ecology.chasePressure = -0.5
    XCTAssertFalse(agent.valid)
    XCTAssertFalse(ecology.valid)
  }
}
