import XCTest
@testable import GenesisCore

final class CovenantTests: XCTestCase {
  private func habitat(_ titan: Titan, age: Float = 0.4) -> World {
    var w = World(seed: 171)
    w.animals = [w.player]
    w.animals[0].dna.ranks = [1, 2, 1, 2, 0, 1, 1, 1]
    w.food = []
    let depth: Float = [85, 49, 126, 171][titan.rawValue]
    var sea = Abyss()
    sea.depth = depth
    sea.deepest = depth
    sea.recordEncounter(titan)
    sea.giant = Colossus(kind: titan, center: .zero, yaw: 0.08, age: age)
    w.abyss = sea
    return w
  }

  func testThreeOrgansOfEachSpeciesCanBeReachedUsingOnlyTheJoystickAndBite() throws {
    for kind in Titan.allCases {
      var w = habitat(kind)
      var opened = [0]
      var releases = 0
      for _ in 0..<1500 {
        guard let g = w.ocean.giant, let organ = g.target, !w.dead else { break }
        let d = organ - w.player.pos
        let hit = kind.hostile && d.length <= w.player.physicalRange(0) && g.rite.remaining == 0
        let course = hit ? d.unit : (d + (g.forecast(0.19) - g.pos)).limited(1)
        let sounds = w.step(Input(move: course, attack: hit))
        if sounds.contains(.molt) { releases += 1 }
        if let n = w.ocean.giant?.rite.opened, n != opened.last { opened.append(n) }
      }
      XCTAssertEqual(opened, [0, 1, 2, 3], "\(kind)")
      XCTAssertEqual(releases, 1, "\(kind)")
      XCTAssertFalse(w.dead, "\(kind)")
      XCTAssertEqual(w.trophies, [kind])
      XCTAssertEqual(w.kills, 0)
      XCTAssertEqual(w.ocean.giant?.signal, .rest)
      XCTAssertEqual(w.ocean.giant?.trailDuration, 0)
      XCTAssertNil(w.ocean.giant?.warningTime)
      let before = try Archive.pack(w)
      var copy = try XCTUnwrap(Archive.restore(before))
      XCTAssertEqual(try Archive.pack(copy), before)
      for _ in 0..<150 { _ = copy.step(Input()) }
      XCTAssertNil(copy.ocean.giant)
      XCTAssertEqual(copy.trophies, [kind])
      XCTAssertTrue(copy.ocean.valid)
    }
  }

  func testAnatomicalAlignmentAndLockedCharge() throws {
    var w = habitat(.ancient)
    let g = try XCTUnwrap(w.ocean.giant)
    let target = try XCTUnwrap(g.target)
    w.animals[0].pos = target - V(2.4, 0)
    w.animals[0].intent = [-1, 0]
    w.attack(0)
    XCTAssertEqual(w.ocean.giant?.rite.opened, 0)
    w.animals[0].cooldown = 0
    w.animals[0].energy = 0
    w.animals[0].intent = [1, 0]
    w.attack(0)
    XCTAssertEqual(w.ocean.giant?.rite.opened, 0)
    w.animals[0].energy = 100
    w.animals[0].wounds = Wounds(stun: 0.2)
    w.attack(0)
    XCTAssertEqual(w.ocean.giant?.rite.opened, 0)
    w.animals[0].wounds = nil
    w.lockedAim = [1, 0]
    w.animals[0].intent = [-1, 0]
    w.attack(0, charge: 1)
    XCTAssertEqual(w.ocean.giant?.rite.opened, 1)
    XCTAssertGreaterThan(w.player.cooldown, 0)
    XCTAssertLessThan(w.player.energy, 100)
    w.animals[0].cooldown = 0
    w.attack(0)
    XCTAssertEqual(w.ocean.giant?.rite.opened, 1)
  }

  func testOnePhysicalBiteCannotAlsoKillPrey() throws {
    for volt in [0, 1] {
      var w = habitat(.leviathan)
      let target = try XCTUnwrap(w.ocean.giant?.target)
      w.animals[0].dna.ranks[Gene.volt.rawValue] = volt
      w.animals[0].pos = target
      w.animals.append(Animal(.grazer, target + [0.2, 0]))
      w.attack(0)
      XCTAssertEqual(w.ocean.giant?.rite.opened, 1)
      XCTAssertEqual(w.kills, volt)
    }
  }

  func testMotherRequiresContactAndDoesNotReactToAttack() throws {
    var w = habitat(.mother)
    let target = try XCTUnwrap(w.ocean.giant?.target)
    w.animals[0].pos = target
    w.attack(0)
    XCTAssertEqual(w.ocean.giant?.rite.opened, 0)
    for _ in 0..<15 { _ = w.step(Input()) }
    XCTAssertGreaterThan(w.ocean.giant?.rite.contact ?? 0, 0)
    w.animals[0].pos = [14, 0]
    for _ in 0..<20 { _ = w.step(Input()) }
    XCTAssertEqual(w.ocean.giant?.rite.contact, 0)
    XCTAssertEqual(w.ocean.giant?.rite.opened, 0)
  }

