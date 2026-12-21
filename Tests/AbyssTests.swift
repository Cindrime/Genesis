import XCTest

@testable import GenesisCore

final class AbyssTests: XCTestCase {
  private func habitat(_ depth: Float, armored: Bool = false) -> World {
    var w = World(seed: 77)
    w.animals = [w.player]
    w.food = []
    w.abyss = Abyss()
    w.abyss?.depth = depth
    w.abyss?.deepest = depth
    if armored { w.animals[0].dna.ranks = [2, 1, 1, 2, 1, 0, 1, 1] }
    return w
  }

  func testRejectInvalidGuardianArchive() throws {
    var w = habitat(40)
    w.abyss?.giant = Colossus(kind: .ancient, center: .zero, yaw: 0)
    XCTAssertNil(Archive.restore(try Archive.pack(w)))
    w.abyss?.giant = nil
    w.abyss?.depth = 210
    XCTAssertNil(Archive.restore(try Archive.pack(w)))
  }

  func testThresholdsPressureAndSight() {
    var layer = Abyss()
    for (depth, expected) in zip([Float(0), 32, 72, 108, 156], Biome.allCases) {
      layer.depth = depth
      XCTAssertEqual(layer.biome, expected)
      XCTAssertEqual(layer.pressure, 1 + depth / 10, accuracy: 0.0001)
      if expected != .cradle {
        XCTAssertNotEqual(Biome(depth: depth - 0.01), expected)
        XCTAssertLessThan(layer.sight(for: DNA()), DNA().sight)
      }
    }
    var genome = DNA()
    let sight = layer.sight(for: genome)
    genome.ranks[Gene.antenna.rawValue] = 2
    XCTAssertGreaterThan(layer.sight(for: genome), sight + 4)
    layer.descend(1, 10, clock: 0)
    XCTAssertEqual(layer.depth, 200)
    layer.descend(-1, 20, clock: 0)
    XCTAssertEqual(layer.depth, 0)
    XCTAssertEqual(layer.deepest, 200)
  }

  func testDiveRewardAndAscent() {
    var w = habitat(0, armored: true)
    XCTAssertEqual(w.safeDepth, 200)
    for _ in 0..<850 { _ = w.step(Input(dive: 1)) }
    XCTAssertEqual(w.ocean.depth, 170, accuracy: 0.01)
    XCTAssertEqual(w.ocean.biome, .sanctuary)
    w.food = [w.player.pos]
    _ = w.step(Input())
    XCTAssertEqual(w.mass, 3)
    for _ in 0..<860 { _ = w.step(Input(dive: -1)) }
    XCTAssertEqual(w.ocean.depth, 0)
    XCTAssertEqual(w.ocean.deepest, 170, accuracy: 0.01)
    XCTAssertNil(w.ocean.giant)
  }

  func testPressureHeatAndCold() {
    var cues = [Sound]()
    var a = habitat(65)
    a.updateAbyss(0, 0.5, &cues)
    XCTAssertLessThan(a.player.hp, 100)
    XCTAssertTrue(a.oceanHazard)
    var b = habitat(65, armored: true)
    b.updateAbyss(0, 0.5, &cues)
    XCTAssertEqual(b.player.hp, 100)
    var c = habitat(90, armored: true)
    c.clock = (2.5 * Float.pi - 90 * 0.07) / 0.84
    c.updateAbyss(0, 0.5, &cues)
    XCTAssertGreaterThan(c.ocean.temperature, 45)
    XCTAssertLessThan(c.player.hp, 100)
    var d = habitat(145, armored: true)
    d.updateAbyss(0, 0.5, &cues)
    XCTAssertLessThan(d.player.energy, 100)
    XCTAssertEqual(d.player.hp, 100)
  }

  func testGuardianCycleAndRepeatableArchive() throws {
    var w = habitat(0, armored: true)
    var cues = [Sound]()
    let seed = w.seed
    for target: Float in [39, 80, 130, 165] {
      w.updateAbyss(1, (target - w.ocean.depth) / 12, &cues)
      for _ in 0..<241 { w.updateAbyss(0, 1 / 60, &cues) }
      let giant = try XCTUnwrap(w.ocean.giant)
      XCTAssertEqual(giant.kind, w.ocean.biome.guardian)
      XCTAssertTrue(w.ocean.valid)
      var clone = try XCTUnwrap(Archive.restore(Archive.pack(w)))
      for _ in 0..<17 {
        w.updateAbyss(0, 1 / 60, &cues)
        clone.updateAbyss(0, 1 / 60, &cues)
      }
      XCTAssertEqual(try Archive.pack(w), try Archive.pack(clone))
      w.updateAbyss(0, giant.kind.duration, &cues)
      XCTAssertNil(w.ocean.giant)
    }
    XCTAssertEqual(w.ocean.encounters, Set(Titan.allCases))
    XCTAssertEqual(w.seed, seed)
    XCTAssertTrue(cues.contains(.danger))
    XCTAssertTrue(cues.contains(.tide))
  }

  func testEveryGuardianAffectsOtherCreatures() {
    var cues = [Sound]()
    for (kind, depth) in zip(Titan.allCases, [Float(80), 40, 130, 170]) {
      var w = habitat(depth, armored: true)
      let age: Float = kind == .ancient ? 2 * 2 * Float.pi / 1.7 : kind.duration * 0.5
      let g = Colossus(kind: kind, center: .zero, yaw: 0, age: age)
      var grazer = Animal(.grazer, g.pos + V(0.5, 0))
      grazer.energy = 60
      w.animals.append(grazer)
      w.abyss?.giant = g
      w.food = [[18, 0]]
      w.updateAbyss(0, 1 / 60, &cues)
      let after = w.animals[1]
      switch kind {
      case .mother:
        XCTAssertGreaterThan(after.energy, grazer.energy)
        XCTAssertLessThan(w.food[0].length, 5)
      case .leviathan: XCTAssertLessThan(after.vel.x, 0)
      case .devourer: XCTAssertLessThan(after.hp, grazer.hp)
      case .ancient: XCTAssertGreaterThan(after.vel.x, 0)
      }
    }
  }
}
