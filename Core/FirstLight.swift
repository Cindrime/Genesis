/// The habitat is hidden in the menu. A lit mantle occupies a patch of the right
/// half of the image, unlike the dark seabed and scattered plankton.
enum FirstLight {
  static let width = 224, height = 104

  static func visible(in rgba: [UInt8]) -> Bool {
    guard rgba.count == width * height * 4 else { return false }
    var bright = 0
    for y in 20..<84 {
      var run = 0
      for x in 108..<214 {
        let i = (y * width + x) * 4
        if max(rgba[i], rgba[i + 1], rgba[i + 2]) >= 160 {
          run += 1
          if run >= 4 { bright += 1 }
          if bright >= 30 { return true }
        } else {
          run = 0
        }
      }
    }
    return false
  }
}
