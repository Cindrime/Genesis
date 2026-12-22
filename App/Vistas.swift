import Foundation
import RealityKit

extension OceanRenderer {
  func scenery(_ sea: Abyss, high: Bool) throws {
    let zone = sea.biome
    // The lab and opening screen use only the tinted plane. Avoid the 62
    // colony instances and any titan geometry until the first dive.
    if habitat.isEnabled, zone != activeZone {
      if let old = activeZone { gardens[old]?.isEnabled = false }
      if gardens[zone] == nil {
        let garden = Entity()
        let reef = try sculpture(
          Seascape.colony(zone), "siphons", "currentSway", SIMD4(waters[zone.rawValue], 0))
        for i in 0..<62 {
          let node = reef.clone(recursive: false)
          let a = Float(i) * 2.39996
          let r = sqrt(Float(i) + 0.4) * 3
          node.position = Trench.root([r * cos(a), r * sin(a)])
          node.orientation = simd_quatf(angle: a, axis: [0, 1, 0])
          node.scale = V3(repeating: 0.87 + 0.15 * cos(3 * a))
          garden.addChild(node)
        }
        gardens[zone] = garden
        habitat.addChild(garden)
      }
      gardens[zone]?.isEnabled = true
      activeZone = zone
      lastDepth = -10
    }
    if abs(lastDepth - sea.depth) >= 0.45 || (sea.depth == 0 && lastDepth != 0) {
      tint(oceanFloor, SIMD4(sea.hue, sea.depth / Abyss.maximumDepth))
      lastDepth = sea.depth
    }
    guard habitat.isEnabled else { return }
    if let garden = gardens[zone] {
      for (i, node) in garden.children.enumerated() {
        let near = simd_distance(focus, node.position) < zoom * 1.52 + 7
        let visible = near && (high || i % 2 == 0)
        if node.isEnabled != visible { node.isEnabled = visible }
      }
    }
    if let old = displayedTitan, old != sea.giant?.kind {
      titans[old]?.isEnabled = false
      threat.isEnabled = false
      displayedTitan = nil
    }
    guard let g = sea.giant else { return }
    let palette: [V3] = [[1, 0.36, 0.11], [0.52, 0.38, 1], [0.21, 0.48, 1], [0.97, 0.68, 0.20]]
    let preparation = g.warningProgress
    let radiance = preparation ?? g.pulse
    let polarity: Float = preparation == nil ? 1 : -1
    let ink = SIMD4(palette[g.kind.rawValue], polarity * (Float(g.kind.rawValue * 2) + radiance))
    if titans[g.kind] == nil {
      let titan = try sculpture(Seascape.monument(g.kind), "titanSkin", "titanMotion", ink)
      titans[g.kind] = titan
      habitat.addChild(titan)
    }
    guard let titan = titans[g.kind] else { return }
    displayedTitan = g.kind
    titan.isEnabled = true
    // Keep the crest below the swimmer. Foreshortening varies with camera tilt.
    let height = min(1, min(g.progress, 1 - g.progress) * 11)
    titan.position = [g.pos.x, -3.6 + height * 1.95, g.pos.y]
    titan.orientation = simd_quatf(angle: g.yaw, axis: [0, 1, 0])
    titan.scale = [g.radius, g.radius * 0.36, g.radius]
    var glow = ink
    if g.released {
      let u = g.retreat
      let scattering = 1 - u * u
      titan.position.y -= 2.7 * u
      titan.scale *= 1 - u * 0.26
      let gold = palette[g.kind.rawValue] + g.kind.emission * (0.75 * sin(Float.pi * u))
      glow = SIMD4(gold * scattering, Float(g.kind.rawValue * 2) + scattering)
    } else if g.rite.response != nil {
      let surge = sin(g.rite.progress * Float.pi)
      glow.x += 0.33 * surge
      glow.z += 0.18 * surge
    }
    tint(titan, glow)
    threat.isEnabled = !g.released
    tint(threat, g.fieldColor)
    threat.position = [g.pos.x, 0, g.pos.y]
    threat.scale = V3(repeating: g.fieldRadius)
  }

