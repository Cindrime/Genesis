import XCTest

@testable import GenesisCore

final class DriftTests: XCTestCase {
  private func stealth() -> World {
    var w = World(seed: 42)
    w.animals = [w.player, Animal(.frenzy, [2.4, 0])]
    w.food = []
    w.animals[0].dna.ranks = [1, 0, 0, 0, 0, 2, 2, 0]
    w.animals[0].cooldown = -1
    return w
  }
  func testSilentDriftHasCounterplay() {
    var w = stealth()
    XCTAssertTrue(w.player.silentDrift)
    var moving = w
    moving.animals[0].intent = [1,0]
    moving.attack(1)
    XCTAssertLessThan(moving.player.hp,100)
    w.attack(1)
    XCTAssertEqual(w.player.hp, 100)
    w.animals[1].pos = [0.6, 0]
    w.attack(1)
    XCTAssertLessThan(w.player.hp, 100)
    w.animals[0].energy = 15
    XCTAssertFalse(w.player.silentDrift)
    w.animals[0].energy = 90
    w.animals[0].intent = [0.6, 0]
    XCTAssertFalse(w.player.silentDrift)
    w.animals[0].intent = .zero
    w.attack(0)
    XCTAssertFalse(w.player.silentDrift)
  }
  func testQuietRecoveryHasEnergyCost() {
    var w = stealth()
    w.animals.removeLast()
    w.animals[0].hp = 72
    for _ in 0..<60 { _ = w.step(Input()) }
    XCTAssertGreaterThan(w.player.hp, 74.8)
    XCTAssertLessThan(w.player.energy, 96)
  }
}
