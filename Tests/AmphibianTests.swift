import Foundation
import XCTest
@testable import GenesisCore

final class AmphibianTests: XCTestCase {
  private func length(_ p: V3) -> Float { sqrt((p * p).sum()) }

  func testAdaptationsAreStrictlyAdditiveAndSpeciesAreDistinct() {
    var dna = DNA()
    dna.ranks = [2, 1, 1, 2, 1, 0, 1, 1]
    let aquatic = dna.anatomy()
    var prior = aquatic
    for stage in 0...3 {
      let parts = dna.landAnatomy(adaptation: stage, role: .genesis)
      XCTAssertEqual(Array(parts.prefix(prior.count)), prior)
      XCTAssertEqual(parts.filter { $0.limb?.bone == .lung }.count, stage >= 1 ? 2 : 0)
      XCTAssertEqual(parts.filter { $0.limb?.bone == .leg }.count, stage >= 2 ? 4 : 0)
      XCTAssertEqual(parts.filter { $0.limb?.bone == .toe }.count, stage >= 2 ? 12 : 0)
      XCTAssertEqual(parts.filter { $0.limb?.bone == .rib }.count, stage >= 3 ? 10 : 0)
      XCTAssertEqual(parts.filter { $0.limb?.bone == .vertebra }.count, stage >= 3 ? 7 : 0)
      XCTAssertEqual(parts.filter { $0.limb?.bone == .crest }.count, stage >= 3 ? 5 : 0)
      for organ in parts.dropFirst(prior.count) { XCTAssertEqual(organ.limb?.bone.arrival, stage) }
      prior = parts
    }
    let grazer = dna.landAnatomy(adaptation: 2, role: .grazer)
    let hunter = dna.landAnatomy(adaptation: 2, role: .stalker)
    XCTAssertEqual(grazer.filter { $0.limb?.bone == .toe }.count, 8)
    XCTAssertNotEqual(grazer, hunter)
    XCTAssertEqual(dna.anatomy(), aquatic)
  }

  func testWorldLockedStanceAndDiagonalSwingAtBothRates() {
    for frequency: Float in [30, 60] {
      var a = Animal(.stalker, [-1, -3])
      a.vel = [0, -2.4]
      var gait = Gait(adaptation: 2, role: a.kind)
      var contacts = 0, flights = 0
      for frame in 0...Int(2 * frequency) {
        let t = Float(frame) / frequency
        a.pos = [-1, -3 - t * 2.4]
        let floor = Shore.ground(at: a.pos)
        let height = floor + a.size * 0.62
        let prior = gait.legs
        gait.advance(a, time: t, oxygen: 70, height: height, yaw: 0, ground: Shore.ground(at:))
        let legs = gait.legs
        XCTAssertEqual(legs[0].lift, legs[3].lift, accuracy: 0.0001)
        XCTAssertEqual(legs[1].lift, legs[2].lift, accuracy: 0.0001)
        for i in legs.indices {
          let pose = legs[i]
          let world = a.pos + V(pose.heel.x, pose.heel.z) * a.size
          XCTAssertLessThan((world - pose.landing).length, 0.00001)
          let clearance = height + (pose.heel.y - 0.111) * a.size - Shore.ground(at: world)
          XCTAssertEqual(clearance, pose.lift * 0.18 * a.size, accuracy: 0.0001)
          if frame > 0 && prior[i].lift == 0 && pose.lift == 0 {
            XCTAssertEqual(pose.landing, prior[i].landing, "A planted foot must stay in world space")
            contacts += 1
            for toe in -1...1 {
              let pad = pose.toe(1, digit: toe, side: i % 2 == 0 ? -1 : 1, claw: false)
              let foot = a.pos + V(pad.x, pad.z) * a.size
              let gap = height + pad.y * a.size - Shore.ground(at: foot)
              XCTAssertEqual(gap, 0.018 * a.size, accuracy: 0.0001)
            }
          }
          if pose.lift > 0.5 { flights += 1 }
          let upper = length(pose.knee - pose.hip), lower = length(pose.knee - pose.heel)
          XCTAssertEqual(upper, lower, accuracy: 0.0001)
          XCTAssertLessThan(upper, 0.85)
          XCTAssertEqual(pose.leg(0), pose.hip)
          XCTAssertLessThan(length(pose.leg(1) - pose.pad), 0.00001)
        }
      }
      XCTAssertGreaterThan(contacts, 80)
      XCTAssertGreaterThan(flights, 48)
    }
  }