  func particles(_ world: World, batch: PoseBatch, dt: Float, mode: Screen, high: Bool, center: V3) {
    let hero = world.player
    let flow = world.current(hero.pos)
    let phase = hero.progress
    let sea = world.ocean
    for i in 0..<(high ? 132 : 42) {
      let f = Float(i) + 0.7
      let x = sin(53 * f) * 11.3
      let z = cos(19 * f) * 6.7
      let offset = flow * sin(time * 0.46 + f)
      let y = sin(f + time * 0.21) * 1.6
      let p = focus + V3(x + offset.x, y, z + offset.y)
      plankton?.add(p, 0.041 + 0.025 * sin(2 * time + f))
    }
    plankton?.submit(batch)
    if mode == .molt {
      wake.reset()
      let burst = max(0, (phase - 0.51) / 0.49)
      for i in 0..<(high ? 146 : 66) {
        let f = Float(i)
        let a = f * 2.39996 + phase * 2
        let r = (1.34 + 0.63 * sin(f) + burst * 2.6) * hero.size
        let pos = V3(cos(a) * r, sin(3 * a) * 0.68, sin(a) * r)
        surf?.add(center + pos, 0.098 * sin(phase * Float.pi))
      }
    } else if mode == .swim || mode == .photo {
      if mode == .swim { wake.advance(hero.pos, dt: dt) }
      let speed = min(1, hero.vel.length / 4.5)
      for (i, p) in wake.path.enumerated() {
        let fade = 1 - Float(i) / Float(Wake.count)
        let shift = 0.11 * sin(Float(i) * 0.68 + time * 5)
        surf?.add([p.x + shift, -0.19, p.y], speed * fade * 0.27)
      }
      if let g = sea.giant, g.released { offering(g, to: hero.pos, high: high) }
      if let g = sea.giant, g.kind == .mother && !g.released {
        for i in 0..<27 {
          let k = Float(i) * 2.39
          let r = (0.6 + 0.41 * cos(k + time)) * g.radius
          surf?.add(
            [g.pos.x + r * cos(k), -0.95 + 0.23 * sin(k + time), g.pos.y + r * sin(k)], 0.12)
        }
      }
      if let g = sea.giant, g.trailDuration > 0.1 {
        let points = high ? 36 : 20
        let span = g.trailDuration
        for i in 1...points {
          let u = (Float(i - 1) + (time * 4).truncatingRemainder(dividingBy: 1)) / Float(points)
          let q = g.forecast(span * u)
          surf?.add([q.x, 0.04, q.y], 0.12 + 0.09 * (1 - u))
        }
      }
      if world.chargeLevel > 0 {
        for i in 0..<22 {
          let a = 2 * Float.pi * Float(i) / 22 + time * 3
          let r = hero.size * (1.72 - world.chargeLevel * 0.73)
          surf?.add(center + V3(r * cos(a), 0, r * sin(a)), 0.12)
        }
      }
      // A chain of luminous droplets follows each actual target during capture.
      for target in world.animals.dropFirst() where (target.wounds?.tether ?? 0) > 0 {
        let d = target.pos - hero.pos
        if d.length > hero.dna.reach + 2.7 { continue }
        for j in 0..<18 {
          let u = Float(j) / 18
          let p = hero.pos + d * u
          surf?.add([p.x, 0.13 * sin(10 * u + time * 7), p.y], 0.12)
        }
      }
      if hero.action == .hit || hero.action == .bite || hero.action == .feed {
        for i in 0..<23 {
          let a = Float(i) * 2.4
          let t = hero.action == .feed ? 1 - phase : phase
          let r = hero.size * (0.57 + 1.23 * t) * (1 + 0.25 * sin(3 * a))
          surf?.add(center + V3(r * cos(a), 0.14, r * sin(a)), 0.129 * (1 - phase))
        }
      }
    } else {
      wake.reset()
    }
    surf?.submit(batch)
  }
}
