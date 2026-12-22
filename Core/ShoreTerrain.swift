import Foundation

private func rise(_ a: Float, _ b: Float, _ x: Float) -> Float {
  let s = max(0, min(1, (x - a) / (b - a)))
  return s * s * (3 - 2 * s)
}

extension Shore {
  static func refugeDistance(_ p: V) -> Float {
    var nearest = Float.infinity
    for pool in pools {
      let d = p - pool
      nearest = min(nearest, (d * d).sum())
    }
    return sqrt(nearest)
  }

  /// The same elevation function supports feet, fruit, eggs and landing shadows.
  /// Pools are level. The shelf slopes away only beyond the navigable rim.
  static func ground(at point: V) -> Float {
    let bed = 0.19 + 0.061 * sin(point.x * 0.83 + point.y * 0.45)
    let ridge = 0.042 * cos(point.y * 1.37 - point.x * 0.23)
    let beach = rise(poolRadius - 0.08, poolRadius + 1.49, refugeDistance(point))
    return (bed + ridge) * beach - 1.12 * rise(22.1, 25.8, point.length)
  }
}

/// Physical camera pose. In landscape the horizon opens before the player
/// emerges and climbs while the camera rises behind the first footprints.
struct ShoreCamera: Equatable {
  let eye: V3
  let aim: V3
  let reveal: Float

  static func frame(
    focus: V3, velocity: V, size: Float, elapsed: Float, photo: Bool, orbit: Float,
    magnification: Float
  ) -> Self {
    let phase = rise(0.7, 3.2, elapsed)
    let distance: Float
    let elevation: Float
    let pitch: Float
    let bearing: Float
    let target: V3
    if photo {
      distance = (3.4 + size * 2.3) / min(2, max(0.6, magnification))
      elevation = 0.215
      pitch = 0.15
      bearing = orbit
      target = focus
    } else {
      distance = 4.8 + size * 1.15 + phase * (3.25 + velocity.limited(5).length * 0.12)
      elevation = 0.211 + 0.323 * phase
      pitch = 0.037 + 0.304 * phase
      bearing = -0.035 * (1 - phase)
      let lead = velocity.limited(4) * (0.12 * phase)
      target = focus + V3(lead.x, 0, lead.y)
    }
    let back = V3(sin(bearing), 0, cos(bearing))
    let origin = target + back * distance + V3(0, distance * elevation, 0)
    let look = origin - back * distance - V3(0, distance * pitch, 0)
    return Self(eye: origin, aim: look, reveal: phase)
  }
}

extension Seascape {
  /// One evaluation per vertex on the landscape. Finite differences on
  /// adjacent samples generate continuously varying normals within each patch.
  fileprivate mutating func shorePatch(
    _ width: Int, _ height: Int, band: Float = 0, sample: (Float, Float) -> V3
  ) {
    let base = vertices.count
    let row = width + 1
    for j in 0...height {
      let v = Float(j) / Float(height)
      for i in 0...width {
        let u = Float(i) / Float(width)
        let point = sample(u, v)
        vertices.append(Vertex(p: point, n: .zero, uv: [band + u, v]))
      }
    }
    for j in 0...height {
      for i in 0...width {
        let index = base + j * row + i
        let a = vertices[index + (i < width ? 1 : 0)].p - vertices[index - (i > 0 ? 1 : 0)].p
        let b = vertices[index + (j < height ? row : 0)].p - vertices[index - (j > 0 ? row : 0)].p
        let n = V3(b.y * a.z - b.z * a.y, b.z * a.x - b.x * a.z, b.x * a.y - b.y * a.x)
        let length = sqrt((n * n).sum())
        vertices[index].n = length < 1e-8 ? V3(0, 1, 0) : n / length
        if i < width && j < height {
          let u = UInt32(index)
          let v = UInt32(index + row)
          indices.append(contentsOf: [u, v, u + 1, u + 1, v, v + 1])
        }
      }
    }
  }

  static func shorePlateau(high: Bool) -> Self {
    var m = Self()
    let count = high ? 120 : 76
    // More samples in the walkable basin. The distant violet sea is level.
    func coordinate(_ t: Float) -> Float {
      let distance = 2 * t - 1
      let extra = max(0, abs(distance) - 0.89)
      let edge = (distance < 0 ? -1 : 1) * extra * extra * 3200
      return distance * 27.1 + edge
    }
    m.shorePatch(count, count) { u, v in
      let p = V(coordinate(u), coordinate(v))
      return V3(p.x, Shore.ground(at: p), p.y)
    }
    for i in m.vertices.indices {
      let p = V(m.vertices[i].p.x, m.vertices[i].p.z)
      var gap = Float.infinity
      for hazard in Shore.hazards { gap = min(gap, (p - hazard).length) }
      m.vertices[i].uv = V(Shore.refugeDistance(p) / Shore.poolRadius, gap / Shore.hazardRadius)
    }
    return m
  }

