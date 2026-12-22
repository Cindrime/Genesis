import XCTest

@testable import GenesisCore

final class CultureTests: XCTestCase {
  func testCappedPreviewMatchesDoseAndPuzzle() throws {
    for c in Culture.allCases {
      for starter in [true, false] {
        var w = World(seed: 77)
        XCTAssertTrue(c.recovery(for: w.player).empty)
        w.animals[0].energy = 97.5
        w.animals[0].hp = 99
        w.animals[0].physiology = Physiology(leftLoss: 0.125, rightLoss: 0.75)
        let r = c.recovery(for: w.player)
        XCTAssertEqual(r.energy, c == .azure ? 2.5 : 0)
        XCTAssertEqual(r.health, c == .coral ? 1 : 0)
        XCTAssertEqual(r.left, c == .coral ? 0.125 : 0)
        XCTAssertEqual(r.right, c == .coral ? 0.25 : 0)
        var attempt = win(c)
        let paid = starter ? w.firstDose(c, owned: [c]) : attempt.settle(&w, owned: [])
        XCTAssertEqual(paid, c.mass)
        XCTAssertEqual(w.player.hp, 99 + r.health)
        XCTAssertEqual(w.player.energy, 97.5 + r.energy)
        XCTAssertEqual(w.player.physiology?.leftLoss, 0.125 - r.left)
        XCTAssertEqual(w.player.physiology?.rightLoss, 0.75 - r.right)
        XCTAssertNotNil(try Archive.restore(Archive.pack(w)))
      }
    }
  }
  func testStableStarterArchiveAndInvalidDuplicate() throws {
    var w = World(seed: 77)
    let all = Set(Culture.allCases)
    for c in Culture.allCases.reversed() { XCTAssertNotNil(w.firstDose(c, owned: all)) }
    XCTAssertEqual(w.cultures?.starter, Culture.allCases)
    let saved = try Archive.pack(w)
    XCTAssertEqual(try Archive.pack(XCTUnwrap(Archive.restore(saved))), saved)
    w.cultures?.starter = [.coral, .coral]
    XCTAssertNil(try Archive.restore(Archive.pack(w)))
  }
  private func win(_ c: Culture) -> Incubator {
    var puzzle = Incubator(.echo, c, seed: 33)
    puzzle.begin()
    for i in puzzle.sequence { puzzle.tap(i) }
    return puzzle
  }
  func testBothRoutesAndEachNutrient() throws {
    for c in Culture.allCases {
      for access: Set<Culture> in [[], [c]] {
        var w = World(seed: 77)
        w.animals[0].energy = 30
        w.animals[0].hp = 50
        w.animals[0].physiology = Physiology(leftLoss: 0.8, rightLoss: 0.2)
        var attempt = win(c)
        let amount = try XCTUnwrap(attempt.settle(&w, owned: access))
        XCTAssertEqual(amount, c.mass * (access.isEmpty ? 2 : 3) / 2)
        XCTAssertEqual(w.mass, amount)
        XCTAssertEqual(w.player.hp, 50 + Float(c.health))
        XCTAssertEqual(w.player.energy, 30 + Float(c.energy))
        XCTAssertEqual(w.player.physiology?.leftLoss, c == .coral ? 0.55 : 0.8)
        XCTAssertEqual(w.player.physiology?.rightLoss, c == .coral ? 0 : 0.2)
        XCTAssertNil(attempt.settle(&w, owned: access))
        XCTAssertEqual(w.kills, 0)
        XCTAssertTrue(w.evolve(.fin))
      }
    }
  }
  func testRevocationAtSettlementAndReacquisitionCannotDuplicateStarter() throws {
    var w = World(seed: 41)
    XCTAssertEqual(w.firstDose(.azure, owned: [.azure]), 4)
    var attempt = win(.azure)
    // The verified entitlement disappeared while the puzzle was open.
    XCTAssertEqual(attempt.settle(&w, owned: []), 4)
    XCTAssertEqual(w.mass, 8)
    w = try XCTUnwrap(Archive.restore(Archive.pack(w)))
    XCTAssertNil(w.firstDose(.azure, owned: [.azure]))
    w.tick += 1500
    var next = win(.azure)
    XCTAssertEqual(next.settle(&w, owned: [.azure]), 6)
    XCTAssertEqual(w.mass, 14)
  }

