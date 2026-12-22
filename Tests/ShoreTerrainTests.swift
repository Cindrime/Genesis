import XCTest

@testable import GenesisCore

final class ShoreTerrainTests: XCTestCase {
  private func camera(
    _ elapsed: Float, focus: V3 = [0, 0.42, 0], velocity: V = .zero,
    photo: Bool = false, orbit: Float = 0, magnification: Float = 1
  ) -> ShoreCamera {
    ShoreCamera.frame(focus: focus, velocity: velocity, size: 1.19, elapsed: elapsed,
                      photo: photo, orbit: orbit, magnification: magnification)
  }

  /// Perspective projection as a fraction of image width/height.
  private func project(_ point: V3, from pose: ShoreCamera, aspect: Float = 2.16) -> V {
    func unit(_ p: V3) -> V3 { p / sqrt((p * p).sum()) }
    let f = unit(pose.aim - pose.eye)
    let r = unit(V3(-f.z, 0, f.x))
    let u = V3(r.y * f.z - r.z * f.y, r.z * f.x - r.x * f.z, r.x * f.y - r.y * f.x)
    let h = point - pose.eye
    let extent = 2 * tan(Float.pi * 49 / 360) * (f * h).sum()
    return [0.5 + (r * h).sum() / (extent * aspect), 0.5 - (u * h).sum() / extent]
  }

  func testArrivalOpensOnBothMoonsThenTracksLowerThird() {
    let pose = camera(0.3)
    let moons: [V3] = [[-0.46, 0.17, -1], [-0.25, 0.21, -1], [0.16, 0.046, -1]]
    let discs = moons.map { project(pose.eye + $0 * 75, from: pose, aspect: 1.78) }
    XCTAssertTrue(discs.allSatisfy { (0.12...0.87).contains($0.x) && (0.15...0.48).contains($0.y) })
    XCTAssertLessThan(discs[0].x + 0.085, discs[1].x)
    XCTAssertLessThan(discs[1].x, discs[2].x)
    XCTAssertEqual(camera(0).reveal, 0)
    XCTAssertEqual(camera(3.2).reveal, 1)
    var last = camera(0)
    for step in 1...210 {
      let next = camera(Float(step) / 60)
      let view = project([0, 0.42, 0], from: next)
      XCTAssertTrue((0.58...0.76).contains(view.y))
      XCTAssertTrue((0.48...0.52).contains(view.x))
      XCTAssertGreaterThanOrEqual(next.reveal, last.reveal)
      XCTAssertLessThan(abs(next.eye.y - last.eye.y), 0.09)
      last = next
    }
    let tracking = camera(5, velocity: [3, 0])
    XCTAssertGreaterThan(tracking.aim.x, last.aim.x)
    XCTAssertGreaterThan(last.eye.y, 5)
    XCTAssertLessThan(last.aim.y, last.eye.y)
  }

  func testOrbitHoldsSubjectAndClampsMagnification() {
    let focus = V3(13, 0.72, -4)
    for i in 0..<24 {
      let angle = Float(i) * .pi / 12
      let close = camera(5, focus: focus, photo: true, orbit: angle, magnification: 2)
      let far = camera(5, focus: focus, photo: true, orbit: angle, magnification: 0.6)
      let clipped = camera(5, focus: focus, photo: true, orbit: angle, magnification: 4)
      XCTAssertEqual(close, clipped)
      XCTAssertLessThan(close.eye.y, far.eye.y)
      let image = project(focus, from: close)
      XCTAssertEqual(image.x, 0.5, accuracy: 0.001)
      XCTAssertEqual(image.y, 0.57, accuracy: 0.002)
    }
  }

  func testActorHeightAgreesWithPoolAndRim() {
    for center in Shore.pools {
      XCTAssertEqual(Shore.ground(at: center), 0, accuracy: 0.0001)
      XCTAssertEqual(Shore.ground(at: center + V(0, Shore.poolRadius - 0.25)), 0, accuracy: 0.001)
    }
    for i in 0...45 {
      let direction = V(sin(Float(i)), cos(Float(i)))
      XCTAssertGreaterThan(Shore.ground(at: direction * 22), 0.055)
      XCTAssertLessThan(Shore.ground(at: direction * 26), -0.75)
    }
    for z in -16...16 {
      for x in -16...16 {
        let p = V(Float(x), Float(z))
        guard p.length < 21 else { continue }
        let h = Shore.ground(at: p)
        XCTAssertTrue((0...0.31).contains(h))
        XCTAssertLessThan(abs(h - Shore.ground(at: p + V(0.05, 0))), 0.024)
      }
    }
  }

  func testMeshQualityBoundsAndDetailBudget() {
    var counts: [Int] = []
    for high in [false, true] {
      let meshes: [Seascape] = [
        .dawnVault(), .basaltCoast(high: high), .shoreFlora(high: high),
        .shorePlateau(high: high), .shoreNest(high: high),
        .dawnPollen(high: high), .shoreFruit(),
      ]
      var total = 0
      for m in meshes {
        XCTAssertFalse(m.vertices.isEmpty)
        XCTAssertTrue(m.indices.allSatisfy { Int($0) < m.vertices.count })
        XCTAssertEqual(m.indices.count % 3, 0)
        XCTAssertTrue(m.vertices.allSatisfy { v in
          (v.p * v.p).sum().isFinite && (v.uv * v.uv).sum().isFinite &&
            abs((v.n * v.n).sum() - 1) < 0.001
        })
        total += m.indices.count / 3
      }
      counts.append(total)
    }
    print("Shore triangles including one fruit, low / high", counts)
    XCTAssertLessThan(counts[0] * 2, counts[1])
    XCTAssertLessThan(counts[1], 100_000)
  }

  func testRimCannotPlaceTheTrackingCameraInsideACliff() {
    // At maximum zoom-out the photo eye can orbit about 19 units from
    // the swimmer including its lateral offset for off-centre portraits.
    for high in [false, true] {
      let cliffs = Seascape.basaltCoast(high: high)
      let minimum = cliffs.vertices.map { V($0.p.x, $0.p.z).length }.min() ?? 0
      XCTAssertGreaterThan(minimum, 42)
      for side in [-1, 1] {
        let p = V3(0, 0.69, 22 * Float(side))
        let pose = camera(5, focus: p, velocity: [0, 5])
        XCTAssertLessThan(V(pose.eye.x, pose.eye.z).length, minimum - 8)
      }
    }
  }

  func testMaterialZonesNestAndWarningMatchPhysics() {
    let floor = Seascape.shorePlateau(high: true)
    for vertex in floor.vertices {
      let p = V(vertex.p.x, vertex.p.z)
      XCTAssertEqual(vertex.p.y, Shore.ground(at: p), accuracy: 0.0001)
      XCTAssertEqual(vertex.uv.x <= 1, Shore.pool(at: p) != nil)
      XCTAssertEqual(vertex.uv.y < 1, Shore.acid(at: p))
    }
    let nest = Seascape.shoreNest(high: false)
    let disc = nest.vertices.filter { $0.uv.x <= 1 }
    XCTAssertTrue(disc.contains { $0.uv.y > 1 })
    for vertex in disc {
      let p = V(vertex.p.x, vertex.p.z)
      let distance = (p - Shore.nest).length
      XCTAssertEqual(vertex.uv.y * Shore.shockRadius, distance, accuracy: 0.0001)
      XCTAssertGreaterThan(vertex.p.y, Shore.ground(at: p))
    }
  }
}
