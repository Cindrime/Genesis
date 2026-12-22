import Foundation

extension Seascape {
  /// One continuous GPU batch for body, species-specific apparatus and
  /// three organ sockets. The extra UV bands mark filaments and ampullae.
  static func monument(_ kind: Titan) -> Self {
    var mesh = Self.giant(kind)
    let apparatus = mesh.vertices.count
    switch kind {
    case .leviathan:
      // Paired branchial sails, serrated back and heat sinks on the neck.
      for side: Float in [-1, 1] {
        for j in 0..<6 {
          let row = Float(j)
          mesh.grid(5, 9) { u, v in
            let length = 1 - row * 0.081
            let arch = sin(v * Float.pi)
            let x = length * (0.25 + 0.88 * v + 0.22 * arch)
            let y = (0.18 + 0.24 * arch + 0.08 * sin(u * Float.pi)) * length
            let z = -1.42 + row * 0.36 + 0.75 * v * v + u * (0.32 - 0.29 * v)
            return [x * side, y, z]
          }
        }
        mesh.grid(6, 25) { u, v in
          let a = 2 * Float.pi * u
          let r = 0.011 + 0.074 * (1 - v)
          return [side * (0.34 + 0.58 * v + r * cos(a)), 0.14 + 0.21 * sin(v * 6) + r * sin(a),
                  -1.4 - 1.22 * v]
        }
      }
      mesh.grid(5, 48) { u, v in
        let rib = pow(abs(sin(v * Float.pi * 8)), 0.65)
        let h = (0.18 + u * (0.28 + 0.32 * rib)) * (1 - 0.74 * v)
        return [0.026 * sin(v * 23) * u, h, -1.45 + v * 3.78 + 0.18 * u]
      }
    case .mother:
      // A pleated secondary bell and paired curtains of reproductive threads.
      mesh.grid(72, 10) { u, v in
        let a = u * 2 * Float.pi
        let flare = 0.52 + 0.7 * v
        let r = flare + v * (0.12 * cos(12 * a) + 0.025 * sin(24 * a))
        return [r * cos(a), 0.32 - 0.62 * v + 0.14 * v * sin(12 * a), r * sin(a)]
      }
      for i in 0..<12 {
        let a = Float(i) * Float.pi / 6
        mesh.grid(4, 17) { u, v in
          let thread = 0.063 * (1 - v) + 0.011
          let x = cos(a) * (0.65 + 0.5 * v) + thread * cos(u * 6.2832)
          let y = -0.22 + 0.11 * sin(10 * v + 3 * a) + thread * sin(u * 6.2832)
          let z = 0.6 * sin(a) + v * (1.66 + 0.34 * cos(5 * a))
          return [x + 0.18 * sin(v * 6 + a), y, z]
        }
      }
    case .devourer:
      // Long barbed hunting fans on one side of the maw. The two spirals
      // turn in opposite directions and expose an inner ring of hooked teeth.
      for i in 0..<13 {
        let a = Float(i) * 2 * Float.pi / 13
        mesh.grid(5, 12) { u, v in
          let root = 0.60 + 0.16 * sin(a)
          let r = root + v * (0.62 + 0.21 * cos(4 * a))
          let angle = a + 0.39 * (u - 0.5) * (1 - v * 0.95) - 0.78 * v
          return [r * cos(angle), -0.15 - v * v * 0.29 + 0.15 * sin(3.14 * u),
                  r * sin(angle) + 0.53 * v]
        }
        mesh.grid(6, 8) { u, v in
          let s = 0.071 * (1 - v) + 0.009
          let r = 0.63 - 0.37 * v + 0.13 * sin(v * 3.14)
          return [cos(a) * r + cos(u * 6.2832) * s, 0.03 + 0.56 * v,
                  sin(a) * r + sin(u * 6.2832) * s]
        }
      }
    case .ancient:
      // Two superimposed whorls of fluted, split-tip lobes create a corona.
      for i in 0..<22 {
        let axis = Float(i) * Float.pi / 11
        let upper = i.isMultiple(of: 2)
        mesh.grid(5, 11) { u, v in
          let leaf = sin(Float.pi * v)
          let a = axis + (u - 0.5) * (0.19 + 0.24 * leaf) + (upper ? 0.22 : -0.17) * v
          let notch = 0.11 * v * v * sin(u * Float.pi)
          let r = 0.58 + (upper ? 0.78 : 0.62) * v - notch
          let y = (upper ? 0.17 : -0.17) * leaf - 0.11 + 0.075 * cos(6.2832 * u)
          return [r * cos(a), y, r * sin(a)]
        }
      }
    }
    for i in apparatus..<mesh.vertices.count { mesh.vertices[i].uv.x += 2 }

    let valves = mesh.vertices.count
    for i in 0..<3 {
      let q = kind.socket(i)
      mesh.grid(14, 8) { u, v in
        let a = u * Float.pi * 2
        let r = (0.024 + 0.141 * sin(2.94 * v)) * (1 + 0.11 * cos(a * 7))
        let top: Float = kind == .ancient ? 0.34 : 0.64
        return [q.x + r * cos(a), -0.29 + v * (0.29 + top), q.y + r * sin(a)]
      }
    }
    for i in valves..<mesh.vertices.count { mesh.vertices[i].uv.x += 4 }
    return mesh
  }

