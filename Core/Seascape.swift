import Foundation

/// Shared parametric surfaces. XZ is the swimming plane, -Z is forward.
struct Seascape {
  var vertices = [Vertex]()
  var indices = [UInt32]()

  private static func normal(_ u: V3, _ v: V3) -> V3 {
    let n = V3(u.y * v.z - u.z * v.y, u.z * v.x - u.x * v.z, u.x * v.y - u.y * v.x)
    let len = sqrt(n.x * n.x + n.y * n.y + n.z * n.z)
    return len > 0.000000001 ? n / len : [0, 1, 0]
  }
  /// Sample analytic surfaces including seams. For open ribbons there is no wrap.
  mutating func grid(_ columns: Int, _ rows: Int, point: (Float, Float) -> V3) {
    let offset = vertices.count
    for j in 0...rows {
      let v = Float(j) / Float(rows)
      for i in 0...columns {
        let u = Float(i) / Float(columns)
        let du = point(min(1, u + 0.002), v) - point(max(0, u - 0.002), v)
        let dv = point(u, min(1, v + 0.002)) - point(u, max(0, v - 0.002))
        vertices.append(Vertex(p: point(u, v), n: Self.normal(du, dv), uv: [u, v]))
        if i < columns && j < rows {
          let a = UInt32(offset + j * (columns + 1) + i)
          let b = a + UInt32(columns + 1)
          indices += [a, a + 1, b, b, a + 1, b + 1]
        }
      }
    }
  }

  /// A spiral enclosure of overlapping leaves. The membrane unfurls during the molt.
  static func cocoon() -> Self {
    var mesh = Self()
    for i in 0..<11 {
      let seed = Float(i)
      mesh.grid(6, 23) { u, t in
        let a = seed * 2 * Float.pi / 11 + 0.61 * u + 1.5 * t
        let bud = sin(Float.pi * t)
        let s = pow(max(0, bud), 0.59)
        let r = 0.034 + s * (1.9 + 0.13 * sin(Float.pi * u))
        return [r * cos(a), 0.76 * r * sin(a), 5.24 * t - 2.62]
      }
    }
    return mesh
  }

  /// Rooted colonies with distinct profiles per depth band. One mesh for all stalks.
  static func colony(_ biome: Biome) -> Self {
    var mesh = Self()
    for i in 0..<9 {
      let phase = Float(i) * 2.39996
      let length: Float = 1.6 + 0.68 * cos(phase * 1.6)
      let spread: Float = 0.27 + 0.085 * Float(i)
      mesh.grid(8, 10) { u, v in
        let a = 2 * Float.pi * u
        let b = sin(v * Float.pi)
        let radial: Float
        let height: Float
        switch biome {
        case .cradle:
          radial = 0.07 + 0.16 * b * b
          height = length * 0.68
        case .forest:
          radial = 0.033 + 0.12 * pow(v, 5)
          height = length * 1.32
        case .fissure:
          radial = 0.10 + 0.12 * (1 - v) + 0.03 * cos(7 * v)
          height = length
        case .silence:
          radial = 0.025 + 0.085 * pow(v, 4)
          height = length * 0.82
        case .sanctuary:
          radial = 0.07 + 0.28 * v * v
          height = length * 1.15
        }
        let r = radial * (1 + 0.13 * cos(3 * a + 5 * v))
        let twist = phase + 0.45 * b
        let d = spread * (0.21 + 0.88 * v)
        return [
          r * cos(a) + d * cos(twist), height * v + 0.09 * b * cos(a), r * sin(a) + d * sin(twist),
        ]
      }
    }
    return mesh
  }

