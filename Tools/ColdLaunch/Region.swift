// Extract a display-space RGB region from the raw XCUIScreen PNG. Ignore EXIF
// orientation. The test records the landscape direction at each capture.
import CoreGraphics
import Foundation
import ImageIO

let args = CommandLine.arguments
precondition(args.count == 7)
let url = URL(fileURLWithPath: args[1])
let source = CGImageSourceCreateWithURL(url as CFURL, nil)!
let image = CGImageSourceCreateImageAtIndex(source, 0, nil)!
let w = image.width, h = image.height
let portrait = w == 1290 && h == 2796
precondition(portrait || (w == 2796 && h == 1290))
let left = args[2] == "left"
let x = Int(args[3])!, y = Int(args[4])!, width = Int(args[5])!, height = Int(args[6])!
precondition(x >= 0 && y >= 0 && width > 0 && height > 0 && x + width <= 2796 && y + height <= 1290)

let format = CGBitmapInfo.byteOrder32Big.rawValue | CGImageAlphaInfo.premultipliedLast.rawValue
let context = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4,
                        space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: format)!
context.draw(image, in: CGRect(x: 0, y: 0, width: w, height: h))
let rgba = context.data!.assumingMemoryBound(to: UInt8.self)
var pixels = [UInt8]()
pixels.reserveCapacity(width * height * 3)
withExtendedLifetime(context) {
  for row in y..<(y + height) {
    for column in x..<(x + width) {
      let u = portrait ? (left ? w - 1 - row : row) : column
      let v = portrait ? (left ? column : h - 1 - column) : row
      let p = (v * w + u) * 4
      pixels.append(rgba[p])
      pixels.append(rgba[p + 1])
      pixels.append(rgba[p + 2])
    }
  }
}
FileHandle.standardOutput.write(Data(pixels))
