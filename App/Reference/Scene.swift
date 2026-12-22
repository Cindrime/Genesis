#if GENESIS_REPLAY || (GENESIS_REFERENCE && targetEnvironment(simulator))
import Foundation

#if GENESIS_REPLAY
@testable import GenesisCore
#endif

enum SetPiece {
  case shelf, garden, gate, pilgrim, titan, offering, cyst, nerve, sand, flora, basalt, pod, nest
}

struct Shot {
  var distance: Float
  var pitch: Float
  var orbit: Float
  var shift: V = [0, -0.01]
  var focus: V3?
  var isolate = false
  var fade: Float = 1
  init(_ zoom: Float, _ elevation: Float, _ angle: Float) {
    distance = zoom
    pitch = elevation
    orbit = angle
  }
}

final class ReferenceScene {
  var waterEggs = 0
  var huntMarks = [HuntSignal]()
  var aurora = false
  let image: ReferenceFrame
  let ground = Seascape.shorePlateau(high: true)
  let cliffs = Seascape.basaltCoast(high: true)
  let flowers = Seascape.shoreFlora(high: true)
  let fruit = Seascape.shoreFruit()
  let nest = Seascape.shoreNest(high: true)
  var stages: [Int: Int] = [:]
  let shelf = Seascape.shelves(detailed: true)
  let caves = Seascape.vaults(detailed: true)
  let wing = Seascape.pilgrim(detailed: true)
  let petals = Seascape.cocoon()
  let nerve = Seascape.nerve()
  let giants = Titan.allCases.map(Seascape.monument)
  let grafts = Titan.allCases.map(Seascape.graft)
  let colonies = Biome.allCases.map(Seascape.colony)
  let species: [RGB] = [
    [0.021, 0.92, 0.78], [0.49, 0.93, 0.12], [0.19, 0.55, 1], [1, 0.24, 0.08],
    [1, 0.46, 0.06], [1, 0.04, 0.17], [0.59, 0.11, 1],
  ]
  let titanColors: [RGB] = [[1, 0.29, 0.06], [0.46, 0.23, 1], [0.13, 0.38, 1], [1, 0.59, 0.13]]
  var bodies: [Int: Anatomy] = [:]
  var genes: [Int: DNA] = [:]
  var points = [ReferenceSample]()
  var path = [V]()
  var lastClock: Float = -1
  init(_ width: Int, _ height: Int) { image = ReferenceFrame(width, height) }
  func reset() {
    stages.removeAll()
    bodies.removeAll()
    genes.removeAll()
    path.removeAll()
    lastClock = -1
  }
  func reserve(_ n: Int) {
    if points.count < n { points += Array(repeating: ReferenceSample(), count: n - points.count) }
  }

