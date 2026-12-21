import Foundation

private func cross(_ p: V3, _ q: V3) -> V3 {
  V3(p.y * q.z - p.z * q.y, p.z * q.x - p.x * q.z, p.x * q.y - p.y * q.x)
}
private func norm(_ a: V3) -> V3 { a / sqrt((a * a).sum()) }

/// Estimate for OceanRenderer.draw in swim mode. One frame per 60 Hz simulation tick.
/// World.clock is a proxy for the render clock, which can run during menus and molts.
private struct Lens {
  var focus = V3.zero
  var zoom: Float = 4
  var eye = V3.zero, axis = V3.zero, right = V3.zero, up = V3.zero
  var first = true

  mutating func follow(_ w: World) {
    let a = w.player
    let look = V3(a.pos.x, 0, a.pos.y) + V3(a.vel.x, 0, a.vel.y) * 0.18
    let pull = min(1.05, a.vel.length * 0.09)
    let titan: Float = w.ocean.giant.map { 1.1 + 0.38 * $0.radius } ?? 0
    let desired = 7.7 + a.dna[.antenna] * 1.3 + a.size + pull + titan
    let dt: Float = 1 / 60
    zoom += (desired - zoom) * (1 - exp(-dt * 5.7))
    let jump = focus - look
    if first || (jump * jump).sum() > 36 { focus = look }
    first = false
    focus += (look - focus) * (1 - exp(-dt * 8))
    let shake = a.action == .hit ? sin(w.clock * 85) * 0.084 * (1 - a.progress) : 0
    eye = focus + V3(shake, zoom, zoom * 0.6)
    axis = norm(focus - eye)
    right = norm(cross(axis, [0, 1, 0]))
    up = cross(right, axis)
  }

  /// Frame coordinates in points and reciprocal camera distance for depth interpolation.
  func project(_ pos: V3) -> V3 {
    let q = pos - eye
    let inverse: Float = 1 / (q * axis).sum()
    let scale = 215 / tan(Float.pi * 49 / 360) * inverse
    return V3(466 + scale * (q * right).sum(), 215 - scale * (q * up).sum(), inverse)
  }
}

/// Estimated controls fitted to DiveHUD.swift. Assume 59 pt lateral safe
/// areas, 21 pt bottom, regular text. Use conservative rectangular bounds
/// for labels and circles for the controls. Sonar dots aren't direct sight.
private func underHUD(_ p: V3, _ w: World) -> Bool {
  func disc(_ x: Float, _ y: Float, _ r: Float) -> Bool {
    let dx = p.x - x
    let dy = p.y - y
    return dx * dx + dy * dy <= r * r
  }
  if (10...58).contains(p.y) {
    if (67...202).contains(p.x) || (648...865).contains(p.x) || (336...536).contains(p.x) {
      return true
    }
  }
  // With energy below 15, one message is always present, and sometimes a titan label too.
  if abs(p.x - 466) <= 134 && p.y >= 60 && p.y <= (w.ocean.giant == nil ? 90 : 123) { return true }
  if w.player.dna[.antenna] > 0 && disc(823, 103, 42) { return true }
  return disc(129, 337, 62) || disc(226, 376, 23) || disc(226, 322, 23)
    || disc(739, 371, 28) || disc(739, 306, 28) || disc(822, 356, 43)
}

private struct Body {
  var mesh: Anatomy
  var projected = [V3]()
  var lo = V3.zero, hi = V3.zero
  init(_ w: World) {
    mesh = Anatomy(parts: w.player.dna.anatomy() + (w.imprint?.crown ?? []), detailed: true)
    projected = Array(repeating: .zero, count: mesh.vertices.count)
  }

  mutating func pose(_ w: World, _ lens: Lens, project: Bool) {
    let a = w.player
    mesh.grasp = w.grasp(at: w.clock)
    mesh.injury = a.injury
    mesh.pose(w.clock, a.action, a.progress, a.bend)
    guard project else { return }
    let c = cos(a.yaw)
    let s = sin(a.yaw)
    let center = V3(a.pos.x, 0.09 * sin(w.clock * 2), a.pos.y)
    lo = V3(repeating: Float.infinity)
    hi = -lo
    for i in mesh.vertices.indices {
      let v = mesh.vertices[i].p * a.moltSize
      let p = lens.project(center + V3(v.x * c + v.z * s, v.y, v.z * c - v.x * s))
      projected[i] = p
      lo = pointwiseMin(lo, p)
      hi = pointwiseMax(hi, p)
    }
  }