  static func dawnVault() -> Self {
    var m = Self()
    m.shorePatch(32, 16) { u, v in
      let azimuth = u * 2 * Float.pi
      let h = (v - 0.5) * Float.pi
      return V3(cos(h) * cos(azimuth), sin(h), cos(h) * sin(azimuth)) * 96
    }
    return m
  }

  /// Staggered cuesta ridges and eroded columns leave a saddle for the sunrise.
  static func basaltCoast(high: Bool) -> Self {
    var m = Self()
    let tau = 2 * Float.pi
    func bearing(_ a: Float) -> V3 { V3(sin(a), 0, -cos(a)) }
    for ring in 0..<2 {
      let s = Float(ring)
      m.shorePatch(high ? 228 : 130, 9, band: 2 * s) { u, v in
        let a = tau * u
        let ridge = 0.72 + 0.21 * cos(13 * a + s) + 0.19 * cos(7 * a + s) + 0.07 * sin(43 * a)
        let opening = rise(0.07, 0.72, abs(sin(a - 0.04)))
        let cap = max(0.1, (6 + s * 4.6) * ridge * opening)
        let y = -1.32 + min(1, v * 1.26) * (cap + 1.48)
        let radius = 30 + 9 * s + 3.2 * v + 2 * sin(9 * a + s) + 0.38 * sin(y * 4 + 9 * a)
        return bearing(a) * radius + V3(0, y, 0)
      }
    }
    let towers = high ? 62 : 34
    for i in 0..<towers {
      let f = Float(i)
      let a = f * 2.399963
      let gate = rise(0.32, 0.72, abs(sin(a)))
      let height = (2.1 + 6.7 * gate) * (0.72 + 0.35 * sin(5.1 * f))
      let center = bearing(a) * (27.8 + 1.55 * sin(f * 3.1))
      let span = 0.69 + 1.45 * (0.5 + 0.5 * cos(f * 1.73))
      m.shorePatch(7, high ? 7 : 5, band: 4) { u, v in
        let angle = a + tau * u
        let ledge = 0.17 * cos(v * 12 + f)
        let taper = 1.35 - 0.8 * v + ledge
        let radius = span * taper * (1 - rise(0.83, 1, v))
        let tilt = 0.5 * v * sin(f) + 0.24 * sin(3 * v)
        let y = -1.3 + v * (height + 1.35) + 0.17 * radius * sin(3 * angle)
        return center + V3(tilt + radius * cos(angle), y, radius * sin(angle))
      }
    }
    // Keep the full photo orbit clear even at the southern edge. Preserve
    // the original angular silhouette from the 1.7 m high arrival camera.
    for i in m.vertices.indices {
      let p = m.vertices[i].p
      let r = V(p.x, p.z).length
      let scale = (r + 20) / r
      let height = 1.7 + (p.y - 1.7) * ((r + 26) / (r + 6))
      m.vertices[i].p = [p.x * scale, max(-1.32, height), p.z * scale]
    }
    return m
  }

