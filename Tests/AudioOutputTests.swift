import XCTest

@testable import GenesisCore

final class AudioOutputTests: XCTestCase {
  func testRemovalRequiresNewGestureEvenAfterRouteRestored() {
    var output = AudioOutput()
    XCTAssertFalse(output.allowsPlayback(enabled: true))
    output.receive(.play)
    XCTAssertTrue(output.allowsPlayback(enabled: true))
    XCTAssertTrue(output.receive(.deviceLost))
    XCTAssertFalse(output.receive(.deviceLost))
    XCTAssertFalse(output.receive(.interruptionEnded))
    XCTAssertFalse(output.allowsPlayback(enabled: true))
    output.receive(.play)
    XCTAssertTrue(output.allowsPlayback(enabled: true))
    XCTAssertFalse(output.allowsPlayback(enabled: false))
  }
  func testDelayedCallEndAndActivationDenial() {
    var output = AudioOutput()
    output.receive(.play)
    XCTAssertTrue(output.receive(.interruptionBegan))
    output.receive(.interruptionEnded)
    XCTAssertFalse(output.allowsPlayback(enabled: true))
    output.receive(.play)
    XCTAssertTrue(output.receive(.activationDenied))
    XCTAssertFalse(output.allowsPlayback(enabled: true))
    output.receive(.play)
    XCTAssertTrue(output.allowsPlayback(enabled: true))
    output.receive(.interruptionBegan)
    // An end notification isn't guaranteed. The next play can request activation.
    output.receive(.play)
    XCTAssertTrue(output.allowsPlayback(enabled: true))
    XCTAssertFalse(output.allowsPlayback(enabled: false))
  }
  func testHeadphoneAndBluetoothFallback() {
    XCTAssertTrue(
      AudioOutput.lostOutput(previous: ["headphones"], current: ["speaker"], removal: true))
    XCTAssertTrue(AudioOutput.lostOutput(previous: ["a2dp"], current: ["receiver"], removal: false))
    XCTAssertTrue(AudioOutput.lostOutput(previous: nil, current: ["speaker"], removal: true))
    XCTAssertFalse(
      AudioOutput.lostOutput(previous: ["speaker"], current: ["speaker"], removal: true))
    XCTAssertFalse(AudioOutput.lostOutput(previous: nil, current: ["headphones"], removal: false))
  }
}