  func testPivotStopTeleportAndNoSwimmingInPlace() {
    var a = Animal(.frenzy, [4, -2])
    var gait = Gait(adaptation: 3, role: .frenzy)
    var lifted = false
    for frame in 0...60 {
      let angle = Float(min(frame, 34)) * 0.055
      gait.advance(a, time: Float(frame) / 60, oxygen: 75, height: 0.84, yaw: angle,
                   ground: Shore.ground(at:))
      if gait.legs.contains(where: { $0.lift > 0.3 }) { lifted = true }
    }
    XCTAssertTrue(lifted)
    XCTAssertTrue(gait.legs.allSatisfy { $0.lift == 0 })
    let contacts = gait.legs.map(\.landing)
    for frame in 61...90 {
      gait.advance(a, time: Float(frame) / 60, oxygen: 75, height: 0.84, yaw: 34 * 0.055,
                   ground: Shore.ground(at:))
      XCTAssertEqual(gait.legs.map(\.landing), contacts)
    }
    a.pos = [-7, -13]
    gait.advance(a, time: 4, oxygen: 70, height: 0.84, yaw: 0, ground: Shore.ground(at:))
    var fresh = Gait(adaptation: 3, role: .frenzy)
    fresh.advance(a, time: 4, oxygen: 70, height: 0.84, yaw: 0, ground: Shore.ground(at:))
    XCTAssertEqual(gait.legs.map(\.landing), fresh.legs.map(\.landing))
  }

  func testEmergenceUsesBellyWaveUntilLegsGrow() {
    var a = Animal(.genesis, .zero)
    let mantle = a.dna.anatomy()[0]
    var gait = Gait(adaptation: 0, role: .genesis)
    a.vel = [0, -3]
    gait.advance(a, time: 0, oxygen: 70, height: 0.35, yaw: 0, ground: Shore.ground(at:))
    a.pos = [0, -0.13]
    gait.advance(a, time: 0.05, oxygen: 69, height: 0.35, yaw: 0, ground: Shore.ground(at:))
    var head = V3(0, 0, -0.67), tail = V3(0, 0, 0.67)
    gait.shape(&head, tissue: mantle, t: 0.1, growth: 1)
    gait.shape(&tail, tissue: mantle, t: 0.9, growth: 1)
    XCTAssertGreaterThan(abs(head.x - tail.x), 0.06)
    XCTAssertGreaterThan(abs((tail.z - head.z) - 1.34), 0.001)
  }

  func testLungFrequencyRespondsToOxygenAndChangesVertices() {
    let a = Animal(.grazer, .zero)
    let lungs = a.dna.landAnatomy(adaptation: 1, role: a.kind).filter { $0.limb?.bone == .lung }
    var slow = Gait(adaptation: 1, role: a.kind)
    var rapid = slow
    var slowPeaks = 0, rapidPeaks = 0
    var dry = Anatomy(parts: lungs, detailed: true)
    var wet = dry
    var deformation: Float = 0
    for frame in 0...360 {
      let t = Float(frame) / 60
      let low = slow.inspiration, high = rapid.inspiration
      slow.advance(a, time: t, oxygen: 100, height: 0.4, yaw: 0, ground: Shore.ground(at:))
      rapid.advance(a, time: t, oxygen: 4, height: 0.4, yaw: 0, ground: Shore.ground(at:))
      if slow.inspiration >= 0.3 && low < 0.3 { slowPeaks += 1 }
      if rapid.inspiration >= 0.3 && high < 0.3 { rapidPeaks += 1 }
      if frame % 8 == 0 {
        dry.terrestrialGait = rapid
        wet.terrestrialGait = slow
        dry.pose(t, .idle, 0, 0)
        wet.pose(t, .idle, 0, 0)
        XCTAssertTrue(dry.vertices.allSatisfy { $0.light.y <= -10 })
        for index in dry.vertices.indices {
          deformation = max(deformation, length(dry.vertices[index].p - wet.vertices[index].p))
        }
      }
    }
    XCTAssertGreaterThan(rapidPeaks, slowPeaks + 2)
    XCTAssertGreaterThan(deformation, 0.075)
  }

