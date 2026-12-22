import Foundation

/// Shape and landmarks of the folded shelf. Positions are in local swimming
/// coordinates. Nothing here consumes a draw from the gameplay random stream.
enum Trench {
  static func axis(_ z: Float) -> Float {
    1.65 * sin(0.23 * z) + 0.62 * cos(0.43 * z + 0.7)
  }

  /// The asymmetric lobes of the shelf leave a continuous deep channel.
  static func width(_ z: Float, side: Float) -> Float {
    let edge = sin(0.49 * z + side * 0.76)
    let cut = cos(1.47 * z - side) + 0.42 * cos(3.28 * z + side * 2)
    return 5.36 + 0.64 * edge + 0.29 * cut
  }

  static func offset(_ p: V) -> Float {
    let x = p.x - axis(p.y)
    return abs(x) - width(p.y, side: x < 0 ? -1 : 1)
  }

  static func height(_ p: V) -> Float {
    height(p, offset(p))
  }

  fileprivate static func height(_ p: V, _ d: Float) -> Float {
    // Uneven terracing on a continuous slope. The last shelf lies below the
    // trajectory of the boss and the camera's focus at every depth.
    let f = min(1, max(0, (d + 1.65) / 3.25))
    let shoulder = f * f * (3 - 2 * f)
    let band = shoulder - 0.029 * sin(shoulder * 10 * Float.pi)
    let x = p.x, z = p.y
    let ripple = 0.28 * sin(1.12 * x - 0.45 * z) + 0.17 * cos(1.75 * z + x)
    let crest = 0.32 * exp(-2.2 * (d - 1.7) * (d - 1.7))
    return -12.15 + band * (8.04 + ripple + crest)
  }

  /// Retreat from slopes where the colony's attachment could hang above a
  /// low-detail triangle. The same change of station applies at either LOD.
  static func root(_ point: V) -> V3 {
    var p = point
    let d = offset(point)
    if d > -2.35 && d < 2.45 {
      let side: Float = point.x < axis(point.y) ? -1 : 1
      p.x += side * (d < -1 ? -2.35 - d : 2.45 - d)
    }
    return [p.x, height(p) - 0.37, p.y]
  }

  /// One deep double-ribbed cave and two shallower natural bridges.
  static let gates: [V] = [Float(-11.6), 4.8, 15.9].map { V(axis($0), $0) }

  struct Passage {
    var position: V3
    var yaw: Float
  }

  /// Great kite with a 10.8-unit train. Direction is the tangent of the
  /// channel, not the direction of the player. Wrapping happens off stage.
  static func ray(at time: Float) -> Passage {
    let t = (time + 54).truncatingRemainder(dividingBy: 96)
    let z = 48 - t
    let x = axis(z) + 0.36 * sin(t * 0.68)
    let gradient = (axis(z + 0.1) - axis(z - 0.1)) * 5 - 0.2448 * cos(t * 0.68)
    return Passage(position: [x, -7.24 + 0.28 * sin(t * 1.02), z], yaw: atan(gradient))
  }

  /// Project the camera-to-hero ray onto each vertex's horizontal plane.
  /// The shader opens a soft portal around that point, even when orbiting.
  static func portal(hero: V, camera: V3) -> SIMD4<Float> {
    let slope = (V(camera.x, camera.z) - hero) / max(0.01, camera.y)
    return [hero.x, hero.y, slope.x, slope.y]
  }
}

extension Seascape {
  /// One mesh for both shores. Half of the transverse samples are spent on
  /// the steepest 3.25 units. The centre remains open to the distant floor.
  static func shelves(detailed: Bool) -> Self {
    var mesh = Self()
    let distances: [Float] = detailed
      ? [-1.65,-1.34,-1.09,-0.97,-0.81,-0.65,-0.49,-0.35,-0.18,0,0.18,0.33,
         0.49,0.64,0.79,0.94,1.10,1.32,1.6,1.91,2.4,3.2,4.2,5.3,6.6,8,9.5,
         11,12.5,14,16,19,23,30,44]
      : [-1.65,-1.08,-0.76,-0.54,-0.23,0.05,0.36,0.62,0.88,1.23,1.6,2.3,
         3.5,5,7,9,11,14,17,23,31,44]
    let last = distances.count - 1
    for side: Float in [-1, 1] {
      mesh.grid(last, detailed ? 154 : 92) { u, v in
        let z = (side < 0 ? v - 0.5 : 0.5 - v) * 84
        let slot = Float(last) * u
        let i = min(last - 1, Int(slot))
        let d = distances[i] + (distances[i + 1] - distances[i]) * (slot - Float(i))
        let x = Trench.axis(z) + side * (Trench.width(z, side: side) + d)
        return [x, Trench.height([x, z], d), z]
      }
    }
    // Distant abyss behind the channel, drawn in the same mesh as the lips.
    // The overlap below the first contour prevents rays of clear colour.
    mesh.grid(1, 1) { u, v in [120 * u - 60, -12.06, 60 - 120 * v] }
    return mesh
  }

