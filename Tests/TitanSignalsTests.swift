import XCTest

@testable import GenesisCore

final class TitanSignalsTests: XCTestCase {
  func testBoundaryMatchesActualDamage() {
    for biome in Biome.allCases.dropFirst() {
      let kind = biome.guardian!
      let age = kind == .ancient ? 4 * Float.pi / 1.7 : kind.duration * 0.5
      let g = Colossus(kind: kind, center: .zero, yaw: 0, age: age)
      for factor: Float in [0.999, 1.001] {
        let point = g.pos + V(g.strikeRadius * factor, 0)
        var w = World(seed: 319)
        w.animals = [w.player, Animal(.grazer, point)]
        var sea = Abyss()
        sea.depth = [0, 44, 85, 123, 164][biome.rawValue]
        sea.deepest = sea.depth
        sea.giant = Colossus(kind: kind, center: .zero, yaw: 0, age: age - 1 / 60)
        w.abyss = sea
        var events = [Sound]()
        w.updateAbyss(0, 1 / 60, &events)
        XCTAssertEqual(g.canStrike(at: point), kind.hostile && factor < 1)
        XCTAssertEqual(w.animals[1].hp < 10, g.canStrike(at: point))
      }
    }
  }

  func testPredictionAndWindup() throws {
    for kind in Titan.allCases {
      var giant = Colossus(kind: kind, center: [4, -2], yaw: 1.32, age: 2)
      let ahead = giant.forecast(giant.trailDuration)
      XCTAssertEqual(giant.windingUp, kind == .devourer)
      if giant.windingUp { XCTAssertFalse(giant.canStrike(at: giant.pos)) }
      giant.age += giant.trailDuration
      XCTAssertEqual(giant.pos, ahead)
      XCTAssertFalse(giant.windingUp)
    }
  }

  func testOpticalCrossfadePreservesBiomes() {
    var sea = Abyss()
    for boundary: Float in [32, 72, 108, 156] {
      sea.depth = boundary - 0.01
      let before = sea.hue
      let biome = sea.biome
      sea.depth += 0.02
      XCTAssertNotEqual(sea.biome, biome)
      XCTAssertLessThan(abs((sea.hue - before).max()), 0.01)
      XCTAssertGreaterThan((sea.hue - before).min(), -0.01)
    }
  }
}
