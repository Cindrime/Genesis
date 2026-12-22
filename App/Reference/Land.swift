#if GENESIS_REPLAY || (GENESIS_REFERENCE && targetEnvironment(simulator))
import Foundation

#if GENESIS_REPLAY
@testable import GenesisCore
#endif

extension ReferenceFrame {
  /// Horizon and twin moons follow the same directions as Shore.metal.
  func dawn(_ t: Float) {
    let sun = unit([0.16, 0.046, -1])
    let large = unit([-0.46, 0.17, -1])
    let small = unit([-0.25, 0.21, -1])
    let inv = 1 / lens.focal
    func moon(_ d: V3, _ axis: V3, _ radius: Float, _ tint: RGB, _ sky: RGB) -> RGB {
      let q = (d - axis) / radius
      let r2 = (q * q).sum()
      if r2 > 3.2 { return sky }
      if r2 > 1 { return sky + tint * (0.092 * sq(1 - (r2 - 1) * 0.45)) }
      let normal = V3(q.x, q.y, sqrt(1 - r2))
      let brightness = smooth(-0.2, 0.69, (normal * V3(0.82, -0.43, 0.39)).sum())
      let noise = 0.054 * cos(11 * q.x + sin(25 * q.y + q.x)) + 0.031 * sin(47 * q.x + 14 * q.y)
      return tint * (0.19 + 0.93 * brightness + noise) + V3(0.43, 0.53, 0.81) * p4(r2) + sky * 0.17
    }
    for y in 0..<h {
      let axis = lens.dir + lens.down * ((Float(y) + 0.5 - lens.cy) * inv)
      if axis.y < -0.07 { break }
      for x in 0..<w {
        let d = unit(axis + lens.right * ((Float(x) + 0.5 - lens.cx) * inv))
        let dh = d - sun
        let r = sqrt((dh * dh).sum())
        var color = mix([0.72, 0.19, 0.08], [0.12, 0.051, 0.21], smooth(0, 0.21, d.y))
        color = mix(color, [0.009, 0.014, 0.091], smooth(0.09, 0.54, d.y))
        color += V3(1.52, 0.63, 0.21) * (exp(-6.4 * r) + 0.67 * exp(-abs(d.y) * 23))
        color = moon(d, large, 0.077, [0.62, 0.84, 1], color)
        color = moon(d, small, 0.032, [1, 0.76, 0.61], color)
        color += V3(3.2, 2.4, 1.49) * (1 - smooth(0.042, 0.046, r))
        let cloud = sin(57 * d.y + 0.26 * sin(56 * d.x) + 0.71 * cos(9 * d.x + t * 0.07))
        let veil = smooth(0.53, 1, cloud) * (1 - smooth(0.11, 0.39, d.y))
        rgb[y * w + x] = mix(color, [0.94, 0.34, 0.23], veil * 0.19)
      }
    }
  }

  /// Flattened contact shadows are projected onto the local tangent plane.
  func contact(_ p: V, _ radius: Float, _ yaw: Float, _ strength: Float) {
    let level = Shore.ground(at: p)
    let c = cos(yaw)
    let s = sin(yaw)
    let root = v3(p, level)
    let center = lens.screen(root)
    let r = lens.focal * center.z * radius * 2.4
    let l = max(0, Int(center.x - r))
    let right = min(w - 1, Int(center.x + r))
    let top = max(0, Int(center.y - r))
    let bottom = min(h - 1, Int(center.y + r))
    guard center.z > 0, l <= right, top <= bottom else { return }
    let inv = 1 / lens.focal
    for y in top...bottom {
      let axis = lens.dir + lens.down * ((Float(y) + 0.5 - lens.cy) * inv)
      if axis.y >= -0.02 { continue }
      let range = (level - lens.eye.y) / axis.y
      let start = lens.eye + axis * range - root
      let step = lens.right * (inv * range)
      for x in l...right {
        let idx = y * w + x
        if depth[idx] > 1.13 / range { continue }
        let delta = rotate(start + step * (Float(x) + 0.5 - lens.cx), c, -s) / radius
        let q = sq(delta.x * 1.03) + sq(delta.z * 0.65)
        if q < 1.6 { rgb[idx] *= 1 - strength * sq(1 - q * 0.625) }
      }
    }
  }
}

