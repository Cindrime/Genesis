import Foundation

// Polar membrane and two intertwined streams around a luminous nucleus.
var pixels = [UInt8]()
for j in 0..<1024 {
  for i in 0..<1024 {
    let x = Double(i - 512) / 512
    let y = Double(j - 512) / 512
    let r = hypot(x, y)
    let a = atan2(y, x)
    var color = SIMD3<Double>(3, 9, 25) + SIMD3<Double>(3, 44, 58) * exp(-2 * r * r)
    for k in 0..<3 {
      let phase = a + 2.0943951 * Double(k) + 1.4 * r
      let tail = pow(max(0, cos(phase)), 0.5)
      let gap = abs(r - 0.51 - 0.23 * sin(phase))
      let band = exp(-gap / (0.006 + 0.048 * tail))
      let glow = 0.26 * exp(-gap / 0.125)
      let pigment = SIMD3<Double>(20, 246, 209) * (1 - r) + SIMD3<Double>(38, 115, 238) * r
      color += pigment * ((band + glow) * tail * 1.35)
      color += SIMD3<Double>(118, 157, 153) * exp(-gap / 0.009) * tail
    }
    let dot = hypot(x + 0.025, y + 0.025)
    color += SIMD3<Double>(249, 207, 110) * (exp(-pow(r / 0.158, 6)) + 0.55 * exp(-r / 0.24))
    color += SIMD3<Double>(68, 85, 155) * exp(-dot / 0.105)
    for c in 0..<3 { pixels.append(UInt8(clamping: Int(color[c]))) }
  }
}
FileHandle.standardOutput.write(Data(pixels))