  /// A vertical nerve rises from the valve to the swimming plane.
  static func nerve() -> Self {
    var mesh = Self()
    for i in 0..<7 {
      let phase = Float(i) * 2 * Float.pi / 7
      mesh.grid(4, 14) { u, v in
        let a = phase + 1.24 * v + (u - 0.5) * (0.45 + 0.49 * sin(3.14 * v))
        let r = 0.043 + 0.082 * sin(v * 3.14) + 0.24 * pow(v, 5)
        return [r * cos(a), v - 1 + 0.025 * sin(u * 3.14), r * sin(a)]
      }
    }
    return mesh
  }

  /// Attachments use local coordinates of the swimmer's skin. The last
  /// longitudinal sample (uv.y = 1) is free to bend with the wake.
  static func graft(_ titan: Titan) -> Self {
    var mesh = Self()
    switch titan {
    case .mother:
      for i in 0..<7 {
        let axis = Float(i) * 2 * Float.pi / 7
        mesh.grid(5, 8) { u, v in
          let a = axis + (u - 0.5) * (0.22 + 0.75 * sin(Float.pi * v)) + 0.53 * v
          let r = 0.07 + 0.31 * v
          return [r * cos(a), 0.21 + v * 0.43 + 0.062 * sin(Float.pi * u),
                  0.33 + r * sin(a) + 0.16 * v]
        }
      }
    case .leviathan:
      for side: Float in [-1, 1] {
        for i in 0..<3 {
          let row = Float(i)
          mesh.grid(5, 9) { u, v in
            let x = 0.29 + v * (0.93 - 0.11 * row)
            let y = 0.14 + 0.29 * sin(2.5 * v) + 0.065 * sin(u * 3.14)
            let z = row * 0.22 - 0.22 + 0.76 * v * v + u * (0.21 - 0.19 * v)
            return [side * x, y, z]
          }
        }
      }
    case .devourer:
      for side: Float in [-1, 1] {
        mesh.grid(9, 15) { u, v in
          let a = Float.pi * 2 * u
          let r = 0.011 + 0.106 * (1 - v)
          let x = 0.30 + 0.34 * sin(v * 3.14) + r * cos(a)
          return [side * x, 0.12 + r * sin(a) + 0.19 * v, -0.51 - 1.12 * v]
        }
      }
    case .ancient:
      for i in -3...3 {
        let angle = 0.43 * Float(i)
        mesh.grid(5, 9) { u, v in
          let a = angle + (u - 0.5) * (0.12 + 0.45 * sin(v * 3.14))
          let r = 0.22 + 0.44 * v
          let y = 0.21 + v * (0.51 + 0.14 * cos(4 * angle)) + 0.04 * sin(3.14 * u)
          return [sin(a) * r, y, -0.03 - 0.62 * r * cos(a)]
        }
      }
    }
    return mesh
  }
}
