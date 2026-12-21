import Foundation

/// Shared with the generated anatomy. Sample a curved spine with two
/// segments in the defender's horizontal frame, before the idle body wave.
struct Spine {
  let origin: V3
  let extent: V3
  static let sweep: Float = 0.13
  static let width: Float = 0.095

  init(side: Float, row: Int, grade: Int) {
    origin = [side * 0.27, 0, Float(row) * 0.27 - 0.31]
    let level = Float(grade - 1)
    extent = [side * (0.48 + level * 0.21), 0.18 * level, 0.22]
  }

  func point(_ t: Float) -> V {
    V(origin.x + extent.x * t, origin.z + extent.z * t + Self.sweep * t * t)
  }

  static func gapSquared(_ point: V, _ a: V, _ b: V) -> Float {
    let edge = b - a
    let t = min(1, max(0, ((point - a) * edge).sum() / max(0.000001, (edge * edge).sum())))
    let offset = point - (a + edge * t)
    return (offset * offset).sum()
  }

  private static func cross(_ a: V, _ b: V) -> Float { a.x * b.y - a.y * b.x }

  static func touches(_ a: V, _ b: V, _ c: V, _ d: V, clearance: Float) -> Bool {
    let u = b - a
    let v = d - c
    let denom = cross(u, v)
    if abs(denom) > 0.000001 {
      let s = cross(c - a, v) / denom
      let t = cross(c - a, u) / denom
      if s >= 0 && s <= 1 && t >= 0 && t <= 1 { return true }
    }
    let limit = clearance * clearance
    return gapSquared(a, c, d) <= limit || gapSquared(b, c, d) <= limit
      || gapSquared(c, a, b) <= limit || gapSquared(d, a, b) <= limit
  }

  func clips(_ start: V, _ end: V, radius: Float) -> Bool {
    let middle = point(0.5)
    return Self.touches(start, end, point(0), middle, clearance: Self.width + radius)
      || Self.touches(start, end, middle, point(1), clearance: Self.width * 0.55 + radius)
  }
}

extension Animal {
  /// Only a physical strike can provoke a counter. The longer electric reach is safe.
  func counters(_ attacker: Animal, charge: Float) -> Bool {
    let grade = dna.ranks[Gene.thorn.rawValue]
    guard grade > 0 else { return false }
    let d = attacker.pos - pos
    let distance = d.length
    guard distance < attacker.physicalRange(charge) + size * 0.65 else { return false }
    let start = V(cos(yaw) * d.x - sin(yaw) * d.y, sin(yaw) * d.x + cos(yaw) * d.y) / size
    let axis = start.unit
    let radius = 0.09 * attacker.size / size
    let tip = axis * min(start.length, 0.43 / max(0.001, V(axis.x, axis.y * (0.43 / 0.69)).length))
    let side: Float = start.x >= 0 ? 1 : -1
    for level in 1...grade {
      for row in 0..<3 {
        let spine = Spine(side: side, row: row, grade: level)
        if spine.clips(start, tip, radius: radius) { return true }
      }
    }
    return false
  }
}