  static func giant(_ kind: Titan) -> Self {
    var mesh = Self()
    switch kind {
    case .leviathan:
      // Nine ribbed overlapping armour plates with articulated ventral rudders.
      for i in 0..<9 {
        let q = Float(i) / 9
        mesh.grid(18, 9) { u, v in
          let a = u * 2 * Float.pi
          let r = (0.17 + 0.5 * sin(v * 2.7)) * (1 - 0.81 * q)
          return [r * cos(a), r * sin(a) * 0.66, -1.7 + 3.7 * q + 0.78 * v]
        }
        for sign: Float in [-1, 1] {
          mesh.grid(4, 8) { u, v in
            let taper = 1 - q * 0.55
            let x = (0.15 + 0.84 * v) * taper
            let z = 3.7 * q - 1.6 + 0.64 * v * v + u * (0.46 - 0.4 * v)
            return [sign * x, 0.12 * sin(4 * v + q * 7), z]
          }
        }
      }
      // Two forked jaws joined to the cheek, sweeping shut at the tips.
      for side: Float in [-1, 1] {
        mesh.grid(8, 12) { u, v in
          let a = u * 2 * Float.pi
          let r = 0.019 + 0.148 * (1 - v)
          let gap = 0.26 + 0.17 * sin(v * Float.pi) - 0.125 * v
          return [side * (gap + r * cos(a)), r * sin(a) - 0.08, -1.34 - v * 0.97]
        }
        // Broad asymmetrical fluke. Narrow leading edge, deeply forked tips.
        mesh.grid(6, 10) { u, v in
          let x = 0.036 + v * (0.6 - 0.18 * u)
          let z = 1.86 + v * 0.9 + u * 0.36 * (1 - v * 0.85)
          return [side * x, 0.12 * sin(2.4 * v) * u, z]
        }
      }
    case .mother:
      mesh.grid(48, 22) { u, v in
        let a = u * 2 * Float.pi
        let r = 0.01 + sin(2.6 * v) * (0.86 + 0.06 * cos(12 * a))
        return [cos(a) * r, 0.56 - 0.89 * v + 0.06 * cos(6 * a) * v, sin(a) * r]
      }
      for i in 0..<18 {
        let k = Float(i) * 2.39996
        mesh.grid(3, 14) { u, v in
          let a = k + v * 1.1 + u * 0.07
          let r = 0.43 + 0.52 * v
          return [cos(a) * r, -0.23 - v * 0.45 + 0.12 * sin(9 * v + k), sin(a) * r + 0.74 * v]
        }
      }
    case .devourer:
      // A vortex of inward curling jaws around a deep central funnel.
      for i in 0..<13 {
        let k = Float(i) * 2 * Float.pi / 13
        mesh.grid(5, 16) { u, v in
          let a = k + (u - 0.5) * (0.64 - 0.5 * v) + v * 1.7
          let r = 0.16 + 0.8 * sin(2.21 * v)
          return [cos(a) * r, v * 0.82 - 0.48 + 0.09 * sin(6 * u), sin(a) * r]
        }
      }
    case .ancient:
      // Broad, fluted mantle with overlapping clusters of migrating ridges.
      mesh.grid(48, 20) { u, v in
        let a = u * 2 * Float.pi
        let r = (0.03 + v) * (0.87 + 0.12 * cos(11 * a))
        return [cos(a) * r, 0.32 * cos(v * 3.1) + v * 0.09 * cos(11 * a), sin(a) * r]
      }
      for i in 0..<21 {
        let k = Float(i) * 2.39996
        let d = 0.13 + 0.032 * Float(i)
        mesh.grid(7, 8) { u, v in
          let a = 2 * Float.pi * u
          let r = 0.01 + 0.126 * (1 - v)
          return [
            cos(k) * d + r * cos(a), 0.32 * cos(d * 3.1) + v * 0.28 - 0.06, sin(k) * d + r * sin(a),
          ]
        }
      }
    }
    return mesh
  }
}

/// Physical wake history in world space. Discards history after a teleport.
struct Wake {
  private(set) var path = [V]()
  private var accumulator: Float = 0
  static let count = 18
  mutating func reset() {
    path.removeAll(keepingCapacity: true)
    accumulator = 0
  }
  mutating func advance(_ position: V, dt: Float) {
    if path.first.map({ ($0 - position).length > 3 }) ?? true {
      path = Array(repeating: position, count: Self.count)
      accumulator = 0
    }
    accumulator += dt
    while accumulator >= 1 / 30 {
      accumulator -= 1 / 30
      path.removeLast()
      path.insert(position, at: 0)
    }
    path[0] = position
  }
}