  func testRetaliationDiscRingDodgeAndSingleImpactOnRestore() throws {
    for turn in 1...2 {
      for radius: Float in [0, 1.4, 2.45, 3.2] {
        var w = habitat(.devourer)
        let p = V(-8, -8)
        w.animals[0].pos = p + V(radius, 0)
        let state = Covenant(opened: turn, remaining: 1 / 120, response: p)
        w.abyss?.giant?.bond = state
        let hit = turn == 1 ? radius < 1.68 : radius >= 1.04 && radius < 2.92
        XCTAssertEqual(state.covers(w.player.pos), hit)
        var copy = try XCTUnwrap(Archive.restore(Archive.pack(w)))
        var sounds: [Sound] = []
        copy.updateAbyss(0, 1 / 60, &sounds)
        XCTAssertEqual(copy.player.hp < 100, hit)
        XCTAssertNil(copy.ocean.giant?.rite.response)
        XCTAssertEqual(sounds.filter { $0 == .tide }.count, 1)
        let hp = copy.player.hp
        copy.animals[0].immunity = 0
        copy.updateAbyss(0, 1 / 60, &sounds)
        XCTAssertEqual(copy.player.hp, hp)
        XCTAssertEqual(sounds.filter { $0 == .tide }.count, 1)
        var dodge = w
        dodge.animals[0].immunity = 0.1
        dodge.updateAbyss(0, 1 / 60, &sounds)
        XCTAssertEqual(dodge.player.hp, 100)
      }
    }
  }

  func testGraftsBehaveIndependentlyAndDoNotDuplicate() throws {
    var a = habitat(.leviathan)
    a.abyss?.giant = nil
    a.clock = (2.5 * Float.pi - 85 * 0.07) / 0.84
    var b = a
    for _ in 0..<2 {
      for kind in Titan.allCases { b.abyss?.award(kind) }
    }
    XCTAssertEqual(b.trophies, Titan.allCases)
    var sounds = [Sound]()
    a.updateAbyss(0, 0.5, &sounds)
    b.updateAbyss(0, 0.5, &sounds)
    XCTAssertLessThan(a.player.hp, 100)
    XCTAssertEqual(100 - b.player.hp, (100 - a.player.hp) * 0.5, accuracy: 1e-5)
    b.animals[0].pos = World.vents[0] + V(2, 0)
    b.animals[0].energy = 40
    b.animals[0].hp = 50
    b.kills = 2
    b.graftMetabolism(dt: 0.5, previousKills: 0)
    XCTAssertEqual(b.player.energy, 42.6, accuracy: 1e-5)
    XCTAssertEqual(b.player.hp, 58)
    b.animals[0].pos = World.vents[0]
    b.graftMetabolism(dt: 0.5, previousKills: b.kills)
    XCTAssertEqual(b.player.energy, 42.6, accuracy: 1e-5)
    XCTAssertEqual(b.player.hp, 58)
    _ = a.step(Input(dash: true))
    _ = b.step(Input(dash: true))
    XCTAssertLessThan(b.player.rest, a.player.rest)
    XCTAssertNotNil(Archive.restore(try Archive.pack(b)))
  }

  func testRejectInvalidOrImpossibleRestores() throws {
    for invalid in [
      Covenant(opened: 4), Covenant(opened: 3, remaining: 0.1),
      Covenant(opened: 1, remaining: 1.0), Covenant(opened: 1, remaining: 2, response: .zero),
      Covenant(opened: 2, remaining: 1.4, response: [24, 0]),
      Covenant(opened: 1, response: .zero), Covenant(contact: 0.1),
    ] {
      var w = habitat(.leviathan)
      w.abyss?.giant?.bond = invalid
      XCTAssertNil(Archive.restore(try Archive.pack(w)))
    }
    var w = habitat(.mother)
    for invalid: [Titan] in [[.mother, .mother], [.ancient]] {
      w.abyss?.symbionts = invalid
      XCTAssertNil(Archive.restore(try Archive.pack(w)))
    }
  }

  func testEveryAncientOrganStaysReachableFromBoundarySpawns() throws {
    for k in 0..<24 {
      let a = Float(k) * Float.pi / 12
      var w = habitat(.ancient)
      w.animals[0].pos = V(cos(a), sin(a)) * 22
      w.abyss?.wait = 0
      w.abyss?.giant = nil
      var sounds = [Sound]()
      w.updateAbyss(0, 1 / 60, &sounds)
      var g = try XCTUnwrap(w.ocean.giant)
      for step in 0..<22 {
        g.age = Float(step)
        for turn in 0..<3 {
          g.bond = Covenant(opened: turn)
          XCTAssertLessThan(try XCTUnwrap(g.target).length, 22)
        }
      }
    }
  }

  func testSpeciesBatchesAndValveCoordinates() {
    var counts = Set<Int>()
    for kind in Titan.allCases {
      let m = Seascape.monument(kind)
      counts.insert(m.vertices.count)
      XCTAssertGreaterThan(m.vertices.count, Seascape.giant(kind).vertices.count + 1300)
      for surface in [m, Seascape.nerve(), Seascape.graft(kind)] {
        XCTAssertLessThan(surface.indices.count / 3, 10_000)
        XCTAssertTrue(surface.indices.allSatisfy { Int($0) < surface.vertices.count })
        XCTAssertTrue(surface.vertices.allSatisfy {
          let n = ($0.n * $0.n).sum()
          return abs(n - 1) < 0.001 && ($0.p * $0.p).sum() < 15
        })
      }
      for i in 0..<3 {
        let q = kind.socket(i)
        XCTAssertTrue(m.vertices.contains { $0.uv.x >= 4 && (V($0.p.x, $0.p.z) - q).length < 0.075 })
        for yaw in [Float(0), 0.54, 2.33, -1.72] {
          var g = Colossus(kind: kind, center: [2, -3], yaw: yaw)
          g.bond = Covenant(opened: i)
          let wx = q.x * cos(yaw) + q.y * sin(yaw)
          let wz = q.y * cos(yaw) - q.x * sin(yaw)
          let transformed = g.pos + V(wx, wz) * g.radius
          XCTAssertLessThan((transformed - (g.target ?? .zero)).length, 0.0001)
        }
      }
    }
    XCTAssertEqual(counts.count, 4)
  }
}
