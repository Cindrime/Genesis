import XCTest

@testable import GenesisCore

final class Waves: XCTestCase {
  func testSoundBank() {
    var sizes = Set<Int>()
    for cue in Sound.allCases {
      let pcm = cue.render()
      sizes.insert(pcm.count)
      XCTAssertEqual(pcm.first, 0)
      XCTAssertTrue(pcm.allSatisfy { $0.isFinite && abs($0) < 1 })
      XCTAssertGreaterThan(pcm.reduce(Float(0)) { $0 + $1 * $1 } / Float(pcm.count), 0.0001)
      XCTAssertLessThan(abs(pcm.last!), 0.001)
    }
    XCTAssertEqual(sizes.count, Sound.allCases.count)
  }
}
