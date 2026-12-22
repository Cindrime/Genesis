#if GENESIS_REPLAY || (GENESIS_REFERENCE && targetEnvironment(simulator))
import Foundation

#if GENESIS_REPLAY
@testable import GenesisCore
#endif

extension SIMD3 where Scalar == Float { var length3: Float { sqrt((self * self).sum()) } }
typealias RGB = SIMD3<Float>
@inline(__always) func sat(_ x: Float) -> Float { min(1, max(0, x)) }
@inline(__always) func smooth(_ a: Float, _ b: Float, _ x: Float) -> Float {
  let s = sat((x - a) / (b - a))
  return s * s * (3 - 2 * s)
}
@inline(__always) func mix(_ a: RGB, _ b: RGB, _ f: Float) -> RGB { a + (b - a) * f }
@inline(__always) func sq(_ x: Float) -> Float { x * x }
@inline(__always) func p4(_ x: Float) -> Float { sq(sq(x)) }
@inline(__always) func p8(_ x: Float) -> Float { sq(p4(x)) }
@inline(__always) func unit(_ p: V3) -> V3 { p / max(0.00001, sqrt((p * p).sum())) }
@inline(__always) func direction(_ x: V) -> V { x / max(0.00001, sqrt((x * x).sum())) }
@inline(__always) func v3(_ p: V, _ level: Float = 0) -> V3 { V3(p.x, level, p.y) }
@inline(__always) func rotate(_ p: V3, _ c: Float, _ s: Float) -> V3 {
  V3(c * p.x + s * p.z, p.y, c * p.z - s * p.x)
}

struct ReferenceLens {
  let eye, right, down, dir: V3
  let cx, cy, focal, distance: Float
  init(
    _ width: Int, _ height: Int, _ target: V3, _ zoom: Float, _ elevation: Float, _ orbit: Float,
    shift: V = .zero, focalRatio: Float = 1.232
  ) {
    cx = Float(width) * (0.5 + shift.x)
    cy = Float(height) * (0.5 + shift.y)
    focal = Float(height) * focalRatio
    let x = sin(orbit)
    let z = cos(orbit)
    let a = sin(elevation)
    let b = cos(elevation)
    distance = zoom
    eye = target + V3(x * b, a, z * b) * zoom
    right = [z, 0, -x]
    down = [x * a, -b, z * a]
    dir = [-x * b, -a, -z * b]
  }
  @inline(__always) func screen(_ p: V3) -> V3 {
    let v = p - eye
    let z = (v * dir).sum()
    let w = 1 / max(0.01, z)
    return [
      cx + (v * right).sum() * w * focal, cy + (v * down).sum() * w * focal, z > 0.25 ? w : 0,
    ]
  }
}

struct ReferenceSample {
  var p: V3 = .zero
  var n: V3 = .zero
  var tint: RGB = .zero
  var uv: V = .zero
  var pulse: V = .zero
  var alpha: Float = 1
}
enum ReferenceSurface { case matte, valves, skin, vault, film, sand }
struct ReferenceMaterial {
  var surface = ReferenceSurface.matte
  var ink: RGB = [1, 1, 1]
  var intensity: Float = 1
  var hero = false
  var alpha: Float = 1
  var t: Float = 0
}

final class ReferenceFrame {
  let w, h: Int
  private let stone: [Float] = (0..<65536).map { k in
    let x = Float(k & 255) * 0.024543693
    let y = Float(k >> 8) * 0.024543693
    let grain = sin(Float(k) * 113.2 + sin(x * 21.0) + cos(42 * y))
    let strata = 6 * y + 1.23 * sin(x * 3 + sin(y * 4)) + 0.084 * grain
    let dust = 0.79 + 0.073 * grain + 0.12 * cos(strata)
    let line = p8(sat(sin(3 * strata - 0.34 * sin(x * 13))))
    return dust + line * 0.52
  }
  var lens: ReferenceLens
  var rgb: [RGB]
  var depth: [Float]
  var glow: [RGB]
  var output: [UInt8]
  var light = V3(-0.41, 0.88, 0.26)
  init(_ width: Int, _ height: Int) {
    (w, h) = (width, height)
    lens = ReferenceLens(w, h, .zero, 7, 0.94, 0)
    rgb = Array(repeating: .zero, count: w * h)
    depth = Array(repeating: 0, count: w * h)
    glow = Array(repeating: .zero, count: (w / 8) * (h / 8))
    output = Array(repeating: 0, count: w * h * 3)
  }
  func clear(_ hue: RGB, _ time: Float, land: Bool = false) {
    let ray = Float(w) * 0.064
    let beam = (0..<(w + h)).map { i in
      let x = Float(i) / ray + 0.07 * time
      let dim = cos(x * 1.17 + 1.7)
      let a = p8(sat(sin(x * 1.27 + dim)))
      return 0.036 + (0.008 * a + 0.005 * dim + 0.012 * p8(sat(cos(3.21 * x + sin(1.33 * x)))))
    }
    for y in 0..<h {
      let v = Float(y) / Float(h)
      let distance = 1.0 - v
      let start = y * w
      let shift = y / 2
      let backdrop =
        land
        ? mix([0.075, 0.205, 0.28], [0.68, 0.38, 0.21], smooth(0, 0.62, v))
        : V3(0.0008, 0.002, 0.009) + V3(0.0004, 0.013, 0.019) * distance
      for x in 0..<w {
        rgb[start + x] = backdrop + hue * (beam[x + shift] * distance)
        depth[start + x] = 0
      }
    }
  }