  func piece(
    _ mesh: Seascape, _ shape: SetPiece, _ tint: RGB, _ time: Float, pos: V3 = .zero,
    yaw: Float = 0, scale: V3 = V3(repeating: 1), value: Float = 0, hero: V = .zero,
    kind: Titan? = nil
  ) {
    let c = cos(yaw)
    let s = sin(yaw)
    let lens = image.lens
    var m = ReferenceMaterial(ink: tint, t: time)
    if shape == .titan { m.surface = .valves }
    if shape == .sand { m.surface = .sand }
    let shadow = Trench.portal(hero: hero, camera: lens.eye)
    reserve(mesh.vertices.count)
    for (i, v) in mesh.vertices.enumerated() {
      var p = v.p
      let uv = v.uv
      let n = rotate(v.n, c, s)
      let rim = sq(1 - sat(abs((n * lens.dir).sum())))
      var ink = tint
      var a: Float = 1
      switch shape {
      case .shelf:
        let top = smooth(-11.7, -3.3, p.y)
        let phase = p.y * 1.7 + 0.30 * sin(2.2 * p.z + p.x) + 0.11 * sin(6.6 * p.x)
        let bands = 0.5 + 0.5 * cos(6.2 * phase)
        let caustic = p4(
          sat(cos(p.x * 1.47 - p.z + 0.84 * sin(1.7 * p.z + time * 0.4) + time * 0.5)))
        let lip = smooth(0, 0.39, 1 - abs(n.y))
        let fill = sat((n * image.light).sum())
        let low: RGB = [0.0007, 0.002, 0.011]
        let blue = mix([0.021, 0.38, 0.59], tint, 0.53)
        let basins = 0.003 + 0.004 * caustic
        let ridge = 0.006 + 0.013 * bands + 0.014 * fill + 0.023 * caustic + 0.016 * lip
        ink = low + blue * (basins + ridge * top)
      case .gate:
        let offset = V(p.x, p.z) - V(shadow.x, shadow.y) - V(shadow.z, shadow.w) * p.y
        let inside = smooth(1.95, 4.65, sqrt((offset * offset).sum()))
        let lines = p8(sat(cos(25.13274 * uv.x + 0.37 * sin(14 * uv.y))))
        let wave = p4(sat(cos(p.x * 3.1 + 1.4 * p.y - time * 1.23)))
        let nacre = 0.5 + 0.5 * sin(19 * uv.y + 3.2 * p.x + rim * 6)
        let hue = mix([0.031, 0.23, 0.28], [0.22, 0.06, 0.25], nacre)
        ink = hue * (0.14 + rim * 1.35 + 0.75 * lines) + V3(0.23, 0.63, 0.75) * (wave * lines)
        ink *= 0.44 + 0.56 * smooth(-4.3, 1.5, p.y)
        a = inside * 0.68
      case .garden:
        let h = sat(p.y * 0.4)
        p.x += (0.32 * sin(time * 1.25 + p.z + p.y) + 0.24 * cos(pos.x)) * h * h
        p.z += 0.17 * cos(p.y - time) * h
        let line = p8(sat(cos(10 * p.y + p.x - 1.6 * time)))
        let top = smooth(0.57, 1, uv.y)
        ink = V3(0.003, 0.012, 0.029) + tint * (0.008 + 0.023 * h + 0.091 * rim + 0.047 * line)
        ink += mix(tint, [0.37, 0.83, 0.91], 0.47) * (top * top * 0.089)
      case .pilgrim:
        let wing = smooth(1.02, 4.1, abs(p.x))
        let tail = smooth(0.85, 6.82, p.z)
        let stroke = time * 1.32 - 0.7 * abs(p.x) - p.z * 0.66
        p.y += 1.27 * wing * cos(stroke) + 0.37 * tail * sin(1.8 * time - p.z)
        p.x += 0.61 * tail * sin(time * 1.35 - p.z * 1.2) - 0.108 * wing * p.x * cos(stroke)
        p.z += 0.2 * wing * sin(stroke) - 0.11 * sin(1.5 * time) * smooth(2.7, 3.9, -p.z)
        let wave = 0.5 + 0.5 * cos(6.28318 * uv.y + 1.2 * time)
        let bars = p8(sat(cos(50.26548 * uv.x + 3.5 * uv.y)))
        ink =
          mix(tint, [0.14, 0.32, 0.68], 0.52) * (0.014 + 0.037 * wave + 0.057 * bars + 0.14 * rim)
      case .titan:
        let phase = time * 1.45 - p.z * 2.8
        let amp = 0.045 + 0.07 * value
        switch kind {
        case .leviathan:
          p.x += amp * sin(phase) * max(0, p.z + 0.38)
          p.y += amp * cos(phase + abs(p.x) * 2.1) * abs(p.x) * 1.8
        case .mother:
          let squeeze = sin(time * 2.4 + p.y * 2)
          p.x *= 1 + squeeze * amp
          p.z *= 1 + squeeze * amp
          p.y -= amp * 1.6 * squeeze * (p.y + 0.32)
        case .devourer:
          let twist = amp * sin(3 * time + 3 * sqrt(p.x * p.x + p.z * p.z)) * smooth(-0.2, 0.4, p.y)
          p = rotate(p, cos(twist), sin(twist))
          p.y += 0.69 * twist
        default:
          let wave = cos(1.7 * time - 4.1 * sqrt(p.x * p.x + p.z * p.z))
          p.y += wave * (1 + p.y) * amp
          p.x *= 1 + amp * (0.62 * wave + value * 0.38)
          p.z *= 1 + amp * (0.62 * wave + value * 0.38)
        }
        ink = [0.0014, 0.009, 0.023]
      case .cyst:
        let expand = smooth(0.51, 0.98, value)
        let toward = sat(0.5 - p.z / 5.24)
        p *= 1 + expand * toward * 1.8 + 0.027 * sin(13 * value + 3 * p.z)
        p.z += expand * toward * 2.9
        let fringe = p8(sat(cos(2 * Float.pi * uv.x)))
        let thread = p8(sat(cos(25 * uv.y - 18 * value + 3 * sin(uv.x * 3.14))))
        a = (0.086 + 0.24 * fringe + 0.095 * thread) * (1 - smooth(0.57, 0.94, value))
        ink = tint * (0.3 + fringe + thread * 0.42)
      case .offering, .nerve:
        p.y += sin(4.5 * time - uv.y * 5) * uv.y * 0.052
        let sparks = p8(sat(cos(8 * uv.y - time * 4)))
        ink = tint * (0.21 + 0.44 * uv.y + 0.56 * rim + sparks * 0.46)
      case .sand, .basalt, .flora, .nest:
        let q = V(p.x, p.z)
        let d = (q - hero).length
        let fog = smooth(7, 48, shape == .basalt ? d - 19 : d) * 0.82
        let grain =
          0.5 + 0.5 * sin(2.84 * p.z + 1.23 * p.x + 0.51 * sin(19 * p.z) + 1.2 * sin(7.7 * p.x))
        switch shape {
        case .basalt:
          let ledge = smooth(0.87, 0.97, uv.y) + p4(sat(n.y))
          let facing = abs((n * V3(0.17, 0.44, -0.87)).sum())
          ink = mix([0.017, 0.008, 0.044], [0.12, 0.041, 0.105], grain) * (0.31 + 0.72 * facing)
          ink += V3(0.42, 0.116, 0.058) * (ledge * (0.42 + 0.4 * grain))
        case .flora:
          let wind = sin(time * 1.46 + 0.84 * p.x + 0.48 * p.z) * uv.y * uv.y
          p.x += (0.024 + 0.033 * max(0, p.y)) * wind
          let edge = abs((uv.x - floor(uv.x)) * 2 - 1)
          let filament = exp(-13 * edge) + 0.71 * smooth(0.84, 0.995, edge)
          let facing = abs((n * image.light).sum())
          let stem: RGB = uv.x > 3.5 ? [0.087, 0.024, 0.092] : [0.006, 0.072, 0.062]
          let veins: RGB = uv.x > 1.5 ? [0.82, 0.18, 0.047] : [0.026, 0.52, 0.35]
          ink = stem * (0.24 + facing * 1.2) + veins * ((0.12 * grain + 0.27 * filament) * uv.y)
          ink += veins * (smooth(0.72, 1, uv.y) * 0.31)
          if uv.x > 5.5 {
            ink = mix([0.033, 0.08, 0.071], [1.54, 0.69, 0.14], smooth(0.59, 0.87, uv.y))
          }
          let near = (p - lens.eye).length3
          a = smooth(0.46, 0.81, near / lens.distance)
        case .nest:
          if uv.x < 1.5 { a = 0 } else { ink = tint * (0.31 + 0.44 * sq(uv.y) + 0.34 * grain) }
        default:
          let ridge = 0.5 + 0.5 * cos(p.x * 0.89 + sin(p.z * 1.27) + 1.03 * grain)
          ink =
            mix([0.018, 0.008, 0.033], [0.12, 0.042, 0.082], ridge)
            * (0.67 + 0.66 * sat(0.5 + n.z * 3.2))
          ink += V3(0.032, 0.021, 0.029) * grain
          if uv.x < 1.48 {
            let wave = 0.5 + 0.5 * cos(33 * uv.x + 1.2 * grain - 1.8 * time)
            let ripple = sin(18.5 * d - 5.7 * time) * exp(-0.54 * d)
            var pool = mix(
              [0.002, 0.039, 0.084], [0.006, 0.22, 0.24], sat(0.37 + 0.63 * ridge + 0.13 * ripple))
            pool += V3(0.04, 0.13, 0.145) * (wave * wave * sat(0.44 + ripple))
            ink = mix(pool, ink, smooth(0.98, 1.06, uv.x))
            ink += V3(0.14, 0.85, 0.86) * (exp(-42 * abs(uv.x - 1)) * (0.5 + 0.41 * wave))
          }
          if uv.y < 1.55 {
            let heat = 0.58 + 0.42 * sin(5.1 * time + grain + uv.y * 9.7)
            let acid = V3(0.98, 0.078, 0.018) * (0.18 + heat * 0.36 + grain * 0.69)
            ink = mix(acid, ink, smooth(0.89, 1, uv.y))
            ink += V3(1.42, 0.21, 0.041) * exp(-37 * abs(uv.y - 1))
          }
          ink = mix(ink, [0.046, 0.066, 0.14], smooth(22, 24, q.length))
        }
        ink = mix(ink, mix([0.34, 0.13, 0.17], [0.095, 0.043, 0.17], smooth(0, 8, p.y)), fog)
      case .pod:
        ink = uv.x < 1.5 ? tint * (0.93 + 0.35 * cos(31.4159 * uv.x + uv.y * 1.5)) : tint * uv.y
        ink += V3(1.44, 1.12, 0.34) * p4(sat(n.y))
      }
      let q = pos + rotate(p * scale, c, s)
      points[i] = ReferenceSample(
        p: lens.screen(q), n: n, tint: ink, uv: shape == .sand ? V(p.x, p.z) : uv, alpha: a)
    }
    image.triangles(points, mesh.indices, m)
  }

