import XCTest
@testable import GenesisCore

final class PelagicWeatherTests: XCTestCase {
  private func specimen(_ seconds: Float, _ position: V = .zero) -> World {
    var w = World(seed: 1242)
    w.animals = [w.player]
    w.animals[0].pos = position
    w.animals[0].energy = 60
    w.food = []
    w.tick = Int(seconds * 60)
    w.clock = seconds
    return w
  }

  func testCrossingAndEyeAreDifferentPhysicalRegions() {
    var crossing = specimen(20)
    let school = crossing.pelagic
    XCTAssertEqual(school.shoal(at: .zero), 1)
    XCTAssertEqual(school.shoal(at: school.heading * 4.2), 0)
    XCTAssertEqual(school.shoal(at: V(-school.heading.y, school.heading.x) * 2.5), 0)
    XCTAssertEqual(school.storm(at: .zero), 0)
    XCTAssertTrue(crossing.pelagicNotice?.contains("Banco") == true)
    var center = specimen(52)
    var ring = specimen(52, [3,0])
    let storm = center.pelagic
    XCTAssertEqual(storm.eye, .zero)
    XCTAssertEqual(storm.storm(at: [1.65,0]), 0)
    XCTAssertEqual(storm.storm(at: [3,0]), 1)
    XCTAssertEqual(storm.storm(at: [6.25,0]), 0)
    XCTAssertTrue(center.pelagicNotice?.contains("riparo") == true)
    XCTAssertTrue(ring.pelagicNotice?.contains("Spore") == true)
    let calm = V(sin(52 * 0.23), cos(3 * 0.27)) * 0.43
    XCTAssertEqual(storm.flow(at: [3,0]).y, calm.y + 1.13, accuracy: 0.0001)
    XCTAssertGreaterThan(storm.energyRate(at: [3,0], shell: 2), storm.energyRate(at: [3,0], shell: 0))
    let point: V = [3,0]
    XCTAssertEqual(ring.current(point), storm.flow(at: point))
    for _ in 0..<18 {
      _ = crossing.step(Input())
      _ = center.step(Input())
      _ = ring.step(Input())
    }
    XCTAssertGreaterThan(crossing.player.energy, 60.75)
    XCTAssertGreaterThan(center.player.energy, ring.player.energy + 0.5)
    XCTAssertGreaterThan(ring.player.pos.y, 0.26)
    XCTAssertEqual(crossing.mass, 0)
  }

  func testSignalsWindAndBoundaries() {
    let spot: V = [3, 0]
    let base = PelagicWeather(clock: 0, depth: 0)
    XCTAssertEqual(base.umbra(at: .zero), 0)
    XCTAssertEqual(base.umbra(at: [9,-5]), 1)
    XCTAssertEqual(base.umbra(at: [-12,9]), 1)
    let other = PelagicWeather(clock: 72, depth: 0)
    XCTAssertGreaterThan((base.heading - other.heading).length, 1)
    for i in 0...576 {
      let f = PelagicWeather(clock: Float(i) / 2, depth: 120)
      XCTAssertEqual(f.umbra(at: .zero), 1)
      XCTAssertTrue((0...1).contains(f.storm(at: spot)))
      XCTAssertTrue((0...1).contains(f.shoal(at: spot)))
      XCTAssertEqual(f.stormPower * f.schoolPower, 0)
      XCTAssertLessThan(f.flow(at: spot).length, 1.8)
      if f.schoolPower > 0 { XCTAssertEqual(f.stormPower, 0) }
    }
  }

  func testUmbraAndAntennaeDetermineSeedBearing() {
    var w = specimen(0, [9,-5])
    w.animals[0].energy = 15
    w.food = [V(9, -10.3)]
    XCTAssertLessThan(w.pelagicSight(for: w.player), 5.3)
    XCTAssertNil(w.seedGuide)
    w.animals[0].dna.ranks[Gene.antenna.rawValue] = 1
    XCTAssertGreaterThan(w.pelagicSight(for: w.player), 5.3)
    XCTAssertEqual(w.seedGuide?.point, [9,-10.3])
    XCTAssertTrue(w.pelagicNotice?.contains("Sensori") == true)
  }

  func testStormRecoveryAndRNG() throws {
    var w = specimen(51, [3,0])
    let seed = w.seed
    w.animals.append(Animal(.dart, [3.2,0]))
    w.animals[1].energy = 50
    w.exchangePlankton(w.pelagic, dt: 0.2)
    XCTAssertLessThan(w.animals[1].energy, 50)
    XCTAssertEqual(w.seed, seed)
    var resumed = try XCTUnwrap(Archive.restore(Archive.pack(w)))
    for _ in 0..<100 {
      _ = w.step(Input())
      _ = resumed.step(Input())
    }
    XCTAssertEqual(try Archive.pack(w), try Archive.pack(resumed))
    XCTAssertEqual(w.pelagic.eye, resumed.pelagic.eye)
  }

  func testLanternGeometryBudgetsAndDirections() {
    for detail in [false, true] {
      let mesh = Seascape.lanterns(detailed: detail)
      let count = detail ? 43 : 17
      XCTAssertEqual(mesh.vertices.count, count * (detail ? 108 : 56))
      XCTAssertEqual(mesh.indices.count, count * (detail ? 528 : 252))
      XCTAssertTrue(mesh.indices.allSatisfy { Int($0) < mesh.vertices.count })
      XCTAssertEqual(Set(mesh.vertices.map { Int($0.uv.x) }).count, count)
      for v in mesh.vertices {
        XCTAssertLessThan(abs(v.p.x), 4.2)
        XCTAssertLessThan(abs(v.p.z), 2.45)
        XCTAssertTrue((-1...0).contains(v.uv.y))
        XCTAssertEqual((v.n * v.n).sum(), 1, accuracy: 0.001)
      }
    }
  }
}
