import XCTest
@testable import GenesisCore

final class PoseLightTests: XCTestCase {
  func testSecondaryUVUsesOnlyOldPadding() {
    XCTAssertEqual(MemoryLayout<Vertex>.stride, 48)
    XCTAssertEqual(MemoryLayout<Vertex>.offset(of: \.p), 0)
    XCTAssertEqual(MemoryLayout<Vertex>.offset(of: \.n), 16)
    XCTAssertEqual(MemoryLayout<Vertex>.offset(of: \.uv), 32)
    XCTAssertEqual(MemoryLayout<Vertex>.offset(of: \.light), 40)
  }

  func testPoseLightCoversEveryVertexAndResetsBetweenActions() {
    for detail in [false, true] {
      var body = Anatomy(parts: DNA().anatomy(), detailed: detail)
      let uv = body.vertices.map(\.uv)
      let samples: [(Motion, Float, Float)] = [
        (.feed, 0.5, 1), (.swim, 0.5, 0), (.bite, 0.5, 1), (.hit, 0.2, -1),
        (.molt, 0.5, 2.5), (.molt, 0.9, 2.9), (.molt, 1, 3), (.idle, 0, 0),
        (.death, 0.7, 0), (.escape, 0.4, 0), (.dash, 0.7, 0),
      ]
      for (index, sample) in samples.enumerated() {
        let (action, fraction, expected) = sample
        body.pose(Float(index) / 60, action, fraction, 0.2)
        XCTAssertTrue(body.vertices.allSatisfy { $0.light == SIMD2(expected, 0) })
        XCTAssertEqual(body.vertices.map(\.uv), uv)
      }
    }
  }

  func testMoltNeverChangesEncodingAsPetalsOpen() {
    var body = Anatomy(parts: DNA().anatomy(), detailed: true)
    for step in 0...100 {
      let progress = Float(step) / 100
      body.pose(progress * 1.6, .molt, progress, 0)
      XCTAssertTrue(body.vertices.allSatisfy { $0.light.x == 2 + progress })
    }
    body.pose(1.62, .idle, 0, 0)
    XCTAssertTrue(body.vertices.allSatisfy { $0.light.x == 0 })
  }
}