  func animal(_ w: World, _ i: Int, _ time: Float, isolated: Bool) {
    let a = w.animals[i]
    let hero = i == 0
    let stage = w.amphibianStage(index: i)
    if genes[i] != a.dna || stages[i] != stage {
      let crown = hero ? (w.imprint?.crown ?? []) : []
      let form = stage.map { a.dna.landAnatomy(adaptation: $0, role: a.kind) } ?? a.dna.anatomy()
      bodies[i] = Anatomy(parts: form + crown, detailed: hero)
      if let stage { bodies[i]?.terrestrialGait = Gait(adaptation: stage, role: a.kind) }
      stages[i] = stage
      genes[i] = a.dna
    }
    guard var mesh = bodies.removeValue(forKey: i) else { return }
    if hero {
      mesh.grasp = isolated ? nil : w.grasp(at: time)
      mesh.gatheringTarget = isolated ? nil : w.gatheringTarget
      mesh.cloaked = !isolated && a.cloaked
      if a.transforming { mesh.budding = w.landBuds(in: mesh.parts) }
    }
    mesh.injury = a.injury
    mesh.physiology = a.physiology
    #if GENESIS_REFERENCE
      if hero && mesh.physiology == nil { mesh.physiology = Physiology() }
      if !hero { mesh.grasp = w.grasp(by: i, at: time) }
    #endif
    mesh.trauma = a.trauma
    mesh.poisoned = (a.wounds?.poison ?? 0) > 0
    mesh.finSide = a.wounds?.finSide ?? -1
    if a.dna[.tendril] > 0 {
      mesh.armContact.prepare(world: w, index: i, time: time, isolated: isolated)
    }
    let yaw = a.transforming ? a.moltAngle(start: 0, drift: 0.13 * sin(time)) : a.yaw
    let size = a.transforming && !w.onLand ? a.moltSize : a.size
    let height = w.bodyY(i, at: time)
    if let shore = w.shore {
      mesh.terrestrialGait?.advance(
        a, time: time, oxygen: i == 0 ? shore.oxygen : 100,
        height: height, yaw: yaw, growth: i == 0 ? w.landGrowth : 1, ground: Shore.ground(at:))
    }
    mesh.pose(time + Float(i), a.action, a.progress, a.bend)
    let center = v3(a.pos, height)
    let c = cos(yaw)
    let s = sin(yaw)
    let ordinary = hero ? (w.imprint?.pigment ?? species[0]) : species[a.kind.rawValue]
    let pigment = hero && aurora
      ? mix([1, 0.43, 0.06], [0.51, 0.15, 1], 0.5 + 0.47 * sin(2 * time)) : ordinary
    reserve(mesh.vertices.count)
    for (index, v) in mesh.vertices.enumerated() {
      let q = center + rotate(v.p, c, s) * size
      points[index] = ReferenceSample(
        p: image.lens.screen(q), n: rotate(v.n, c, s), uv: v.uv, pulse: v.light)
    }
    image.triangles(
      points, mesh.indices,
      ReferenceMaterial(surface: .skin, ink: pigment, intensity: hero ? 1 : 0.66, hero: hero, t: time))
    bodies[i] = mesh
    if hero {
      for titan in w.trophies {
        piece(
          grafts[titan.rawValue], .offering, titan.emission, time, pos: center, yaw: yaw,
          scale: V3(repeating: size))
      }
    }
  }