  /// Ribbons curl outward into fluted, translucent-looking leaves. Larger fans
  /// ring the crater, shorter shoots surround water without hiding the path.
  static func shoreFlora(high: Bool) -> Self {
    var m = Self()
    let tau = 2 * Float.pi
    func rosette(_ p: V, size: Float, phase: Float, stalks: Int, crown: Bool) {
      let root = V3(p.x, Shore.ground(at: p) - 0.032, p.y)
      for k in 0..<stalks {
        let seed = phase + 2.399963 * Float(k)
        let h = size * (0.74 + 0.22 * sin(seed * 1.4))
        let fan: Float = k % 3 == 0 ? 0.85 : 0.48
        let band: Float = crown ? 4 : k % 3 == 0 ? 2 : 0
        m.shorePatch(high ? 3 : 2, crown ? 7 : 4, band: band) { u, v in
          let w = 2 * u - 1
          let a = seed + 0.8 * v
          let fluting = 0.18 + 0.09 * cos(6 * v)
          let width = (0.002 + pow(max(0, sin(Float.pi * v)), 0.7) * fluting) * w
          let spread = 0.04 + fan * v * v + abs(w) * abs(width) * 0.55
          let y = sin(v * 1.86) - 0.39 * fan * pow(v, 4)
          let x = cos(a) * spread - sin(a) * width
          let z = sin(a) * spread + cos(a) * width
          return root + V3(x, y, z) * h
        }
      }
      if crown {
        let height = size * 1.18
        m.shorePatch(8, 10, band: 6) { u, v in
          let a = tau * u + 0.75 * v
          let bell = rise(0.63, 0.94, v) * (1 - rise(0.88, 1, v))
          let r = 0.03 + bell * (0.108 + 0.02 * sin(5 * a + phase))
          let lean = 0.153 * sin(v * 2.2 + phase) * v
          return root + V3(lean + r * cos(a), v, r * sin(a)) * height
        }
      }
    }
    for i in 0..<(high ? 132 : 70) {
      let f = Float(i)
      let a = f * 2.399963
      let r = 4.3 + 16 * sqrt((f * 0.617).truncatingRemainder(dividingBy: 1))
      let p = V(cos(a), sin(a)) * r
      guard Shore.refugeDistance(p) > Shore.poolRadius + 0.38,
        (p - Shore.nest).length > Shore.rootRadius + 0.5,
        !Shore.hazards.contains(where: { ($0 - p).length < Shore.hazardRadius + 0.32 })
      else { continue }
      let tall = r > 15 && i % 4 == 0
      let height: Float = tall ? 1.1 + 0.44 * sin(a) : 0.36 + 0.18 * cos(4 * a)
      rosette(p, size: height, phase: a, stalks: high ? 5 : 4, crown: tall)
    }
    for pool in Shore.pools {
      for i in 0..<(high ? 8 : 5) {
        let a = Float(i) * 2.399963 + 0.3
        let offset = V(cos(a), sin(a)) * (Shore.poolRadius + 0.62)
        if abs(offset.x) < 1.4 && pool == .zero { continue }
        rosette(pool + offset, size: 0.61 + 0.21 * cos(a), phase: a, stalks: 5, crown: i % 3 == 0)
      }
    }
    for i in 0..<(high ? 28 : 18) {
      let a = Float(i) * 2.399963
      let p = V(cos(a), sin(a)) * 34.6
      let h: Float = abs(cos(a)) < 0.51 ? 1.45 : 5.2 + 1.67 * cos(3 * a)
      rosette(p, size: h, phase: a, stalks: high ? 9 : 6, crown: true)
    }
    return m
  }

  static func shoreFruit() -> Self {
    var m = Self()
    m.shorePatch(10, 7) { u, v in
      let a = 2 * Float.pi * u
      let r = 0.116 * sin(v * Float.pi) * (1 + 0.15 * sin(5 * a + v * 1.5))
      return [cos(a) * r, v * 0.29, sin(a) * r]
    }
    for i in 0..<4 {
      let phase = Float(i) * Float.pi / 2
      m.shorePatch(2, 4, band: 2) { u, v in
        let r = 0.19 * v
        let a = phase + (u - 0.5) * (0.15 + 1.5 * sin(v * Float.pi)) + v * 0.53
        return [r * cos(a), 0.024 + v * v * 0.14, r * sin(a)]
      }
    }
    return m
  }

  static func dawnPollen(high: Bool) -> Self {
    var m = Self()
    for i in 0..<(high ? 440 : 168) {
      let f = Float(i)
      let a = 2.399963 * f
      let r = 22 * sqrt((f * 0.75487).truncatingRemainder(dividingBy: 1))
      let y = 0.6 + 2.4 * (f * 0.57721).truncatingRemainder(dividingBy: 1)
      let origin = V3(r * cos(a), y, r * sin(a))
      let scale = 0.014 + 0.019 * (1 + sin(f))
      m.shorePatch(1, 1) { u, v in
        origin + V3(u - 0.5, (v - 0.5) * 1.4, (v - 0.5) * 0.7) * scale
      }
    }
    return m
  }

  static func shoreNest(high: Bool) -> Self {
    var m = Self()
    let tau = 2 * Float.pi
    m.shorePatch(high ? 92 : 56, high ? 18 : 12) { u, v in
      let a = tau * u
      let offset = V(cos(a), sin(a)) * ((Shore.shockRadius + 0.16) * v)
      let p = Shore.nest + offset
      return [p.x, Shore.ground(at: p) + 0.039, p.y]
    }
    // Keep the lethal ring exactly on the gameplay radius even though the
    // mesh continues past it to hold the outer fringe of the warning.
    let fringe = (Shore.shockRadius + 0.16) / Shore.shockRadius
    for i in m.vertices.indices { m.vertices[i].uv.y *= fringe }
    for i in 0..<18 {
      let phase = tau * Float(i) / 18
      m.shorePatch(4, high ? 9 : 5, band: 2) { u, v in
        let a = phase + 0.23 * v + (u - 0.5) * (0.025 + 0.32 * sin(v * Float.pi))
        let r = Shore.rootRadius - 0.46 + 0.24 * sin(3 * phase) + v * 0.58
        let p = Shore.nest + V(cos(a), sin(a)) * r
        let y = (0.38 + 0.2 * sin(phase * 7)) * v * v + 0.07 * sin(v * Float.pi)
        return [p.x, Shore.ground(at: p) + 0.032 + y, p.y]
      }
    }
    return m
  }
}
