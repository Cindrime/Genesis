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
