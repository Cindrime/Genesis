import XCTest

@testable import GenesisCore

final class CadenceTests: XCTestCase {
  func testOutliersPauseAndProfileSwitch() {
    var c = Cadence()
    for i in 0...95 { c.sample(Double(i) / 60, high: true, active: true) }
    for i in 1...5 { c.sample(95.0 / 60 + Double(i) / 20, high: true, active: true) }
    XCTAssertEqual(c.fast.count, 100)
    XCTAssertEqual(c.fast.late, 5)
    XCTAssertEqual(c.fast.percentile(95), 17)
    XCTAssertEqual(c.fast.percentile(96), 50)
    c.sample(2, high: true, active: false)
    c.sample(600, high: true, active: true)
    c.sample(610, high: false, active: true)
    c.sample(610 + 1.0 / 30, high: false, active: true)
    XCTAssertEqual(c.fast.count, 100)
    XCTAssertEqual(c.eco.count, 1)
    XCTAssertEqual(c.eco.percentile(50), 33)
    XCTAssertEqual(c.eco.late, 0)
  }
}

extension CadenceTests {
  func testInterruptedWithoutInactiveFrameDoesNotRecordBackgroundDuration() {
    var c = Cadence()
    c.sample(1234, high: true, active: true)
    c.sample(1234.02, high: true, active: true)
    c.interrupt()
    c.interrupt()
    c.sample(98765, high: true, active: true)
    c.sample(98765.03, high: true, active: true)
    XCTAssertEqual(c.fast.count, 2)
    XCTAssertEqual(c.fast.seconds, 0.05, accuracy: 1e-8)
    XCTAssertEqual(c.fast.late, 1)
    XCTAssertTrue(c.hasSamples)
    XCTAssertFalse(c.report.contains("98765"))
    XCTAssertTrue(c.report.contains("50,00%"))
    XCTAssertTrue(c.report.contains("30 Hz · nessun campione"))
  }

  func testProfileDurationsAndTailPercentiles() {
    var c = Cadence()
    XCTAssertFalse(c.hasSamples)
    XCTAssertFalse(c.fast.shortSession)
    XCTAssertFalse(c.report.contains("p50 0 ms"))
    for i in 0...36000 { c.sample(Double(i) / 60, high: true, active: true) }
    XCTAssertEqual(c.fast.count, 36000)
    XCTAssertEqual(c.fast.seconds, 600, accuracy: 1e-8)
    XCTAssertFalse(c.fast.shortSession)
    XCTAssertTrue(c.report.contains("60 Hz · 10 min 0 s"))
    var timestamp = 104000.0
    c.sample(timestamp, high: false, active: true)
    for i in 0..<100 {
      timestamp += i < 94 ? 0.033 : i < 98 ? 0.050 : i == 98 ? 0.127 : 1.5
      c.sample(timestamp, high: false, active: true)
    }
    XCTAssertTrue(c.eco.shortSession)
    XCTAssertEqual(c.eco.late, 2)
    XCTAssertEqual(c.eco.percentile(100), 1000)
    XCTAssertTrue(c.report.contains("30 Hz · 0 min 4 s · sessione breve"))
    XCTAssertTrue(c.report.contains("p50 33 ms · p95 50 ms · p99 127 ms"))
    XCTAssertTrue(c.report.contains("Oltre 50 ms · 2 ritardi su 100 intervalli (2,00%)"))
    XCTAssertTrue(c.report.contains("GPU"))
  }

  func testMalformedClockAndClippedOutliers() {
    var c = Cadence()
    for t: Double in [2, 1, 1500, .nan, 2000, .infinity, -1, 2700, 2700, 3300] {
      c.sample(t, high: true, active: true)
    }
    XCTAssertFalse(c.hasSamples)
    c.sample(3300.9998, high: true, active: true)
    c.sample(3302.9998, high: true, active: true)
    XCTAssertTrue(c.report.contains("p50 999 ms · p95 ≥1 s · p99 ≥1 s"))
    XCTAssertEqual(c.fast.seconds, 2.9998, accuracy: 1e-8)
  }

  func testLateThresholdBeforeRounding() {
    var c = Cadence()
    for t: Double in [16384, 16384.025, 16384.0501] { c.sample(t, high: true, active: true) }
    XCTAssertEqual(c.fast.late, 1)
    XCTAssertEqual(c.fast.percentile(99), 25)
    XCTAssertTrue(c.report.contains("Oltre 25 ms · 1 ritardo su 2 intervalli"))
  }
}