  /// A narrow bioluminescent shelf traces the playable radius. Its contour
  /// lies just below the swimming plane, separate from the remote seabed.
  static func littoral() -> Self {
    var mesh = Self()
    mesh.grid(156, 1) { u, v in
      let a = 2 * Float.pi * u
      let r = 21.67 + 0.66 * v
      return [cos(a) * r, -0.49, sin(a) * r]
    }
    return mesh
  }

  /// Fluted nacre grows in mantles that share footings in the channel wall.
  /// Keep wide, elevated doorways at y=0 for the largest swimming anatomy.
  static func vaults(detailed: Bool) -> Self {
    var mesh = Self()
    for (index, gate) in Trench.gates.enumerated() {
      let cave = index == 0
      let length: Float = cave ? 2.45 : 0.76
      let ridges: [Float] = cave ? [0, -1, 1] : [0]
      for rib in ridges {
        mesh.grid(detailed ? 14 : 9, detailed ? 48 : 30) { u, v in
          let angle = (v - 0.5) * Float.pi
          let x = sin(angle)
          let y = cos(angle)
          let radial = 2 * Float.pi * u
          let shoulder = x * x
          let fold = 1 + 0.095 * cos(radial * 5 + angle * 4) + 0.08 * sin(24 * angle)
          let height: Float = cave ? 2.84 : 2.52
          let thickness: Float = rib == 0 ? 0.44 + 0.71 * shoulder : 0.29 + 0.14 * shoulder
          let radius = thickness * fold * cos(radial)
          let opening = 7.3 + 0.42 * sin(2 * angle + gate.y)
          let drift = 0.37 * sin(3 * angle) + 0.11 * cos(5 * angle)
          let longitudinal = rib * length + (rib == 0 ? length : 0.25) * sin(radial)
          return [
            gate.x + (opening + radius) * x,
            -5.3 + (height + 5.3 + radius) * y,
            gate.y + drift + longitudinal * (1 + 0.2 * shoulder),
          ]
        }
      }
      // Pendulous, tapered glass fringes concentrated on the outer haunches.
      for side: Float in [-1, 1] {
        let count = detailed ? 8 : 4
        for i in 0..<count {
          let v = Float(i) / Float(count)
          let angle = side * (0.53 + 0.68 * v)
          let x = sin(angle), y = cos(angle)
          let opening = 7.3 + 0.42 * sin(2 * angle + gate.y)
          let drift = 0.37 * sin(3 * angle) + 0.11 * cos(5 * angle)
          let base = V3(gate.x + opening * x, -5.3 + (cave ? 8.14 : 7.82) * y,
                        gate.y + drift + (cave ? length : 0.28))
          mesh.grid(5, 6) { u, t in
            let a = u * 2 * Float.pi
            let r = 0.014 + 0.26 * (1 - t) * (1 - t)
            let drop = 0.95 + 0.38 * cos(Float(i) * 3.79)
            return base + V3(r * cos(a) + side * 0.19 * t * t, -drop * t,
                             r * sin(a) + 0.3 * t)
          }
        }
      }
    }
    return mesh
  }

  /// Pelagic grazer. A soft keel carries a pair of fluted wings, four folded
  /// feeding lobes, and a forked tactile train. Its silhouette reads from above.
  static func pilgrim(detailed: Bool) -> Self {
    var mesh = Self()
    mesh.grid(detailed ? 20 : 12, detailed ? 32 : 20) { u, t in
      let a = 2 * Float.pi * u
      let core = max(0, sin(t * Float.pi))
      let flare = 0.035 + pow(core, 0.58) * (1.97 - 1.74 * t)
      let groove = 1 + 0.075 * cos(7 * a + t * 7)
      return [cos(a) * flare, 0.56 * sin(a) * flare * groove, 7.1 * t - 3.48]
    }
    for side: Float in [-1, 1] {
      mesh.grid(detailed ? 18 : 10, detailed ? 20 : 12) { u, t in
        let scallop = 0.106 * sin(9 * Float.pi * u) * t
        let spread = 0.48 + 3.68 * t - 0.48 * u * t
        let wing = 0.22 * sin(3.14 * u) + 0.17 * sin(13 * t + u) * t
        let chord = (1 - 0.91 * t) * (4.39 * u - 2.21)
        return [side * spread, wing * (1 - 0.35 * t), chord + 1.46 * t * t + scallop]
      }
      for k in 0..<2 {
        let distance = 0.45 + Float(k) * 0.36
        mesh.grid(8, 10) { u, t in
          let a = 2 * Float.pi * u
          let radius = 0.115 + 0.19 * sin(2.48 * t)
          let x = distance + 0.29 * sin(3.9 * t) + radius * cos(a)
          return [side * x, 0.28 * t + 0.67 * radius * sin(a), -1.99 - 1.97 * t]
        }
      }
      mesh.grid(6, detailed ? 24 : 14) { u, t in
        let a = 2 * Float.pi * u
        let radius = 0.019 + 0.17 * (1 - t)
        let x = 0.12 + radius * cos(a) + 0.8 * t * t
        return [x * side, radius * sin(a) + 0.26 * t, 2.27 + t * 4.55]
      }
    }
    return mesh
  }
}
