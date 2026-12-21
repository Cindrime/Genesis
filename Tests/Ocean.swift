import XCTest

@testable import GenesisCore

final class Ocean: XCTestCase {
  func testReplayAndSave() throws {
    var a = World(seed: 42)
    for _ in 0..<90 { _ = a.step(Input(move: [0, -1])) }
    var b = try XCTUnwrap(Archive.restore(Archive.pack(a)))
    for _ in 0..<240 {
      _ = a.step(Input())
      _ = b.step(Input())
    }
    XCTAssertEqual(try Archive.pack(a), try Archive.pack(b))
    XCTAssertNil(Archive.restore(Data()))
  }
  func testFoodHuntAndLoss() {
    var w = World(seed: 7)
    w.animals = [w.player, Animal(.grazer, [0, -0.6])]
    w.food = [.zero]
    let sounds = w.step(Input(attack: true))
    XCTAssertEqual(w.mass, 3)
    XCTAssertTrue(sounds.contains(.feed))
    XCTAssertEqual(w.kills, 1)
    w.animals[0].pos = World.vents[0]
    w.animals[0].hp = 0.1
    _ = w.step(Input())
    XCTAssertTrue(w.dead)
    XCTAssertEqual(w.player.action, .death)
  }
  func testGrowth() {
    var w = World(seed: 4)
    XCTAssertFalse(w.evolve(.fin))
    w.mass = 900
    w.kills = 5
    var stages = Set([0])
    for _ in 0..<2 {
      for g in Gene.allCases {
        let old = w.player.dna
        let m = w.mass
        XCTAssertTrue(w.evolve(g))
        XCTAssertEqual(w.mass, m - old.price(g))
        XCTAssertGreaterThan(w.player.dna.anatomy().count, old.anatomy().count)
        stages.insert(w.player.dna.stage)
      }
    }
    XCTAssertEqual(stages, [0, 1, 2, 3])
    XCTAssertFalse(w.evolve(.volt))
    var mesh = Anatomy(parts: w.player.dna.anatomy(), detailed: true)
    mesh.pose(3, .molt, 0.5, -1)
    XCTAssertTrue(mesh.vertices.allSatisfy { abs($0.p.x) < 4 && abs($0.p.z) < 4 })
  }
  func testNaturalRun() {
    var w = World(seed: 2026)
    var reached = 0
    for frame in 0..<14400 {
      let me = w.player
      var closest = w.food.min { ($0 - me.pos).length < ($1 - me.pos).length }!
      if w.kills < w.requiredKills,
        let prey = w.animals.dropFirst().filter({ $0.hp > 0 && $0.rank < me.rank }).min(by: {
          ($0.pos - me.pos).length < ($1.pos - me.pos).length
        })
      {
        closest = prey.pos
      }
      if me.energy < 10 { closest = w.food.min { ($0 - me.pos).length < ($1 - me.pos).length }! }
      let enemy = w.animals.dropFirst().contains {
        $0.hp > 0 && ($0.pos - me.pos).length < me.dna.reach
      }
      _ = w.step(
        Input(move: (closest - me.pos).unit, attack: enemy, dash: w.threats && me.energy > 45))
      if reached < 9
        && w.evolve(
          [Gene.fin, .thorn, .shell, .repair, .tendril, .fin, .volt, .antenna, .veil][reached])
      {
        reached += 1
      }
      if reached == 9 || w.dead {
        print("seed 2026, frame", frame, "kills", w.kills, "rank", reached, "hp", w.player.hp)
        break
      }
    }
    XCTAssertEqual(reached, 9)
  }
}

extension Ocean {
  func testNurseryExpiresAndDefendsOnlyHatchlings() throws {
    var w = World(seed: 2032)
    for step in 0..<360 {
      _ = w.step(Input(move: step < 120 ? [0, -1] : .zero))
    }
    XCTAssertTrue(w.sheltered)
    XCTAssertEqual(w.player.hp, 100)
    XCTAssertGreaterThanOrEqual(w.mass, 4)
    var resumed = try XCTUnwrap(Archive.restore(Archive.pack(w)))
    XCTAssertTrue(w.evolve(.fin))
    XCTAssertFalse(w.sheltered)
    for _ in 360..<600 { _ = resumed.step(Input()) }
    XCTAssertFalse(resumed.sheltered)
    var fresh = World(seed: 2)
    _ = fresh.step(Input(attack: true))
    XCTAssertFalse(fresh.sheltered)
    fresh.animals[0].cooldown = 0
    fresh.animals[0].pos = [10, 0]
    XCTAssertFalse(fresh.sheltered)
  }
}
