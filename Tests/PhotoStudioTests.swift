import XCTest

@testable import GenesisCore

final class PhotoStudioTests: XCTestCase {
  func testPortraitAndProfileStayRelativeToHeading() {
    for heading in [Float(-3.1), 0, 1.3, 4.6] {
      let profile = PhotoPose.profile.lens(heading: heading)
      let detail = PhotoPose.detail.lens(heading: heading)
      XCTAssertEqual(cos(profile.orbit - heading), 0, accuracy: 0.00001)
      XCTAssertLessThan(cos(detail.orbit - heading), -0.9)
      XCTAssertGreaterThan(detail.zoom, profile.zoom)
      XCTAssertGreaterThan(profile.zoom, PhotoPose.habitat.lens(heading: heading).zoom)
      for pose in PhotoPose.allCases {
        XCTAssertTrue((0.6...2).contains(pose.lens(heading: heading).zoom))
      }
    }
  }

  func testTimeoutAndLateCompletionAfterReentry() throws {
    var request = PhotoRequest()
    let old = try XCTUnwrap(request.begin())
    XCTAssertNil(request.begin())
    request.cancel()
    XCTAssertFalse(request.finish(old))
    let recent = try XCTUnwrap(request.begin())
    XCTAssertFalse(request.finish(old))
    XCTAssertTrue(request.busy)
    XCTAssertTrue(request.finish(recent))
    XCTAssertFalse(request.finish(recent))
    XCTAssertFalse(request.busy)
  }

  func testSupersededPhotosRemainShareableAndOnlyOldPhotosAreCollected() throws {
    let fm = FileManager.default
    let root = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    let vault = PhotoVault(root: root)
    defer { try? fm.removeItem(at: root) }
    vault.prune()
    let first = try vault.store(Data([1, 2]), token: UUID())
    let second = try vault.store(Data([3, 4]), token: UUID())
    XCTAssertNotEqual(first, second)
    XCTAssertEqual(try Data(contentsOf: first), Data([1, 2]))
    let unrelated = vault.directory.appendingPathComponent("Genesis-unrelated.jpg")
    try Data([5, 6]).write(to: unrelated)
    let stale = Date(timeIntervalSinceNow: -90000)
    for file in [first, unrelated] {
      try fm.setAttributes([.modificationDate: stale], ofItemAtPath: file.path)
    }
    vault.prune()
    XCTAssertFalse(fm.fileExists(atPath: first.path))
    XCTAssertEqual(try Data(contentsOf: second), Data([3, 4]))
    XCTAssertEqual(try Data(contentsOf: unrelated), Data([5, 6]))
  }
}

extension PhotoStudioTests {
  func testLandscapeToolbarBudgets() {
    // Measured in points, not pixels. SwiftUI switches at xxxLarge, also covering accessibility1.
    for width: Double in [480, 568, 667, 668, 736, 814, 932] {
      for size in ["large", "xxxLarge", "accessibility1"] {
        let c = PhotoControls(width: width, enlargedText: size != "large")
        XCTAssertEqual(c.compact, width < 668 || size != "large")
        XCTAssertGreaterThanOrEqual(c.preset, 44)
        XCTAssertLessThanOrEqual(c.minimumWidth, width)
      }
    }
  }
}
