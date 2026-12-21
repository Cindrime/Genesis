import XCTest

@testable import GenesisCore

final class AnatomicalMotion: XCTestCase {
  func testLateralWoundRecoversWithoutMeshReplacement() {
    var m = Anatomy(parts: Morph.larva(fins: 1), detailed: true)
    let topology = m.indices
    let intact = m.vertices.map(\.p)
    m.injury = 1
    m.pose(0, .idle, 0, 0)
    let torn = m.vertices.map(\.p)
    XCTAssertGreaterThan(torn.map(\.x).min()!, intact.map(\.x).min()! + 0.25)
    XCTAssertEqual(torn.map(\.x).max(), intact.map(\.x).max())
    m.injury = 0
    m.pose(0, .idle, 0, 0)
    XCTAssertEqual(m.vertices.map(\.p), intact)
    XCTAssertEqual(m.indices, topology)
  }
  func testSecondFinSpecializations() {
    var d = DNA()
    d.ranks[0] = 2
    let jet = d.anatomy().filter { $0.organ == .fin }
    d.finPath = .sail
    let sail = d.anatomy().filter { $0.organ == .fin }
    XCTAssertEqual(jet.count, 4)
    XCTAssertEqual(jet.prefix(2), sail.prefix(2))
    XCTAssertGreaterThan(sail[2].width, jet[2].width * 2)
    XCTAssertGreaterThan(jet[2].extent.z, sail[2].extent.z)
  }
  func testTendrilLagAndGrip() throws {
    var d = DNA()
    d.ranks[Gene.tendril.rawValue] = 1
    let arm = try XCTUnwrap(d.anatomy().last(where: { $0.organ == .tendril }))
    var moving = Anatomy(parts: [arm], detailed: true)
    moving.pose(0, .swim, 0, 0)
    var direct = Anatomy(parts: [arm], detailed: true)
    let time: Float = 1 / 60
    direct.pose(time, .bite, 0.5, -1)
    moving.pose(time, .bite, 0.5, -1)
    XCTAssertEqual(direct.vertices.first!.p, moving.vertices.first!.p)
    XCTAssertNotEqual(direct.vertices.last!.p, moving.vertices.last!.p)
    var loose = Anatomy(parts: [arm], detailed: true)
    loose.pose(time, .swim, 0, -1)
    XCTAssertLessThan(abs(direct.vertices.last!.p.x), abs(loose.vertices.last!.p.x))
    moving.pose(5, .bite, 0.5, -1)
    direct.pose(5, .bite, 0.5, -1)
    XCTAssertEqual(moving.vertices.last!.p, direct.vertices.last!.p)
  }
  func testApexNormalAndPigmentBounds() {
    var d = DNA()
    d.ranks = Array(repeating: 2, count: 8)
    d.finPath = .sail
    for high in [true, false] {
      var m = Anatomy(parts: d.anatomy(), detailed: high)
      m.budding = Set(m.parts.indices)
      let count = m.indices.count
      XCTAssertLessThan(m.vertices.count, high ? 16000 : 4500)
      for (i, motion) in Motion.allCases.enumerated() {
        for step in 0...2 {
          let t = Float(i * 3 + step) / 30
          m.pose(t, motion, Float(step) * 0.5, cos(t * 6))
          XCTAssertEqual(m.indices.count, count)
          XCTAssertTrue(
            m.vertices.allSatisfy { v in
              let n = v.n
              let valid = abs(n.x * n.x + n.y * n.y + n.z * n.z - 1) < 0.001
              return valid && (0...7).contains(Int(v.uv.x)) && abs(v.p.x) < 4 && abs(v.p.y) < 4
                && abs(v.p.z) < 4
            })
        }
      }
    }
  }

  func testDigestiveWaveAndCardiacContraction() throws {
    let parts = DNA().anatomy()
    func radius(_ m: Anatomy, at t: Float) -> Float {
      let ring = m.vertices.filter { abs($0.uv.y - t) < 0.001 }.map { $0.p.x }
      return (ring.max() ?? 0) - (ring.min() ?? 0)
    }
    var gut = Anatomy(parts: [try XCTUnwrap(parts.first { $0.organ == .gut })], detailed: true)
    gut.pose(0, .feed, 0.25, 0)
    let front = radius(gut, at: 0.25)
    let back = radius(gut, at: 0.75)
    gut.pose(0, .feed, 0.75, 0)
    XCTAssertGreaterThan(front, radius(gut, at: 0.25) * 1.5)
    XCTAssertGreaterThan(radius(gut, at: 0.75), back * 1.5)
    var heart = Anatomy(parts: [try XCTUnwrap(parts.first { $0.organ == .heart })], detailed: true)
    let rest = radius(heart, at: 0.5)
    heart.pose(.pi / 12, .idle, 0, 0)
    XCTAssertGreaterThan(radius(heart, at: 0.5), rest * 1.15)
  }
}