  /// Perspective-correct screen-space barycentric interpolation. Depth
  /// is reciprocal camera distance and shared by all opaque meshes.
  func triangles(_ v: [ReferenceSample], _ ix: [UInt32], _ mat: ReferenceMaterial) {
    let shader = mat.surface
    for i in stride(from: 0, to: ix.count, by: 3) {
      let a = v[Int(ix[i])]
      let b = v[Int(ix[i + 1])]
      let c = v[Int(ix[i + 2])]
      if min(a.p.z, b.p.z, c.p.z) <= 0 { continue }
      let l = min(a.p.x, b.p.x, c.p.x)
      let r = max(a.p.x, b.p.x, c.p.x)
      if r < 0 || l >= Float(w) { continue }
      let t = min(a.p.y, b.p.y, c.p.y)
      let bot = max(a.p.y, b.p.y, c.p.y)
      if bot < 0 || t >= Float(h) { continue }
      let left = max(0, Int(l))
      let right = min(w - 1, Int(r))
      let top = max(0, Int(t))
      let bottom = min(h - 1, Int(bot))
      let ab = b.p - a.p
      let ac = c.p - a.p
      let cross = ab.x * ac.y - ab.y * ac.x
      if abs(cross) < 0.001 { continue }
      let invArea = 1 / cross
      let uX = ac.y * invArea
      let uY = -ac.x * invArea
      let vX = -ab.y * invArea
      let vY = ab.x * invArea
      let du = Float(left) + 0.5 - a.p.x
      for y in top...bottom {
        let dy = Float(y) + 0.5 - a.p.y
        var u = du * uX + dy * uY
        var s = du * vX + dy * vY
        for x in left...right {
          defer {
            u += uX
            s += vX
          }
          if u < 0 || s < 0 || u + s > 1 { continue }
          let index = y * w + x
          let z = a.p.z + ab.z * u + ac.z * s
          if z <= depth[index] { continue }
          let one = 1 / z
          let fb = u * b.p.z * one
          let fc = s * c.p.z * one
          let fa = 1 - fb - fc
          var al = (a.alpha * fa + b.alpha * fb + c.alpha * fc) * mat.alpha
          if al <= 0.003 { continue }
          var color = a.tint * fa + b.tint * fb + c.tint * fc
          if shader == .sand {
            let uv = a.uv * fa + b.uv * fb + c.uv * fc
            let row = Int(uv.y * 83) & 255
            let col = Int(uv.x * 71) & 255
            let grain = stone[row * 256 + col]
            color *= grain
            color += V3(0.13, 0.091, 0.066) * max(0, grain - 1.10)
          }
          if shader == .skin || shader == .valves {
            let uv = a.uv * fa + b.uv * fb + c.uv * fc
            let n = unit(a.n * fa + b.n * fb + c.n * fc)
            let rim = sq(1 - sat(abs((n * lens.dir).sum())))
            if shader == .skin {
              let pulse = a.pulse * fa + b.pulse * fb + c.pulse * fc
              color = tissue(uv, pulse, n, rim, mat, &al)
            } else {
              let ribs = p8(sat(cos(37.7 * uv.x + 2 * sin(uv.y * 8 - mat.t))))
              let stars = p8(sat(cos(uv.y * 25.13 - mat.t * 2)))
              let light = 0.029 + 0.15 * sat((n * self.light).sum()) + 0.39 * rim + 0.27 * ribs
              color += mat.ink * (light + stars * ribs * 0.92)
              if uv.x > 1.5 {
                let edge = p4(sat(cos(6.28318 * uv.x)))
                let train = p4(sat(cos(12.566 * uv.y - 3 * mat.t)))
                color += mix(mat.ink, [0.84, 0.72, 0.45], 0.42) * (edge * (0.19 + 0.82 * train))
              }
            }
          }
          color *= mat.intensity
          rgb[index] = al < 0.999 ? mix(rgb[index], color, al) : color
          if al > 0.07 { depth[index] = z }
        }
      }
    }
  }