  func water(_ w: World, _ shot: Shot, _ time: Float) {
    let hero = w.player
    let eye = image.lens
    let hue = w.ocean.hue
    piece(shelf, .shelf, hue, time)
    let ray = Trench.ray(at: w.clock)
    piece(wing, .pilgrim, hue, time, pos: ray.position, yaw: ray.yaw)
    let garden = colonies[w.ocean.biome.rawValue]
    for i in 0..<62 {
      let a = Float(i) * 2.39996
      let r = sqrt(Float(i) + 0.4) * 3
      let q = Trench.root([r * cos(a), r * sin(a)])
      let position = eye.screen(q)
      let margin = eye.focal * 3.5 * position.z
      if position.z == 0 || position.x < -margin || position.y < -margin
        || position.x > Float(image.w) + margin || position.y > Float(image.h) + margin
      {
        continue
      }
      piece(
        garden, .garden, hue, time, pos: q, yaw: a, scale: V3(repeating: 0.87 + 0.15 * cos(3 * a)))
    }
    if let g = w.ocean.giant, !shot.isolate {
      let ink = titanColors[g.kind.rawValue]
      let height = min(1, min(g.progress, 1 - g.progress) * 11)
      let q = v3(g.pos, -3.6 + height * 1.95 - g.retreat * 2.7)
      let dim = 1 - g.retreat * 0.26
      piece(
        giants[g.kind.rawValue], .titan, ink * (1 - sq(g.retreat)), time, pos: q, yaw: g.yaw,
        scale: V3(g.radius, g.radius * 0.36, g.radius) * dim, value: g.pulse, kind: g.kind)
      if let target = g.target {
        let color: RGB = g.kind.hostile ? [0.12, 1, 0.87] : [0.61, 1, 0.21]
        piece(nerve, .nerve, color, time, pos: v3(target, -0.03), scale: [1, -q.y, 1])
        image.halo(target, 0.69, color * 0.8, 0.031)
        image.beam(v3(target, 0.18), 0.84, color * 0.8)
      }
      if !g.released {
        let hazard: RGB =
          g.kind == .mother
          ? [0.18, 0.84, 0.56] : g.signal == .strike ? [0.95, 0.07, 0.035] : [0.93, 0.58, 0.12]
        image.halo(g.pos, g.fieldRadius, hazard * 0.54, 0.035)
      }
      if let p = g.rite.response {
        image.halo(p, g.rite.outer, [1, 0.07, 0.04], 0.061, haze: 0.061)
        if g.rite.inner > 0 { image.halo(p, g.rite.inner, [1, 0.26, 0.13], 0.04) }
      }
      if g.released {
        for i in 0..<88 {
          let u = g.retreat * 1.82 - 0.76 * Float(i) / 88
          if u <= 0 || u >= 1 { continue }
          let phi = 7 * Float.pi * u + (i.isMultiple(of: 2) ? 0 : Float.pi)
          let f = smooth(0, 1, u)
          let p = mix(q, v3(hero.pos), f) + V3(sin(phi), cos(phi), 0) * (1.05 - f)
          image.beam(p, 0.25, ink * sin(u * Float.pi), onTop: true)
        }
      }
    }
    if !shot.isolate {
      for vent in World.vents {
        image.halo(vent, World.ventRadius, [0.68, 0.047, 0.019], 0.032, haze: 0.03)
        image.beam(v3(vent, -0.8), 2.1, [0.34, 0.021, 0.007])
      }
      let sight = w.pelagicSight(for: hero)
      for p in w.activeFood where (p - hero.pos).length < sight {
        let seed = v3(p, 0.125 * sin(time + p.x))
        image.beam(seed, 0.41, [0.12, 0.43, 0.029])
        image.beam(seed, 0.106, [0.98, 1.4, 0.19], hard: 0.12)
        image.beam(seed + [0.01, 0.035, -0.01], 0.05, [0.73, 1.78, 1.17])
      }
      for i in w.animals.indices.dropFirst().reversed() {
        let a = w.animals[i]
        if (a.pos - hero.pos).length > sight + 0.7 || (a.hp <= 0 && a.remaining <= 0) { continue }
        let p = eye.screen(v3(a.pos))
        let d = 2.2 * eye.focal * p.z * a.size
        if p.z <= 0 || p.x < -d || p.y < -d || p.x > Float(image.w) + d || p.y > Float(image.h) + d
        {
          continue
        }
        animal(w, i, time, isolated: false)
      }
      piece(caves, .gate, hue, time, hero: hero.pos)
      if lastClock >= 0 && abs(w.clock - lastClock) < 0.2 {
        path.append(hero.pos)
        if path.count > 19 { path.removeFirst() }
        for (i, p) in path.enumerated() {
          let u = Float(i) / Float(path.count)
          let speed = sat(hero.vel.length * 0.19)
          image.beam(v3(p, -0.16), 0.16 + u * 0.41, [0.001, 0.022 * u * speed, 0.034 * u * speed])
        }
      } else {
        path.removeAll()
      }
    }
    let center = v3(hero.pos)
    image.beam(center, hero.size * 2.34, [0.003, 0.091, 0.114])
    if hero.action == .bite && !shot.isolate {
      let radius = hero.dna.reach + hero.voltage * 0.81
      image.halo(hero.pos, radius * hero.progress, [0.16, 0.46, 0.93], 0.069, haze: 0.038)
    }
    animal(w, 0, time, isolated: shot.isolate)
    if hero.transforming {
      let u = hero.progress
      let radius = hero.size * (0.88 + 0.12 * sin(u * Float.pi))
      if u < 0.92 {
        piece(
          petals, .cyst, [0.12, 0.95, 0.87], time, pos: center,
          yaw: hero.moltAngle(start: 0, drift: 0.13 * sin(time)),
          scale: V3(repeating: radius), value: u)
      }
      for i in 0..<146 {
        let f = Float(i)
        let a = f * 2.39996 + 2 * u
        let r = (1.34 + 0.41 * sin(f) + max(0, (u - 0.51) / 0.49) * 2.6) * hero.size
        image.beam(
          center + V3(cos(a) * r, 0.68 * sin(3 * a), sin(a) * r), 0.094 * sin(u * Float.pi),
          [0.14, 0.82, 0.98])
      }
    }
    if hero.action == .feed || hero.action == .hit || hero.action == .bite {
      for i in 0..<32 {
        let f = Float(i)
        let a = f * 2.39996
        let u = hero.action == .feed ? 1 - hero.progress : hero.progress
        let r = hero.size * (0.57 + 1.23 * u) * (1 + 0.25 * sin(3 * a))
        image.beam(
          center + [r * cos(a), 0.32 * sin(f * 1.5), r * sin(a)], 0.16 * (1 - 0.56 * u),
          hero.action == .feed ? [0.66, 1, 0.16] : [0.39, 0.82, 1])
      }
    }
    let flow = w.current(hero.pos)
    for i in 0..<325 {
      let f = Float(i) + 0.7
      let anchor = V3(sin(53 * f) * 11.3, sin(f * 4.2 + time * 0.17) * 3.3, cos(19 * f) * 8)
      let drift = v3(flow * sin(time * 0.42 + f))
      let p = center + anchor + drift
      let r: Float = i.isMultiple(of: 17) ? 0.129 : 0.046 + 0.019 * sin(f)
      image.beam(p, r, [0.045, 0.152, 0.204])
    }
    lastClock = w.clock
  }

