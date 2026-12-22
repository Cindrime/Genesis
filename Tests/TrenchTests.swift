import XCTest
@testable import GenesisCore

final class TrenchTests: XCTestCase {
  private func validate(_ surface: Seascape, file: StaticString = #filePath, line: UInt = #line) {
    XCTAssertGreaterThan(surface.vertices.count, 100, file: file, line: line)
    XCTAssertEqual(surface.indices.count % 3, 0, file: file, line: line)
    for vertex in surface.vertices {
      let n = vertex.n
      let length2 = n.x * n.x + n.y * n.y + n.z * n.z
      XCTAssertEqual(length2, 1, accuracy: 0.0001, file: file, line: line)
      XCTAssertTrue(vertex.p.x.isFinite && vertex.p.y.isFinite && vertex.p.z.isFinite,
                    file: file, line: line)
    }
    guard surface.indices.allSatisfy({ Int($0) < surface.vertices.count }) else {
      return XCTFail("Out-of-range index", file: file, line: line)
    }
    for k in stride(from: 0, to: surface.indices.count, by: 3) {
      let a = surface.vertices[Int(surface.indices[k])].p
      let b = surface.vertices[Int(surface.indices[k + 1])].p - a
      let c = surface.vertices[Int(surface.indices[k + 2])].p - a
      let n = V3(b.y * c.z - b.z * c.y, b.z * c.x - b.x * c.z, b.x * c.y - b.y * c.x)
      XCTAssertGreaterThan(n.x * n.x + n.y * n.y + n.z * n.z, 1e-14, file: file, line: line)
    }
  }

  func testShelfTopologyAndDetailReduction() {
    var counts: [Int] = []
    for high in [true, false] {
      let meshes: [Seascape] = [.shelves(detailed: high), .vaults(detailed: high),
                                .pilgrim(detailed: high), .littoral()]
      for m in meshes { validate(m) }
      let count = meshes.map { $0.indices.count / 3 }.reduce(0, +)
      counts.append(count)
      XCTAssertLessThan(count, 36_000)
      XCTAssertTrue(meshes[0].vertices.allSatisfy { $0.p.y <= -3.30 && $0.p.y > -12.16 })
      XCTAssertTrue(meshes[2].vertices.allSatisfy { abs($0.p.x) <= 4.2 && abs($0.p.y) < 1 })
      XCTAssertTrue(meshes[3].vertices.allSatisfy { abs(V($0.p.x, $0.p.z).length - 22) < 0.34 })
    }
    XCTAssertLessThan(counts[1] * 2, counts[0])
  }

  func testGatesBridgeAboveSwimmingPlaneAtBothDetailLevels() {
    for high in [true, false] {
      let vertices = Seascape.vaults(detailed: high).vertices
      for gate in Trench.gates {
        let local = vertices.map { $0.p - V3(gate.x, 0, gate.y) }.filter { abs($0.z) < 4.2 }
        XCTAssertFalse(local.isEmpty)
        let overhead = local.filter { abs($0.x) < 2.45 }
        XCTAssertFalse(overhead.isEmpty)
        XCTAssertTrue(overhead.allSatisfy { $0.y > 0.97 })
        XCTAssertTrue(local.contains { $0.y < -4.5 && $0.x < -5.3 })
        XCTAssertTrue(local.contains { $0.y < -4.5 && $0.x > 5.3 })
      }
    }
  }

  func testChannelClearanceAndPlantAnchorage() {
    for k in -240...240 {
      let z = Float(k) * 0.1
      XCTAssertLessThan(Trench.height([Trench.axis(z), z]), -12)
      for side: Float in [-1, 1] {
        let width = Trench.width(z, side: side)
        XCTAssertGreaterThan(width, 4)
        XCTAssertGreaterThan(Trench.height([Trench.axis(z) + side * (width + 2), z]), -4.6)
      }
    }
    for i in 0..<62 {
      let a = Float(i) * 2.39996
      let r = sqrt(Float(i) + 0.4) * 3
      let root = Trench.root([r * cos(a), r * sin(a)])
      let p = V(root.x, root.z)
      XCTAssertTrue(Trench.offset(p) < -2.30 || Trench.offset(p) > 2.4)
      XCTAssertEqual(Trench.height(p) - root.y, 0.37, accuracy: 1e-5)
    }
  }

  func testCutawayFollowsCameraDuringOrbitAcrossEveryGate() {
    for hero in Trench.gates {
      for i in 0..<48 {
        let phase = Float(i) * Float.pi / 24
        let target = V3(hero.x, 0, hero.y)
        let eye = target + V3(6 * sin(phase), 7.2, 6 * cos(phase))
        let unpacked = Trench.portal(hero: hero, camera: eye)
        for k in 0...12 {
          let point = target + (eye - target) * (Float(k) / 12)
          let centre = V(unpacked.x, unpacked.y) + V(unpacked.z, unpacked.w) * point.y
          XCTAssertEqual((centre - V(point.x, point.z)).length, 0, accuracy: 1e-5)
        }
      }
    }
  }

  func testMigrationIsPeriodicAndTangentToGully() {
    for i in 0..<960 {
      let t = Float(i) * 0.1
      let rig = Trench.ray(at: t)
      let next = Trench.ray(at: t + 0.02)
      let p = rig.position
      XCTAssertLessThan(abs(p.x - Trench.axis(p.z)), 0.37)
      XCTAssertTrue((-7.55 ... -6.94).contains(p.y))
      XCTAssertEqual(Trench.ray(at: t + 96).position.z, p.z, accuracy: 0.0001)
      if abs(p.z) < 34 {
        let path = V(next.position.x - p.x, next.position.z - p.z).unit
        let look = V(-sin(rig.yaw), -cos(rig.yaw))
        XCTAssertLessThan((path - look).length, 0.02)
      }
    }
  }
}