  func testBlockedHarvestDoesNotSpendStarterOrPuzzle() throws {
    var w = World(seed: 41)
    let all = Set(Culture.allCases)
    var p = win(.amber)
    w.mass = 99_999_998
    XCTAssertNil(w.firstDose(.coral, owned: all))
    XCTAssertNil(p.settle(&w, owned: all))
    XCTAssertEqual(p.phase, .won)
    XCTAssertNil(w.cultures)
    w.mass = 0
    w.animals[0].play(.molt, 1)
    XCTAssertNil(w.firstDose(.coral, owned: all))
    XCTAssertNil(p.settle(&w, owned: all))
    XCTAssertNil(w.cultures)
    w.animals[0].play(.idle, 1)
    XCTAssertEqual(w.firstDose(.coral, owned: all), 4)
    XCTAssertEqual(p.settle(&w, owned: all), 9)
  }

  func testStarterPerCultureAndSwimAcrossSave() throws {
    var w = World(seed: 77)
    let all = Set(Culture.allCases)
    for c in Culture.allCases {
      XCTAssertNil(w.firstDose(c, owned: []))
      XCTAssertEqual(w.firstDose(c, owned: all), c.mass)
      w = try XCTUnwrap(Archive.restore(Archive.pack(w)))
      XCTAssertNil(w.firstDose(c, owned: all))
    }
    var a = win(.amber)
    XCTAssertEqual(a.settle(&w, owned: [.azure]), 6)
    w = try XCTUnwrap(Archive.restore(Archive.pack(w)))
    var b = win(.azure)
    w.tick = 1499
    XCTAssertEqual(w.incubationWait, 1)
    XCTAssertNil(b.settle(&w, owned: all))
    w.tick = 1500
    XCTAssertEqual(b.settle(&w, owned: all), 6)
    w.tick -= 1
    XCTAssertNil(try Archive.restore(Archive.pack(w)))
  }
  func testNoIncomeOnFailCancelOrDeath() {
    var w = World(seed: 77)
    var a = Incubator(.echo, .amber, seed: 3)
    XCTAssertNil(a.settle(&w, owned: [.amber]))
    a.begin()
    a.tap((a.sequence[0] + 1) % 4)
    for i in a.sequence { a.tap(i) }
    XCTAssertEqual(a.phase, .lost)
    XCTAssertNil(a.settle(&w, owned: [.amber]))
    w.animals[0].hp = 0
    XCTAssertNil(w.firstDose(.amber, owned: [.amber]))
    XCTAssertEqual(w.mass, 0)
  }
  func testCurrentSolvableAndRewardOnce() {
    var patterns = Set<Int>()
    for seed in 0..<512 {
      var p = Incubator(.current, .coral, seed: UInt64(seed))
      XCTAssertNotEqual(p.cells, 63)
      patterns.insert(p.cells)
      let moves = (1...63).first { mask in
        var state = p.cells
        for i in 0..<6 where mask & (1 << i) != 0 { state ^= Incubator.mask(i) }
        return state == 63
      }
      XCTAssertNotNil(moves)
      for i in 0..<6 where (moves ?? 0) & (1 << i) != 0 { p.tap(i) }
      XCTAssertEqual(p.phase, .won)
      var w = World(seed: 67)
      XCTAssertEqual(p.settle(&w, owned: []), 4)
      XCTAssertNil(p.settle(&w, owned: []))
    }
    XCTAssertGreaterThan(patterns.count, 10)
  }
  func testFreeAndBoostedCanBuySameNineRanksWithSameKills() {
    for boosted in [false, true] {
      var w = World(seed: 44)
      var wins = 0
      for g: Gene in [.fin, .tendril, .thorn, .shell, .volt, .veil, .antenna, .repair, .fin] {
        while w.mass < w.player.dna.price(g) && wins < 50 {
          var a = win(.amber)
          w.tick += 1500
          XCTAssertNotNil(a.settle(&w, owned: boosted ? [.amber] : []))
          wins += 1
        }
        if w.kills < w.requiredKills { XCTAssertFalse(w.evolve(g)) }
        w.kills = w.requiredKills
        XCTAssertTrue(w.evolve(g))
        w.animals[0].play(.idle, 0.1)
      }
      XCTAssertEqual(w.player.dna.stage, 3)
      XCTAssertEqual(w.kills, 5)
      XCTAssertEqual(wins, boosted ? 18 : 27)
      print("Nine ranks amber boosted=\(boosted) wins=\(wins) massLeft=\(w.mass)")
    }
  }
}