  func render(_ w: World, _ shot: Shot, _ time: Float) {
    let focus = shot.focus ?? v3(w.player.pos, w.onLand ? w.bodyY(0, at: time) : 0)
    image.lens = ReferenceLens(
      image.w, image.h, focus, shot.distance, shot.pitch, shot.orbit, shift: shot.shift)
    if w.onLand {
      dry(w, shot, time)
      return
    }
    image.clear(w.ocean.hue, time)
    water(w, shot, time)
    #if GENESIS_REFERENCE
      if !shot.isolate {
        waterEggs = renderNest(w, time: time)
        conditions(w, time: time)
        w.huntSignals(into: &huntMarks)
        for mark in huntMarks {
          let risk = mark.style == .rush || mark.style == .exposed
          let ink: RGB = risk ? [1, 0.11, 0.06] : [0.07, 0.85, 0.86]
          image.halo(mark.center, mark.radius, ink, 0.035)
          if mark.style == .bite || mark.style == .rush {
            for i in 1...18 {
              let p = mark.center + mark.axis * (mark.radius * Float(i) / 18)
              image.beam(v3(p), 0.055, ink)
            }
          }
        }
      } else {
        waterEggs = 0
        huntMarks.removeAll(keepingCapacity: true)
      }
    #endif
    image.finish(time: time, fade: shot.fade)
  }
}
#endif