extension ReferenceScene {
  func dry(_ w: World, _ shot: Shot, _ time: Float) {
    guard let land = w.shore else { return }
    let hero = w.player
    image.clear([0.05, 0.13, 0.28], time, land: true)
    image.dawn(time)
    piece(cliffs, .basalt, [1, 1, 1], time, hero: hero.pos)
    piece(ground, .sand, [1, 1, 1], time, hero: hero.pos)
    piece(flowers, .flora, [1, 1, 1], time, hero: hero.pos)
    let nestTint: V3 = land.alphaDefeated ? [0.11, 1.32, 0.44] : [1.47, 0.61, 0.12]
    piece(nest, .nest, nestTint, time, hero: hero.pos)
    if land.windup > 0 {
      image.halo(Shore.nest, Shore.shockRadius, [1, 0.073, 0.043], 0.057, haze: 0.039, level: 0.37)
      image.halo(
        Shore.nest, Shore.shockRadius * (1 - land.windup / Shore.chargeTime), [1, 0.42, 0.16],
        0.081, level: 0.39)
    } else {
      image.halo(Shore.nest, Shore.rootRadius, nestTint * 0.67, 0.041, haze: 0.019, level: 0.35)
    }
    for p in w.food {
      let q = v3(p, Shore.ground(at: p) + 0.018)
      piece(fruit, .pod, [1, 0.32, 0.018], time, pos: q)
      image.beam(q + [0, 0.24, 0], 0.37, [0.81, 0.29, 0.032])
    }
    for a in w.animals where a.hp > 0 && (a.pos - hero.pos).length < 14 {
      image.contact(a.pos, a.size, a.yaw, 0.81)
    }
    for i in w.animals.indices.dropFirst().reversed() {
      let a = w.animals[i]
      if a.hp <= 0 && a.remaining <= 0 { continue }
      if (a.pos - hero.pos).length > 14 { continue }
      let p = image.lens.screen(v3(a.pos, w.bodyY(i, at: time)))
      let d = 1.94 * image.lens.focal * p.z * a.size
      if p.z <= 0 || p.x < -d || p.y < -d || p.x > Float(image.w) + d || p.y > Float(image.h) + d {
        continue
      }
      if (a.pos - hero.pos).length > 4.5 && p.z > 1 / shot.distance { continue }
      animal(w, i, time, isolated: false)
    }
    animal(w, 0, time, isolated: false)
    if hero.action == .bite && !hero.transforming {
      image.halo(
        hero.pos, (hero.dna.reach + hero.voltage * 0.81) * hero.progress, [0.12, 0.73, 1], 0.062,
        level: 0.48)
    }
    if hero.transforming || land.roots > 0 {
      let center = v3(hero.pos, w.bodyY(0, at: time))
      let u = hero.transforming ? hero.progress : land.roots / Shore.rootTime
      let size = hero.size * (0.86 + 0.14 * sin(Float.pi * u))
      for i in 0..<102 {
        let f = Float(i)
        let a = f * 2.39996 + u * 2
        let r = (1.34 + 0.41 * sin(f) + max(0, (u - 0.51) / 0.49) * 2.1) * size
        let p = center + [r * cos(a), 0.68 * sin(3 * a) + u, r * sin(a)]
        image.beam(p, 0.124 * sin(Float.pi * u), [0.92, 0.68, 0.18])
      }
    }
    for i in 0..<390 {
      let f = Float(i)
      let a = f * 2.399963
      let r = 22 * sqrt((f * 0.75487).truncatingRemainder(dividingBy: 1))
      let x = r * cos(a)
      let z = r * sin(a)
      let y: Float = 0.6 + 2.4 * (f * 0.57721).truncatingRemainder(dividingBy: 1)
      let phase = x * 0.56 + z * 0.47
      let sway = sin(time * 0.61 + phase)
      let p = V3(x + 0.84 * sway, y + 0.28 * sin(time * 1.24 + z * 0.9 + phase), z + 0.33 * sway)
      image.beam(p, 0.016 + 0.024 * (1 + sin(f)), [0.75, 0.31, 0.086])
    }
    image.finish(time: time, fade: shot.fade, shafts: [0.18, 0.076, 0.046], land: true)
  }
}
#endif
