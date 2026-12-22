#if DEBUG
  import XCTest
  @testable import GenesisCore

  final class MovieRouteTests: XCTestCase {
    func testStoryInputsAtThreeDisplayCadences() throws {
      for chunk in [1, 2, 4] {
        var w = World(seed: 2026)
        while w.mass < 4 && w.tick < 240 {
          for _ in 0..<chunk { _ = w.step(Input(move: [0, -1])) }
        }
        XCTAssertGreaterThanOrEqual(w.mass, 4)
        XCTAssertTrue(w.evolve(.fin))
        var hunt = try HuntTrial.huntAim.scene()
        let oldKills = hunt.kills
        let first = hunt.tick
        while hunt.tick <= first + 110 && !hunt.dead {
          let target = hunt.animals.dropFirst().first { $0.hp > 0 }
          let aim = target.map { ($0.pos - hunt.player.pos).unit } ?? [1, 0]
          _ = hunt.step(Input(move: aim, attack: true))
        }
        XCTAssertGreaterThan(hunt.kills, oldKills)
        var field = try Pilot.sample()
        XCTAssertTrue(field.emerge())
        for _ in 0..<(4800 / chunk) {
          for _ in 0..<chunk { _ = field.step(Pilot.next(field)) }
          if field.dead || field.shore?.settled == true { break }
          if field.canAdapt {
            let saved = try Archive.pack(field)
            field = try XCTUnwrap(Archive.restore(saved))
            XCTAssertTrue(field.adapt())
            field.animals[0].play(.idle, 0.1)
            field.shore?.molting = false
          }
        }
        let final = try XCTUnwrap(field.shore)
        print(
          "Movie cadence=\(chunk) ticks=\(field.tick) HP=\(field.player.hp) fruits=\(final.fruits) hunts=\(final.hunts) alpha=\(final.alphaDefeated)"
        )
        XCTAssertTrue(final.alphaDefeated)
        XCTAssertTrue(final.settled)
        XCTAssertNotNil(try Archive.restore(Archive.pack(field)))
      }
    }
  }
#endif
