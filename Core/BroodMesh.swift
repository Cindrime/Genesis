import Foundation

/// XZ coordinates align the three beacons with their siblings in the live habitat.
enum BroodMesh {
  /// A 49° vertical camera leaves the panel on the right and a clear strip
  /// for the sensor housing on the left. Fit the full orbit of all three eggs.
  static let focalRatio: Float = 0.5 / tan(49 * Float.pi / 360)
  static func gallery(aspect: Float, orbit: Float) -> (distance: Float, target: V3) {
    let ratio = min(2.4, max(1.33, aspect))
    let distance = max(8.45, 16.6 / ratio)
    let shift = distance * 0.205 * ratio / focalRatio
    return (distance, V3(cos(orbit), 0, -sin(orbit)) * shift)
  }

  static let parent: V3 = [0, 0.06, -0.98]
  static func egg(_ index: Int) -> V3 {
    let side = Float(index - 1)
    return [side * 1.65, 0, 1.24 - abs(side) * 0.42]
  }

  /// Fluted chorion. The seam closes with a whole number of lobes.
  static func chorion() -> Seascape {
    var mesh = Seascape()
    mesh.grid(32, 18) { u, v in
      let a = 2 * Float.pi * u
      let t = Float.pi * v
      let bud = max(0, sin(t))
      let rib = cos(8 * a + 1.5 * cos(t)) * 0.043 * bud
      let r = 0.006 + bud * (0.96 - 0.13 * cos(t) + rib)
      return [cos(a) * r, cos(t) * 0.92, sin(a) * r * 1.13 + 0.09 * cos(t)]
    }
    return mesh
  }

  /// Two helices of folded sepals interlock around each egg.
  static func rosette() -> Seascape {
    var mesh = Seascape()
    for i in 0..<13 {
      let phase = Float(i) * 2.399963
      let outer = i % 2 == 0
      mesh.grid(6, 12) { u, t in
        let rib = sin(.pi * u)
        let arc = sin(.pi * t)
        let a = phase + 0.59 * t + (u - 0.5) * (0.025 + 0.83 * arc)
        let r = 0.035 + t * (outer ? 1.36 : 0.92) + 0.28 * arc
        let h: Float = -0.84 + t * (outer ? 0.58 : 0.87) + 0.18 * arc * (rib - 0.5)
        return [r * cos(a), h, r * sin(a)]
      }
    }
    return mesh
  }

  /// A vascular pair follows a curved path from the adult to a single child.
  static func filament(to index: Int) -> Seascape {
    var mesh = Seascape()
    let tip = egg(index)
    let side = Float(index - 1)
    for sign: Float in [-1, 1] {
      mesh.grid(6, 18) { u, t in
        let a = u * 2 * .pi
        let bend = sin(t * .pi)
        let twist = t * 9 + side
        let r = 0.018 + 0.013 * bend + 0.009 * cos(4 * twist)
        let x = tip.x * (t * t * (3 - 2 * t)) + side * bend * 0.25
        let z = parent.z + t * (tip.z - parent.z)
        let y = -0.22 - 0.32 * t - 0.15 * bend
        let drift = (0.05 + 0.033 * bend) * sign
        return [x + r * cos(a) + drift * sin(twist), y + r * sin(a) + drift * cos(twist), z]
      }
    }
    return mesh
  }
}
