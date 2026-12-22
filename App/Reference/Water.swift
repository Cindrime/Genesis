#if GENESIS_REPLAY || (GENESIS_REFERENCE && targetEnvironment(simulator))
import Foundation

#if GENESIS_REPLAY
@testable import GenesisCore
#endif

extension ReferenceFrame {
  /// Gaussian light sprites in projected units. Tiny plankton has a pixel
  /// floor so the far plane does not sparkle in and out between camera steps.
  func beam(_ q: V3, _ radius: Float, _ colour: RGB, hard: Float = 0, onTop: Bool = false) {
    let point = lens.screen(q)
    guard point.z > 0 else { return }
    let r = max(0.82, radius * lens.focal * point.z)
    let left = max(0, Int(point.x - r))
    let right = min(w - 1, Int(point.x + r))
    let top = max(0, Int(point.y - r))
    let bottom = min(h - 1, Int(point.y + r))
    if left > right || top > bottom { return }
    let inv = 1 / (r * r)
    for y in top...bottom {
      let dy = sq(Float(y) + 0.5 - point.y) * inv
      for x in left...right {
        let d = sq(Float(x) + 0.5 - point.x) * inv + dy
        if d >= 1 { continue }
        let i = y * w + x
        if onTop || point.z * 1.04 >= depth[i] {
          rgb[i] += colour * (hard > 0 ? (1 - smooth(hard, 1, d)) : p4(1 - d))
        }
      }
    }
  }

  /// Perspective-correct warning ring, at the same radius as simulation.
  func halo(
    _ center: V, _ radius: Float, _ tint: RGB, _ thickness: Float = 0.045,
    haze: Float = 0.004, level: Float = 0.04
  ) {
    guard radius > 0 else { return }
    let p = v3(center, level)
    let q = lens.screen(p)
    let extent = min(Float(w), 1.6 * radius * lens.focal / max(0.12, 1 / max(0.001, q.z) - radius))
    let left = max(0, Int(q.x - extent))
    let right = min(w - 1, Int(q.x + extent))
    let top = max(0, Int(q.y - extent))
    let bottom = min(h - 1, Int(q.y + extent))
    if left > right || top > bottom { return }
    let inv = 1 / lens.focal
    for y in top...bottom {
      let axis = lens.dir + lens.down * ((Float(y) + 0.5 - lens.cy) * inv)
      if axis.y >= -0.02 { continue }
      let distance = (level - lens.eye.y) / axis.y
      let start = lens.eye + axis * distance - p
      let step = lens.right * (inv * distance)
      for x in left...right {
        let i = y * w + x
        if depth[i] > 1 / distance { continue }
        let dx = start + step * (Float(x) + 0.5 - lens.cx)
        let d = sqrt((dx * dx).sum()) - radius
        if d > thickness * 4 { continue }
        let a = 1 / (1 + sq(1.7 * d / thickness))
        rgb[i] += tint * (a * 0.76 + (d < 0 ? haze : 0))
      }
    }
  }

  func finish(
    time: Float, fade: Float = 1, shafts: RGB = [0.022, 0.118, 0.142], land: Bool = false
  ) {
    let gx = w / 8
    let gy = h / 8
    for y in 0..<gy {
      for x in 0..<gx {
        var energy = RGB.zero
        for line in 0..<8 {
          let start = (y * 8 + line) * w + x * 8
          for pixel in start..<(start + 8) {
            let c = rgb[pixel]
            energy += c * smooth(0.04, 0.59, max(c.x, c.y, c.z))
          }
        }
        glow[y * gx + x] = energy * (1.0 / 64)
      }
    }
    func blur(_ src: [RGB], _ radius: Int) -> [RGB] {
      var temp = src
      var dest = src
      let weight: Float = 1 / Float(radius * 2 + 1)
      for y in 0..<gy {
        var sum = RGB.zero
        for x in -radius..<gx + radius {
          sum += src[y * gx + min(gx - 1, max(0, x))]
          if x > radius { sum -= src[y * gx + max(0, x - 2 * radius - 1)] }
          if x >= radius { temp[y * gx + x - radius] = sum * weight }
        }
      }
      for x in 0..<gx {
        var sum = RGB.zero
        for y in -radius..<gy + radius {
          sum += temp[min(gy - 1, max(0, y)) * gx + x]
          if y > radius { sum -= temp[max(0, y - 2 * radius - 1) * gx + x] }
          if y >= radius { dest[(y - radius) * gx + x] = sum * weight }
        }
      }
      return dest
    }
    let tight = blur(blur(glow, 1), 2)
    let wide = blur(blur(tight, 6), 5)
    for i in glow.indices { glow[i] = tight[i] * 0.115 + wide[i] * 0.084 }
    let sun = Float(h) * 0.118
    var comb = [Float](repeating: 0, count: w + h + 8)
    for i in comb.indices {
      let x = Float(i) / sun + 0.12 * time
      let orbit = sin(x * 1.3 + time * 0.04)
      let lamp = sat(0.62 * cos(1.75 * x + 1.86 * orbit) - 0.07 * cos(13.2 * x))
      let shafts = (0.25 + 0.2 * cos(x * 3.1) + lamp * lamp) * sat(0.77 + 0.44 * cos(x * 0.71))
      comb[i] = max(0, shafts)
    }
    let fade = sat(fade)
    let fwidth = Float(w)
    let fheight = Float(h)
    let dark = RGB(repeating: 0.0004)
    let inv: Float = 1 / 8
    for y in 0..<h {
      let v = Float(y) / fheight
      let gy0 = max(0, Float(y) * inv - 0.44)
      let top = Int(gy0) * gx
      let bottom = min(gy - 1, Int(gy0) + 1) * gx
      let fy = gy0 - Float(Int(gy0))
      let phase = Float(y) * 0.49
      let sample = Int(phase)
      let fx = phase - Float(sample)
      let shift = y * w
      for x in 0..<w {
        let i = shift + x
        let gx0 = max(0, Float(x) * inv - 0.44)
        let left = Int(gx0)
        let right = min(gx - 1, left + 1)
        let ax = gx0 - Float(left)
        let a = mix(glow[top + left], glow[top + right], ax)
        let b = mix(glow[bottom + left], glow[bottom + right], ax)
        let bloom = mix(a, b, fy)
        let u = Float(x) / fwidth
        let vignette = sat(1.08 - 1.11 * sq(u - 0.5) - 1.21 * sq(v - 0.46))
        let beam = comb[x + sample] + (comb[x + sample + 1] - comb[x + sample]) * fx
        let mist = shafts * (beam * sq(1 - v) * (land ? 0.18 : 0.46))
        let mask = (1 - 0.84 * smooth(0.70, 1, v)) * (0.32 + 0.68 * smooth(0, 0.18, v))
        var c = (rgb[i] + bloom + mist) * vignette * mask + dark
        let luminance = (c * RGB(0.24, 0.64, 0.12)).sum()
        c = mix(RGB(repeating: luminance), c, 1.13)
        c = c / (V3(repeating: 0.82) + c * 0.83)
        c *= RGB(1.02, 1.03, 1.09)
        let gain: Float = fade * 260
        output[i * 3] = UInt8(clamping: Int(sqrt(max(0, c.x)) * gain))
        output[i * 3 + 1] = UInt8(clamping: Int(sqrt(max(0, c.y)) * gain))
        output[i * 3 + 2] = UInt8(clamping: Int(sqrt(max(0, c.z)) * gain))
      }
    }
  }
}
#endif
