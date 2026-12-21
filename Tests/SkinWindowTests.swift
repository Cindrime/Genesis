import XCTest

@testable import GenesisCore

final class SkinWindowTests: XCTestCase {
  func testDetailDependsOnPriorRangeEvenAfterPurge() {
    var slot = SkinWindow()
    func sample(_ d: Float, _ shown: Bool) -> SkinWindow.Decision {
      slot.advance(player: false, visible: shown, distance: d, high: true, dt: 0.25)
    }
    XCTAssertEqual(sample(8, false), .absent)
    XCTAssertEqual(sample(4, true), .display(detailed: false, refresh: true))
    XCTAssertEqual(sample(3, true), .display(detailed: true, refresh: true))
    XCTAssertEqual(sample(4, true), .display(detailed: true, refresh: false))
    XCTAssertEqual(sample(8, false), .hide)
    XCTAssertEqual(sample(4, true), .display(detailed: true, refresh: true))
    XCTAssertEqual(sample(8, false), .hide)
    XCTAssertEqual(sample(8, false), .absent)
    XCTAssertEqual(sample(8, false), .absent)
    XCTAssertEqual(sample(8, false), .release)
    XCTAssertEqual(sample(8, false), .absent)
    XCTAssertEqual(sample(4, true), .display(detailed: true, refresh: true))
    XCTAssertEqual(sample(4.65, true), .display(detailed: false, refresh: true))
  }

  func testMemoryWarningNeverPurgesVisibleCreatures() {
    var slot = SkinWindow()
    for high in [true, false, true] {
      XCTAssertEqual(
        slot.advance(player: false, visible: true, distance: 1, high: high, dt: 0.03),
        .display(detailed: high, refresh: true))
      XCTAssertFalse(slot.discardIfHidden())
      XCTAssertEqual(
        slot.advance(player: false, visible: false, distance: 1, high: high, dt: 0.03), .hide)
      XCTAssertTrue(slot.discardIfHidden())
      XCTAssertFalse(slot.discardIfHidden())
    }
  }

  func testPlayerNeverDowngradesAndDoesNotSkipPoses() {
    var slot = SkinWindow()
    for frame in 1...150 {
      let high = (30...90).contains(frame)
      XCTAssertEqual(
        slot.advance(player: true, visible: false, distance: 0, high: high, dt: 1),
        .display(detailed: true, refresh: frame == 1))
      XCTAssertTrue(SkinWindow.scheduled(index: 0, frame: frame, high: high, detailed: true))
      XCTAssertFalse(slot.discardIfHidden())
    }
  }

  func testCadenceAndHysteresisMatchPriorRuleAcrossProfileChanges() {
    var slot = SkinWindow()
    var detailed = false
    for frame in 0..<600 {
      let high = frame % 80 < 40
      let d = 4 + cos(Float(frame) * 0.2)
      let visible = frame % 150 < 78
      let result = slot.advance(
        player: false, visible: visible, distance: d, high: high, dt: 1.0 / 60)
      guard visible else { continue }
      detailed = high && d < (detailed ? 4.65 : 3.65)
      guard case .display(let value, _) = result else { return XCTFail("Missing visible skin") }
      XCTAssertEqual(value, detailed)
      XCTAssertEqual(
        SkinWindow.scheduled(index: 7, frame: frame, high: high, detailed: value),
        (frame + 7) % (high && !detailed ? 3 : 2) == 0)
    }
  }
}
