import XCTest
@testable import GenesisCore

final class LivingSkinTests: XCTestCase {
  private func isolate(_ role: Organ, high: Bool = true, side: Float? = nil) throws -> Anatomy {
    var dna = DNA()
    dna.ranks[Gene.tendril.rawValue] = 1
    let part = try XCTUnwrap(dna.anatomy().first { tissue in
      tissue.organ == role && (side.map { $0 * tissue.origin.x > 0 } ?? true)
    })
    var anatomy = Anatomy(parts: [part], detailed: high)
    anatomy.physiology = Physiology()
    return anatomy
  }

  func testGutCarriesLuminousMealPastFeedingAnimation() throws {
    for detail in [false, true] {
      var gut = try isolate(.gut, high: detail)
      let indices = gut.indices
      var skin = try isolate(.mantle, high: detail)
      for transit: Float in [0.25, 0.5, 0.75] {
        gut.physiology?.digestion = transit
        skin.physiology = gut.physiology
        gut.pose(0.7, .swim, 0, 0)
        skin.pose(0.7, .swim, 0, 0)
        let meal = try XCTUnwrap(gut.vertices.min { $0.light.y < $1.light.y })
        let transmission = try XCTUnwrap(skin.vertices.max { $0.light.y < $1.light.y })
        XCTAssertEqual(meal.uv.y, transit, accuracy: 0.001)
        XCTAssertLessThan(meal.light.y, -0.95)
        XCTAssertEqual(transmission.uv.y, 0.066 + 0.874 * transit, accuracy: 0.04)
        XCTAssertGreaterThan(transmission.light.y, -0.32)
        XCTAssertEqual(gut.indices, indices)
      }
      gut.physiology?.digestion = 0
      gut.pose(1.7, .idle, 0, 0)
      XCTAssertTrue(gut.vertices.allSatisfy { $0.light.y > -0.04 })
    }
  }

  func testScarDeformsOneFlankAndTravelsWithTheMantle() throws {
    for detail in [false, true] {
      for side: Float in [-1, 1] {
        var skin = try isolate(.mantle, high: detail)
        var clean = skin
        skin.physiology?.scars = [BattleScar(side: side, t: 0.52, severity: 1)]
        var indices: [Int]?
        for (frame, action) in [Motion.idle, .dash, .molt, .swim].enumerated() {
          skin.pose(Float(frame), action, 0.4, 0.7)
          clean.pose(Float(frame), action, 0.4, 0.7)
          let marked = skin.vertices.indices.filter { skin.vertices[$0].light.y < -1 }
          XCTAssertFalse(marked.isEmpty)
          if let indices { XCTAssertEqual(indices, marked) }
          indices = marked
          XCTAssertEqual(skin.indices, clean.indices)
          for i in skin.vertices.indices {
            let v = skin.vertices[i]
            XCTAssertEqual(v.p != clean.vertices[i].p, v.light.y < -1)
            if v.light.y < -1 { XCTAssertGreaterThan((v.uv.x - 0.19) * side, 0) }
          }
        }
      }
    }
  }

  func testSeveredTendrilCannotStretchBackToThePrey() throws {
    var arm = try isolate(.tendril, side: -1)
    let grip = Grasp(index: 1, hunter: Animal(.genesis, .zero), prey: Animal(.warden, [0, -1.6]),
                     height: 0, remaining: 0.15)
    var free = arm
    arm.grasp = grip
    let socket = arm.vertices[0].p
    var last: Float = 0
    for loss: Float in [1, 0.75, 0.5, 0.25, 0] {
      arm.physiology?.leftLoss = loss
      free.physiology = arm.physiology
      arm.pose(0, .idle, 0, 0)
      free.pose(0, .idle, 0, 0)
      let tip = try XCTUnwrap(arm.vertices.last)
      XCTAssertEqual(arm.vertices[0].p, socket)
      XCTAssertGreaterThan(socket.z - tip.p.z, last)
      last = socket.z - tip.p.z
      XCTAssertEqual(tip.light.y, -loss, accuracy: 0.0001)
      if loss == 1 { XCTAssertEqual(tip.p, free.vertices.last?.p) }
      if loss == 0 { XCTAssertNotEqual(tip.p, free.vertices.last?.p) }
    }
  }

  func testEffortAcceleratesPulsesAndOpensGills() throws {
    var heart = try isolate(.heart)
    var resting = heart
    var gill = try isolate(.gill)
    var quietGill = gill
    heart.physiology?.effort = 1
    gill.physiology?.effort = 1
    var restPeaks = 0, activePeaks = 0
    for frame in 0...180 {
      let stamp = Float(frame) / 60
      let previous = heart.vertices[0].light.y
      let previousRest = resting.vertices[0].light.y
      heart.pose(stamp, .idle, 0, 0)
      resting.pose(stamp, .idle, 0, 0)
      if previous >= -0.80 && heart.vertices[0].light.y < -0.80 { activePeaks += 1 }
      if previousRest >= -0.80 && resting.vertices[0].light.y < -0.80 { restPeaks += 1 }
    }
    XCTAssertGreaterThan(activePeaks, restPeaks)
    gill.pose(0.3, .idle, 0, 0)
    quietGill.pose(0.3, .idle, 0, 0)
    XCTAssertNotEqual(gill.vertices.last?.p, quietGill.vertices.last?.p)
    heart.pose(3.1, .death, 1, 0)
    XCTAssertTrue(heart.vertices.allSatisfy { $0.light.y == 0 })
  }
}
