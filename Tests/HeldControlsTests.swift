import XCTest

@testable import GenesisCore

final class HeldControlsTests: XCTestCase {
  func testReleaseAndCancellationRestorePreviousDepthInEitherOrder() {
    for first in [HeldControls.Key.rise, .dive] {
      let second: HeldControls.Key = first == .rise ? .dive : .rise
      let sign: Float = first == .rise ? -1 : 1
      for finish in [HeldControls.Change.released, .cancelled] {
        var held = HeldControls()
        held.update(first, .pressed(at: 1))
        held.update(second, .pressed(at: 2))
        XCTAssertEqual(held.dive, -sign)
        held.update(first, .pressed(at: 3))
        XCTAssertEqual(held.dive, -sign)
        held.update(second, finish)
        XCTAssertEqual(held.dive, sign)
        held.update(second, .cancelled)
        XCTAssertEqual(held.dive, sign)
        held.update(first, finish)
        XCTAssertEqual(held.dive, 0)
      }
    }
  }

  func testReversedDeliveryAndRemovingTheOlderTouch() {
    var held = HeldControls()
    held.update(.dive, .pressed(at: 2))
    held.update(.rise, .pressed(at: 1))
    XCTAssertEqual(held.dive, 1)
    held.update(.rise, .cancelled)
    XCTAssertEqual(held.dive, 1)
    held.update(.rise, .pressed(at: 3))
    XCTAssertEqual(held.dive, -1)
    held.update(.dive, .released)
    XCTAssertEqual(held.dive, -1)
    held.update(.rise, .released)
    XCTAssertEqual(held.dive, 0)
  }

  func testOnlyInterruptedChargesRequireCancellation() {
    var held = HeldControls()
    held.update(.attack, .pressed(at: 1))
    held.update(.charge, .pressed(at: 2))
    held.update(.rise, .pressed(at: 3))
    XCTAssertTrue(held.attack && held.charge)
    XCTAssertFalse(held.update(.charge, .released))
    XCTAssertFalse(held.update(.charge, .cancelled))
    held.update(.charge, .pressed(at: 4))
    XCTAssertTrue(held.update(.charge, .cancelled))
    XCTAssertFalse(held.charge)
    XCTAssertTrue(held.attack)
    XCTAssertEqual(held.dive, -1)
    held.update(.attack, .cancelled)
    XCTAssertFalse(held.attack)
  }

  func testRetiredHUDCannotRestoreTouchesOrTriggerACharge() {
    var held = HeldControls()
    for key in HeldControls.Key.allCases { held.update(key, .pressed(at: 1)) }
    held.retire()
    for key in HeldControls.Key.allCases {
      XCTAssertFalse(held.update(key, .pressed(at: 2)))
      XCTAssertFalse(held.update(key, .cancelled))
      XCTAssertFalse(held.update(key, .released))
    }
    XCTAssertFalse(held.active)
    XCTAssertEqual(held.dive, 0)
    XCTAssertFalse(held.attack || held.charge)
    var resumed = HeldControls()
    XCTAssertEqual(resumed.dive, 0)
    resumed.update(.rise, .pressed(at: 3))
    XCTAssertEqual(resumed.dive, -1)
  }
}

extension HeldControlsTests {
  func testEveryPressAndReleaseOrder() {
    typealias Key = HeldControls.Key
    func permutations(_ keys: [Key]) -> [[Key]] {
      guard !keys.isEmpty else { return [[]] }
      return keys.flatMap { key in
        permutations(keys.filter { $0 != key }).map { [key] + $0 }
      }
    }
    let sequences = permutations(Key.allCases)
    for begin in sequences {
      for end in sequences {
        var held = HeldControls()
        var expected = begin
        for (index, key) in begin.enumerated() { held.update(key, .pressed(at: Double(index))) }
        for (index, key) in end.enumerated() {
          held.update(key, index.isMultiple(of: 2) ? .released : .cancelled)
          expected.removeAll { $0 == key }
          let depth = expected.last { $0 == .rise || $0 == .dive }
          XCTAssertEqual(held.dive, depth == .rise ? -1 : depth == .dive ? 1 : 0)
          XCTAssertEqual(held.attack, expected.contains(.attack))
          XCTAssertEqual(held.charge, expected.contains(.charge))
        }
      }
    }
  }
}
