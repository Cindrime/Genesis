import Foundation

/// Local collision constraints for the animated tentacles. No state in the
/// simulation is modified. Each skin keeps its own scratch space and inertia.
struct ArmContact {
  private struct Mantle {
    let center, extent: V3
    let cosine, sine: Float

    func alignment(_ v: V3) -> V3 {
      [cosine * v.x - sine * v.z, v.y, sine * v.x + cosine * v.z]
    }

    /// The tangent half-space at the preceding ring's radial projection
    /// keeps the entire new segment outside the expanded ellipsoid.
    func contact(_ base: V3, _ target: V3, _ radius: Float) -> Plane? {
      let d = target - center
      let limit = extent.z + radius
      if abs(d.x) > limit || abs(d.z) > limit || abs(d.y) > extent.y + radius { return nil }
      let axes = extent + V3(repeating: radius)
      let end = alignment(d) / axes
      guard squared(end) < 1 else { return nil }
      let start = alignment(base - center)
      let n = direction(start / (axes * axes), fallback: [0, 1, 0])
      let normal = V3(cosine * n.x + sine * n.z, n.y, -sine * n.x + cosine * n.z)
      return Plane(normal: normal, minimum: sqrt(squared(n * axes)) - (start * n).sum())
    }
  }

  /// A tapered capsule chain for arms resolved earlier in anatomical order.
  private struct Segment {
    let origin, axis: V3
    let inverseSquare, startRadius, deltaRadius: Float
    let lower, upper: V3

    init(_ a: V3, _ b: V3, _ radiusA: Float, _ radiusB: Float) {
      origin = a
      axis = b - a
      inverseSquare = 1 / max(1e-10, squared(b - a))
      startRadius = radiusA
      deltaRadius = radiusB - radiusA
      let width = V3(repeating: max(radiusA, radiusB))
      lower = V3(min(a.x, b.x), min(a.y, b.y), min(a.z, b.z)) - width
      upper = V3(max(a.x, b.x), max(a.y, b.y), max(a.z, b.z)) + width
    }

    func contact(_ base: V3, _ target: V3, _ radius: Float, _ guide: V3) -> Plane? {
      guard target.x >= lower.x - radius, target.x <= upper.x + radius,
        target.y >= lower.y - radius, target.y <= upper.y + radius,
        target.z >= lower.z - radius, target.z <= upper.z + radius
      else { return nil }
      let f = min(1, max(0, ((target - origin) * axis).sum() * inverseSquare))
      let reach = radius + startRadius + f * deltaRadius
      let offset = target - (origin + axis * f)
      guard squared(offset) < reach * reach else { return nil }
      let radial = base - origin
      let lateral = radial - axis * ((radial * axis).sum() * inverseSquare)
      let n = direction(lateral, fallback: guide)
      return Plane(normal: n, minimum: reach - (n * radial).sum())
    }
  }

  private struct Plane {
    let normal: V3
    let minimum: Float

    /// Slide instead of stretching a link or reversing it onto the previous joint.
    func slide(_ displacement: V3, length: Float, guide: V3) -> V3 {
      let into = (normal * displacement).sum()
      guard into < minimum else { return displacement }
      if minimum >= length { return normal * length }
      let parallel = displacement - into * normal
      let bias = guide - (guide * normal).sum() * normal
      let fallback: V3 = abs(normal.y) < 0.9 ? [0, 1, 0] : [1, 0, 0]
      let spare = fallback - (fallback * normal).sum() * normal
      let tangent = direction(parallel, fallback: direction(bias, fallback: direction(spare, fallback: .zero)))
      return minimum * normal + tangent * sqrt(max(0, length * length - minimum * minimum))
    }
  }

  private var neighbors: [Mantle] = []
  private var links: [Segment] = []
  private var active = false
  private(set) var mantleHits = 0
  private(set) var armHits = 0

  /// Mirror the transform and the independent vertical drift in OceanRenderer.
  mutating func prepare(world: World, index: Int, time: Float, isolated: Bool) {
    active = world.animals.indices.contains(index) && world.animals[index].hp > 0
    neighbors.removeAll(keepingCapacity: true)
    guard active, !isolated else { return }
    let source = world.animals[index]
    let c = cos(source.yaw), s = sin(source.yaw)
    let y = sin(2 * time + Float(index))
    for j in world.animals.indices where j != index && world.animals[j].hp > 0 {
      let other = world.animals[j]
      let offset = other.pos - source.pos
      let range = 3.2 * source.size + 0.84 * other.size
      guard (offset * offset).sum() < range * range else { continue }
      let height = 0.09 * (sin(2 * time + Float(j)) - y)
      let center = V3(c * offset.x - s * offset.y, height, s * offset.x + c * offset.y) / source.size
      let yaw = other.yaw - source.yaw
      neighbors.append(Mantle(
        center: center, extent: V3(0.51, 0.39, 0.835) * (other.size / source.size),
        cosine: cos(yaw), sine: sin(yaw)))
    }
  }

  mutating func begin() {
    links.removeAll(keepingCapacity: true)
    mantleHits = 0
    armHits = 0
  }

  /// The root stays on the mantle. Contact bends the existing spring chain,
  /// leaving any exact clasp interpolation to Anatomy after this constraint pass.
  mutating func solve(
    points: inout [V3], velocities: inout [V3], first: Int, rings: Int, tissue: Tissue,
    growth: Float
  ) {
    guard active, rings > 0, growth > 0 else { return }
    let otherLinks = links.count
    let guide = direction(V3(tissue.origin.x, 0.45, 0), fallback: [0, 1, 0])
    let thickness = max(tissue.width, tissue.thickness) * growth
    var previousGoal = points[first]
    var radius: Float = 0
    var bent = false
    for ring in 1...rings {
      let j = first + ring
      let t = Float(ring) / Float(rings)
      // Two tentacles can sprout from the same socket. Blend the constraint
      // in gradually over the first quarter to avoid forcing their roots apart.
      let next = thickness * tissue.profile(t) * min(1, 4 * t)
      let goal = points[j]
      let base = points[j - 1]
      let length = sqrt(squared(goal - previousGoal))
      previousGoal = goal
      var link = goal - base
      if bent { link = direction(link, fallback: guide) * length }
      var touched = false
      for i in 0..<otherLinks {
        if let plane = links[i].contact(base, base + link, next, guide) {
          link = plane.slide(link, length: length, guide: guide)
          touched = true
          armHits += 1
        }
      }
      for shape in neighbors {
        if let plane = shape.contact(base, base + link, next) {
          link = plane.slide(link, length: length, guide: guide)
          touched = true
          mantleHits += 1
        }
      }
      if touched {
        // Damp the impacted spring, keeping unrelated arms' response intact.
        velocities[j] *= 0.32
        bent = true
      }
      if bent { points[j] = base + link }
      links.append(Segment(base, points[j], radius, next))
      radius = next
    }
  }
}

private func squared(_ v: V3) -> Float { (v * v).sum() }

private func direction(_ v: V3, fallback: V3) -> V3 {
  let d = squared(v)
  return d > 1e-10 ? v / sqrt(d) : fallback
}
