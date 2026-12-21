import XCTest

@testable import GenesisCore

final class DangerTests: XCTestCase {
  private func arena(_ position: V) -> World {
    var w = World(seed: 55)
    w.animals = [w.player, Animal(.warden, position)]
    w.food = []
    return w
  }

  func testSpineSegmentsAndCapsules() {
    XCTAssertTrue(Spine.touches([0, 0], [1, 0], [0.5, -1], [0.5, 1], clearance: 0))
    XCTAssertTrue(Spine.touches([0, 0], [1, 0], [0.1, 0.1], [0.9, 0.1], clearance: 0.11))
    XCTAssertFalse(Spine.touches([0, 0], [1, 0], [1.2, 0], [1.3, 0], clearance: 0.11))
    XCTAssertTrue(Spine.touches(.zero, .zero, .zero, .zero, clearance: 0))
    let dna = Species.warden.genome
    let mesh = dna.anatomy().filter { $0.organ == .spine }
    XCTAssertEqual(mesh.count, 12)
    var index = 0
    for side: Float in [-1, 1] {
      for grade in 1...2 {
        for row in 0..<3 {
          let spine = Spine(side: side, row: row, grade: grade)
          XCTAssertEqual(spine.origin, mesh[index].origin)
          XCTAssertEqual(spine.extent, mesh[index].extent)
          XCTAssertEqual(spine.point(0).x, side * 0.27)
          index += 1
        }
      }
    }
  }

  func testBroadsideButNotHeadOn() {
    for rotation: Float in [0, 0.8, 1.7, -2.4] {
      var front = arena(V(sin(rotation), cos(rotation)) * 1.5)
      front.animals[1].yaw = rotation
      XCTAssertNil(front.counterTarget)
      front.attack(0)
      XCTAssertEqual(front.player.hp, 100)
      XCTAssertLessThan(front.animals[1].hp, 43)
      for side: Float in [-1, 1] {
        var flank = arena(V(cos(rotation), -sin(rotation)) * side * 1.5)
        flank.animals[1].yaw = rotation
        XCTAssertEqual(flank.counterTarget, 1)
        flank.attack(0)
        XCTAssertLessThan(flank.player.hp, 100)
      }
    }
  }

  func testDischargeCanReachBeyondPhysicalContact() {
    var w = arena([3.05, 0])
    w.animals[0].dna.ranks = [0, 1, 0, 0, 1, 0, 0, 0]
    XCTAssertNil(w.counterTarget)
    w.attack(0)
    XCTAssertEqual(w.player.hp, 100)
    XCTAssertLessThan(w.animals[1].hp, 43)
    XCTAssertNil(w.heldPrey)
    XCTAssertNil(w.animals[1].wounds?.tether)
  }

  func testWarningMatchesActualTargetAndImmunity() {
    var w = arena([1.5, 0])
    w.animals.append(Animal(.dart, [0, -1.2]))
    XCTAssertNil(w.counterTarget)
    w.animals[0].dna.ranks[Gene.volt.rawValue] = 1
    XCTAssertEqual(w.counterTarget, 1)
    w.storedCharge = 1
    XCTAssertNil(w.counterTarget)
    w.animals[0].intent = [1, 0]
    XCTAssertEqual(w.counterTarget, 1)
    w.animals[0].immunity = 0.1
    XCTAssertNil(w.counterTarget)
    w.attack(0, charge: 1)
    XCTAssertEqual(w.player.hp, 100)
  }

  func testVentAlertTracksCurrentAndCrossing() {
    var w = arena([18, 0])
    let v = World.vents[0]
    w.animals[0].pos = v - V(3, 0)
    w.animals[0].vel = [14, 0]
    XCTAssertEqual(w.ventAlert, VentAlert(index: 0, inside: false))
    w.animals[0].vel = [-3, 0]
    XCTAssertNil(w.ventAlert)
    w.animals[0].pos = v - V(1.49, 0)
    w.animals[0].vel = .zero
    XCTAssertEqual(w.ventAlert?.inside, false)
    w.animals[0].pos = v
    XCTAssertEqual(w.ventAlert?.inside, true)
    w.animals[0].hp = 0.01
    _ = w.step(Input(dash: true))
    XCTAssertEqual(w.defeat, .vent)
    XCTAssertNil(w.ventAlert)
  }

  func testDefeatRecordedOnceAndArchived() throws {
    var w = arena([1.4, 0])
    w.animals[0].hp = 1
    w.attack(0)
    XCTAssertEqual(w.defeat, .counter(.warden))
    w.hurt(0, 100, .zero, cause: .vent)
    var loaded = try XCTUnwrap(Archive.restore(Archive.pack(w)))
    XCTAssertEqual(loaded.defeat, .counter(.warden))
    loaded.animals[0].hp = 1
    XCTAssertNil(try Archive.restore(Archive.pack(loaded)))
  }

  func testPressureHeatStarvationAndBiteHaveSeparateReports() {
    var base = arena([0, 1.3])
    base.animals[0].hp = 0.001
    var hungry = base
    hungry.animals[0].energy = 0
    _ = hungry.step(Input())
    XCTAssertEqual(hungry.defeat, .exhaustion)
    var pressure = base
    pressure.abyss = Abyss()
    pressure.abyss?.depth = 55
    pressure.abyss?.deepest = 55
    _ = pressure.step(Input())
    XCTAssertEqual(pressure.defeat, .pressure)
    var heat = base
    heat.animals[0].dna.ranks[Gene.shell.rawValue] = 2
    var layer = Abyss()
    layer.depth = 100
    layer.deepest = 100
    heat.abyss = layer
    _ = heat.step(Input())
    XCTAssertEqual(heat.defeat, .heat)
    base.attack(1)
    XCTAssertEqual(base.defeat, .attack(.warden))
  }
}