  func testNewSweepsCloseAtBothEndsAndDoNotBreakNormalsDuringGrowth() {
    let a = Animal(.frenzy, .zero)
    let tissues = a.dna.landAnatomy(adaptation: 3, role: a.kind).filter { $0.limb != nil }
    var gait = Gait(adaptation: 3, role: a.kind)
    gait.advance(a, time: 0.4, oxygen: 40, height: 0.69, yaw: 0.7, ground: Shore.ground(at:))
    for quality in [false, true] {
      var mesh = Anatomy(parts: tissues, detailed: quality)
      mesh.terrestrialGait = gait
      mesh.budding = Set(tissues.indices)
      let indices = mesh.indices
      XCTAssertLessThan(mesh.vertices.count, quality ? 4100 : 2100)
      for fraction: Float in [0, 0.2, 0.6, 1] {
        mesh.pose(1, .molt, fraction, 0.75)
        XCTAssertEqual(mesh.indices, indices)
        XCTAssertTrue(mesh.vertices.allSatisfy { length($0.p) < 3.2 && abs(length($0.n) - 1) < 0.003 })
        if fraction == 1 {
          for i in stride(from: 0, to: indices.count, by: 3) {
            let a = mesh.vertices[Int(indices[i])].p
            let b = mesh.vertices[Int(indices[i + 1])].p
            let c = mesh.vertices[Int(indices[i + 2])].p
            XCTAssertTrue(a != b && b != c && c != a)
          }
        }
      }
    }
  }

  #if DEBUG
    func testRealShorePilotReachesAllGaitsAndReturnsToAquaticAnatomy() throws {
      var w = try Pilot.sample()
      let dna = w.player.dna
      XCTAssertTrue(w.emerge())
      XCTAssertEqual(w.amphibianStage(index: 1), 3)
      XCTAssertEqual(w.amphibianStage(index: 2), 2)
      var stages = Set<Int>()
      var mesh: Anatomy?
      var lifted = false
      for frame in 0..<2200 {
        guard let shore = w.shore else { return XCTFail("Lost terrestrial habitat") }
        if w.canAdapt { XCTAssertTrue(w.adapt()) }
        let stage = try XCTUnwrap(w.amphibianStage(index: 0))
        if stages.insert(stage).inserted {
          let parts = dna.landAnatomy(adaptation: stage, role: .genesis)
          var body = Anatomy(parts: parts, detailed: true)
          body.terrestrialGait = Gait(adaptation: stage, role: .genesis)
          body.budding = w.landBuds(in: parts)
          if stage > 0 {
            XCTAssertTrue(w.changingStance)
            XCTAssertFalse(body.budding.isEmpty)
            XCTAssertTrue(body.budding.allSatisfy { parts[$0].limb?.bone.arrival == stage })
          }
          mesh = body
        }
        let t = Float(frame) / 60
        let height = w.bodyY(0, at: t)
        XCTAssertGreaterThan(height, Shore.ground(at: w.player.pos))
        mesh?.terrestrialGait?.advance(w.player, time: t, oxygen: shore.oxygen, height: height,
                                     yaw: w.player.yaw, growth: w.landGrowth, ground: Shore.ground(at:))
        if stage > 1, mesh?.terrestrialGait?.legs.contains(where: { $0.lift > 0.2 }) == true {
          lifted = true
        }
        if frame % 60 == 0 {
          mesh?.pose(t, w.player.action, w.player.progress, w.player.bend)
          XCTAssertTrue(mesh?.vertices.allSatisfy { length($0.p) < 4 } == true)
        }
        if shore.settled { break }
        _ = w.step(Pilot.next(w))
      }
      XCTAssertEqual(stages, [0, 1, 2, 3])
      XCTAssertTrue(lifted)
      XCTAssertTrue(w.shore?.settled == true)
      XCTAssertEqual(w.player.dna, dna)
      w.animals[0].pos = .zero
      XCTAssertTrue(w.submerge())
      XCTAssertNil(w.amphibianStage(index: 0))
      XCTAssertEqual(w.player.dna.anatomy(), dna.anatomy())
    }
  #endif
}