  @inline(__always)
  private func tissue(
    _ uv: V, _ pulse: V, _ n: V3, _ rim: Float, _ m: ReferenceMaterial, _ alpha: inout Float
  ) -> RGB {
    let x = uv.x
    let t = uv.y
    let time = m.t
    let organ = Int(x + 0.47)
    var ink = m.ink
    switch organ {
    case 1: ink = [0.99, 0.96, 0.46]
    case 2: ink = mix(ink, [0.14, 0.53, 1.0], 0.48)
    case 3: ink *= [0.17, 0.31, 0.52]
    case 4: ink = [1, 0.53, 0.22]
    case 5: ink = V3(0.53, 0.21, 1) * (1.3 + 0.5 * sin(12 * time))
    case 6: ink = [0.19, 0.48, 0.76]
    case 7: ink = [0.47, 1, 0.39]
    case 8: ink = [0.44, 0.28, 1]
    case 9: ink = [0.9, 0.52, 0.1]
    case 10: ink = [0.08, 0.58, 0.66]
    case 11: ink = [0.31, 0.97, 0.45]
    case 12: ink = [0.18, 0.46, 0.98]
    default: break
    }
    let flank = abs((x - Float(organ)) / 0.19 - 1)
    let axis = flank + 0.045 * sin(t * 16 + flank * 3)
    let path = abs(axis - 0.45)
    let branch = t * 6 - 1.36 * path
    let twig = 2 * branch + 2.6 * path
    let rib = abs(branch - branch.rounded())
    let capillary = (1 - smooth(0.006, 0.056, abs(twig - twig.rounded()))) * smooth(0, 0.22, path)
    let vein =
      max(1 - smooth(0, 0.043, path), 0.76 * (1 - smooth(0.01, 0.076, rib))) + 0.36 * capillary
    let flux = p8(sat(cos(7.5 * t + 2 * path - time * 3.1)))
    let key = sat((n * light).sum())
    let glint = p8(p4(sat((n * V3(-0.24, 0.88, 0.41)).sum())))
    var value = 0.036 + 0.49 * key + 1.23 * rim + 0.085 * flux
    let edge =
      V3(0.092, 0.35, 0.61) + V3(sin(1 + 7 * rim + 3 * axis), 0, sin(5 + 7 * rim + 3 * axis)) * 0.16
    if organ == 0 || organ == 2 || organ == 6 {
      let fade = smooth(0, 0.21, t) * (1 - smooth(0.82, 1, t))
      value += vein * fade * (0.34 + 1.1 * flux)
      alpha *= 0.69 + 0.31 * rim
    }
    if organ == 3 { value += 0.42 * p4(sat(cos(18.8496 * axis + sin(3.4 * t)))) }
    if organ == 1 || organ == 5 { value += 0.69 }
    if organ == 21 {
      ink = mix([0.55, 0.09, 0.28], [1, 0.51, 0.38], 0.5 + 0.5 * cos(27 * t + 1.14 * axis))
      value += 0.22 + 0.46 * sat(abs(pulse.y - 0.5) - 10.5) + 0.63 * vein
    }
    if organ == 22 || organ == 23 {
      let sinew = p8(sat(cos(19 * axis + 5 * t)))
      ink = mix(ink * 0.37, ink + [0.09, 0.13, 0.16], sinew)
      ink +=
        V3(0.68, 0.49, 0.15)
        * (organ == 23 ? smooth(0.73, 0.91, t) : 1 - smooth(0, 0.06, abs(t - 0.44)))
      value += 0.26 + 0.4 * vein
    }
    if organ == 24 || organ == 25 {
      let ridge = p4(sat(cos(21 * axis + t * 8)))
      ink =
        organ == 25
        ? mix(ink, [1, 0.24, 0.17], t) : mix([0.36, 0.34, 0.27], [1, 0.82, 0.49], ridge)
      value += 0.29 + 0.32 * ridge
    }
    if organ >= 8 && organ < 21 {
      value += 0.19 + 0.81 * p4(sat(cos(17 * t - 8 * time + 2.8 * axis)))
    }
    var col = ink * value + edge * rim + V3(0.34, 0.52, 0.53) * (glint * 0.84)
    if pulse.x > 0 {
      col +=
        V3(0.26, 0.68, 1) * (pulse.x > 1.5 ? max(0, sin((pulse.x - 2) * Float.pi)) * 0.21 : pulse.x)
    } else if pulse.x < -1.5 {
      alpha *= 0.34
    } else if pulse.x < 0 {
      col = mix(col, [1, 0.13, 0.04], sat(-pulse.x))
    }
    let bio = max(0, abs(pulse.y - 0.5) - 0.5)
    if bio >= 3.5 && bio < 9.5 {
      col = mix(col, bio > 7.5 ? [0.64, 1, 0.08] : [1, 0.18, 0.14], 0.59)
    } else if organ == 7 {
      col += V3(1, 0.84, 0.13) * bio
    } else if organ == 1 {
      col += V3(0.8, 0.27, 0.09) * bio
    } else if organ == 0 && bio > 0 {
      // Anatomy sends -1 for an empty mantle. The bolus moves the signal
      // towards zero, while a scar moves it above one in absolute value.
      let aperture = 1 - smooth(0.18, 0.78, flank)
      col += V3(0.66, 0.72, 0.10) * (sat(1 - bio) * aperture)
      let scar = smooth(1.04, 1.48, bio)
      let stitch = 0.5 + 0.5 * cos(76 * axis + 44 * t)
      let callus = mix([0.40, 0.13, 0.20], [1, 0.69, 0.39], sat(0.12 + 0.38 * stitch + 0.56 * scar))
      col = mix(col, callus, scar)
    }
    return col
  }
}
#endif
