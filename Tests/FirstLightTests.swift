import XCTest
@testable import GenesisCore

final class FirstLightTests: XCTestCase {
  func testMenuRequiresContiguousLightAwayFromEdges() {
    let w = FirstLight.width
    var image = [UInt8](repeating: 0, count: w * FirstLight.height * 4)
    XCTAssertFalse(FirstLight.visible(in: []))
    for y in 0..<FirstLight.height {
      for x in 0..<w {
        let value: UInt8 = x < 90 || y < 15 || x % 4 == 0 ? 255 : 97
        image[(x + y * w) * 4 + 1] = value
        image[(x + y * w) * 4 + 3] = 255
      }
    }
    XCTAssertFalse(FirstLight.visible(in: image))
    for channel in 0...2 {
      var lit = image
      for y in 41...54 {
        for x in 143...149 { lit[(x + y * w) * 4 + channel] = 200 }
      }
      XCTAssertTrue(FirstLight.visible(in: lit))
    }
  }
}