  /// Treat every projected tissue as opaque, even a translucent fin. Test
  /// the seed's centre, not the entire halo. Ignore all other creatures.
  func covers(_ p: V3) -> Bool {
    if p.x < lo.x || p.x > hi.x || p.y < lo.y || p.y > hi.y || p.z > hi.z { return false }
    let ids = mesh.indices
    for k in stride(from: 0, to: ids.count, by: 3) {
      let a = projected[Int(ids[k])]
      let b = projected[Int(ids[k + 1])]
      let c = projected[Int(ids[k + 2])]
      if p.x < min(a.x, b.x, c.x) || p.x > max(a.x, b.x, c.x)
        || p.y < min(a.y, b.y, c.y) || p.y > max(a.y, b.y, c.y)
      {
        continue
      }
      let u = b - a
      let v = c - a
      let q = p - a
      let det = u.x * v.y - u.y * v.x
      if abs(det) < 1e-8 { continue }
      let i = (q.x * v.y - q.y * v.x) / det
      let j = (u.x * q.y - u.y * q.x) / det
      if i >= 0 && j >= 0 && i + j <= 1 && a.z + i * u.z + j * v.z > p.z { return true }
    }
    return false
  }
}

struct Visibility {
  private var lens = Lens()
  private var body: Body
  private var steps = 0, low = 0, anyInFrame = 0, anyUnmasked = 0
  private var eligible = 0, eligibleInFrame = 0, eligibleUnmasked = 0
  private var offScreen = 0, hud = 0, hero = 0, unobstructed = 0
  private var run = 0, longest = 0, alert = 0, lead = 0, empty = false
  private var sumDistance: Float = 0
  private var start = -1
  init(_ w: World) { body = Body(w) }

  mutating func sample(_ w: World, target: Float) {
    lens.follow(w)
    let a = w.player
    let lowNow = a.energy < 15
    if target == 164 || target == 0 { body.pose(w, lens, project: target == 0 && lowNow) }
    guard target == 0 else { return }
    if start < 0 { start = w.tick }
    steps += 1
    guard lowNow else {
      run = 0
      return
    }
    low += 1
    if a.energy == 0 { empty = true }
    if w.ventAlert == nil && w.incoming == nil && w.ocean.depth <= w.safeDepth
      && w.ocean.temperature <= 39
    {
      alert += 1
      if !empty { lead += 1 }
    }
    let sight = w.ocean.sight(for: a.dna)
    let margin = World.ventRadius + 0.25
    var best = Float.infinity
    enum Mask { case outside, ui, swimmer, none }
    var nearest = Mask.outside
    var frame = false
    var open = false
    var safeFrame = false
    var safeOpen = false
    for seed in w.food {
      let dist = (seed - a.pos).length
      guard dist < sight else { continue }
      let safe = !World.vents.contains { Spine.gapSquared($0, a.pos, seed) < margin * margin }
      if open && safeOpen && (!safe || dist >= best) { continue }
      let p = lens.project(V3(seed.x, 0.125 * sin(w.clock + seed.x), seed.y))
      var mask = Mask.outside
      if p.z > 0 && p.x >= 0 && p.x < 932 && p.y >= 0 && p.y < 430 {
        frame = true
        if safe { safeFrame = true }
        if underHUD(p, w) {
          mask = .ui
        } else if body.covers(p) {
          mask = .swimmer
        } else {
          mask = .none
          open = true
          if safe { safeOpen = true }
        }
      }
      if safe && dist < best {
        best = dist
        nearest = mask
      }
    }
    if frame { anyInFrame += 1 }
    if open { anyUnmasked += 1 }
    if safeFrame { eligibleInFrame += 1 }
    if safeOpen { eligibleUnmasked += 1 }
    if best.isFinite {
      eligible += 1
      sumDistance += best
      switch nearest {
      case .outside: offScreen += 1
      case .ui: hud += 1
      case .swimmer: hero += 1
      case .none: unobstructed += 1
      }
    }
    run = nearest == .none ? 0 : run + 1
    longest = max(longest, run)
  }

  func report() {
    guard steps > 0 else { return }
    let mean = eligible > 0 ? String(format: "%.4f", sumDistance / Float(eligible)) : ""
    let values = [
      start, steps, low, anyInFrame, anyUnmasked, eligible, eligibleInFrame, eligibleUnmasked,
      offScreen, hud, hero, unobstructed, longest, alert, empty ? lead : -1,
    ]
    print("view," + values.map(String.init).joined(separator: ",") + "," + mean)
  }
}
