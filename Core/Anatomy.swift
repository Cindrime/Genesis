import Foundation

typealias V3 = SIMD3<Float>
enum Motion: Int, Codable, CaseIterable {
  case idle, swim, dash, bite, escape, feed, hit, molt, death
}
struct Vertex {
  var p: V3
  var n: V3
  var uv: SIMD2<Float>
  // Occupies the eight alignment bytes following UV0 in the 48-byte GPU stride.
  var light = SIMD2<Float>.zero
}
enum Organ {
  case tissue, mantle, heart, flagellum, fin, spine, shell, tendril, mandible, sensory, iris, pupil,
    gut, gill, veil, electrocyte, keel, streamer
}
struct Tissue: Equatable {
  let origin: V3
  let extent: V3
  let width, thickness, pigment, phase: Float
  var axial = false
  var jaw = false
  var organ = Organ.tissue
  var synthesis: Synthesis?
  var limb: LandPart?

  // Longitudinal profile in rest space. Profiles narrow at both poles.
  func profile(_ t: Float) -> Float {
    if t <= 0 || t >= 1 { return 0 }
    if let limb { return limb.bone.profile(t) }
    let s = sin(.pi * t)
    switch organ {
    case .mantle: return pow(s, 0.54) * (1.26 - 0.64 * t + 0.07 * sin(8 * t))
    case .streamer: return pow(s, 0.42) * (1.2 - 0.8 * t)
    case .flagellum: return pow(s, 0.47) * (1.48 - 1.22 * t)
    case .fin, .veil: return pow(s, 0.78) * (1.01 - 0.24 * t + 0.18 * cos(9 * t))
    case .spine, .mandible: return pow(s, 0.52) * pow(1 - t, 0.67) * 1.6
    case .tendril: return pow(s, 0.28) * (1.30 - 0.88 * t) * (1 + 0.12 * cos(36 * t))
    case .sensory: return pow(s, 0.4) * (0.72 + 1.6 * pow(t, 8))
    case .keel: return pow(s, 0.38) * (1.16 - 0.35 * t)
    case .gill: return pow(s, 0.54)
    case .heart, .iris, .pupil: return sqrt(s)
    default: return pow(s, axial ? 0.56 : 0.7) * (1.23 - 0.61 * t)
    }
  }
}
private func cross3(_ a: V3, _ b: V3) -> V3 {
  V3(a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x)
}
private func norm3(_ p: V3) -> Float { sqrt(p.x * p.x + p.y * p.y + p.z * p.z) }
private func unit3(_ p: V3, fallback: V3) -> V3 {
  let length = norm3(p)
  return length > 1e-10 ? p / length : fallback
}

// Fixed topology. Small organs use fewer rings, while the membrane remains smooth.
private struct Sweep {
  var base, first, rings, sides: Int
  var frame: V3
}
/// A wave continues along the digestive tract even when swimming interrupts
/// the short feeding animation. Its diffuse reflection travels under the skin.
private struct VitalPose {
  let effort, travel, digestion, heart, cycle: Float

  init(_ state: Physiology?, time: Float, exertion: Float, grace: Float) {
    effort = state?.effort ?? 0
    travel = state?.digestion ?? 0
    digestion = min(1, min(travel * 8, (1 - travel) * 5)) * grace
    // Integrate effort over time, so that changing speed cannot skip a heartbeat.
    let phase = time * 6 + exertion * 5
    let systole = pow(max(0, sin(phase)), 5)
    let second = pow(max(0, sin(phase - 1.53)), 8)
    heart = (systole + 0.41 * second) * grace
    cycle = 3 * time + exertion * 2.4
  }

  func bolus(_ t: Float) -> Float {
    guard digestion > 0 else { return 0 }
    let distance = t - travel
    return digestion * exp(-72 * distance * distance)
  }
}

/// Follow a diagonal tear in the undeformed coordinates of this flank. The
/// indentation and its coloured rim stay attached when the animal bends.
private func scarDepth(_ wounds: [BattleScar], axial: Float, across: Float) -> Float {
  var depth: Float = 0
  for wound in wounds where abs(wound.t - axial) < 0.21 {
    let side = across * wound.side
    guard side > 0.12 else { continue }
    let branch = 0.19 * (side - 0.55) + 0.014 * sin(18 * side)
    let edge = max(0, 1 - abs(axial - wound.t - branch) / 0.065)
    let taper = min(1, 4 * (side - 0.12))
    depth = max(depth, edge * taper * (0.54 + 0.46 * wound.severity))
  }
  return depth
}

struct Anatomy {
  let parts: [Tissue]
  var budding = Set<Int>()
  var injury: Float = 0
  var physiology: Physiology?
  var trauma: Trauma?
  var terrestrialGait: Gait?
  var poisoned = false
  var finSide: Float = -1
  var armContact = ArmContact()
  private var exertion: Float = 0
  var grasp: Grasp?
  var gatheringTarget: V3?
  var cloaked = false
  private(set) var indices: [UInt32] = []
  private(set) var vertices: [Vertex] = []
  private var sections = [SIMD2<Float>]()
  private var axes = [Sweep]()
  private var points = [V3]()
  private var velocities = [V3]()
  private var lastTime: Float?
  let rows, sides: Int

  init(parts: [Tissue], detailed: Bool) {
    self.parts = parts
    rows = detailed ? 20 : 10
    sides = detailed ? 14 : 7
    let rows = self.rows
    let sides = self.sides
    // Allocate the final topology once, including the two fans at the poles.
    let meshCounts = parts.map { organ -> (Int, Int) in
      if let limb = organ.limb { return limb.bone.topology(detailed) }
      let count: (Int, Int)
      switch organ.organ {
      case .mantle: count = detailed ? (28, 24) : (14, 12)
      case .gill, .pupil, .iris, .spine, .electrocyte: count = detailed ? (10, 9) : (6, 5)
      case .streamer: count = detailed ? (17, 5) : (9, 4)
      case .tendril, .flagellum, .sensory, .gut: count = detailed ? (24, 9) : (12, 6)
      default: count = (rows, sides)
      }
      return count
    }
    let count = meshCounts.reduce(0) { $0 + ($1.0 + 1) * $1.1 }
    let rings = meshCounts.reduce(0) { $0 + $1.0 + 1 }
    sections.reserveCapacity(count)
    vertices.reserveCapacity(count)
    indices.reserveCapacity(meshCounts.reduce(0) { $0 + 6 * ($1.0 - 1) * $1.1 })
    points.reserveCapacity(rings)
    axes.reserveCapacity(parts.count)
    for (organ, (steps, around)) in zip(parts, meshCounts) {
      let base = sections.count
      let frame = unit3(cross3([0, 1, 0], organ.extent), fallback: [1, 0, 0])
      axes.append(Sweep(base: base, first: points.count, rings: steps, sides: around, frame: frame))
      for i in 0...steps {
        let t = Float(i) / Float(steps)
        let profile = organ.profile(t)
        points.append(.zero)
        for j in 0..<around {
          let angle = Float(j) * 2 * .pi / Float(around)
          var x = cos(angle) * profile
          var y = sin(angle) * profile
          if organ.organ == .shell || organ.organ == .keel {
            let ridge = 1 + 0.12 * cos(6 * angle + 0.3 * sin(7 * t))
            x *= ridge
            y *= ridge
          }
          if organ.organ == .mantle {
            x *= 1 + 0.042 * cos(6 * angle + 4 * t)
            y *= 1 + 0.09 * cos(4 * angle + 2 * t)
          }
          if organ.organ == .fin || organ.organ == .veil {
            y += 0.62 * profile * cos(angle * 2)
          }
          sections.append([x * organ.width, y * organ.thickness])
          // Angular coordinate folded about the sagittal plane, avoiding an interpolation seam.
          let code = organ.pigment + (1 + cos(angle)) * 0.19
          vertices.append(Vertex(p: .zero, n: .zero, uv: [code, t]))
          guard i < steps else { continue }
          let a = base + i * around + j
          let b = base + i * around + (j + 1) % around
          if i > 0 { indices += [UInt32(a), UInt32(b), UInt32(a + around)] }
          if i < steps - 1 { indices += [UInt32(b), UInt32(b + around), UInt32(a + around)] }
        }
      }
    }
    velocities = Array(repeating: .zero, count: points.count)
    pose(0, .idle, 0, 0)
    lastTime = nil
  }

  mutating func pose(_ time: Float, _ action: Motion, _ progress: Float, _ bend: Float) {
    let elapsed = time - (lastTime ?? (time - 1))
    let settle = elapsed <= 0 || elapsed > 0.12 || action == .molt
    lastTime = time
    let beat = sin(Float.pi * progress)
    let pulse: Float
    switch action {
    case .hit: pulse = -1
    case .molt: pulse = 2 + progress
    case .bite, .feed: pulse = beat
    default: pulse = 0
    }
    let stealth = cloaked && (action == .idle || action == .swim || action == .dash)
    let light = SIMD2<Float>(stealth ? -2 : pulse, 0)
    let pace: Float
    switch action {
    case .idle: pace = 0.17
    case .dash: pace = 1.64
    case .escape: pace = 1.4
    case .death: pace = 0
    default: pace = 0.81
    }
    let shock = action == .hit ? beat : 0
    let bloom = action == .molt ? beat : 0
    let snap = action == .bite ? beat * beat : 0
    let gulp = action == .feed ? beat : 0
    let decay = action == .death ? progress : 0
    let grace: Float = 1 - decay
    let drive = min(1, max(-1, bend))
    if let physiology, elapsed > 0 && elapsed <= 0.12 {
      exertion += elapsed * physiology.effort * grace
    }
    let vital = VitalPose(physiology, time: time, exertion: exertion, grace: grace)
    let active = physiology != nil
    let marks = physiology?.scars ?? []
    let contraction = active ? vital.heart : pow(max(0, sin(time * 6)), 5)
    let respiration = active ? (0.064 + vital.effort * 0.064) * grace : 0.048
    let breath = 1 + respiration * sin(vital.cycle) + 0.23 * bloom + 0.19 * shock
    let grip = action == .bite ? sin(2 * Float.pi * progress) : 0
    // Borrow once per pose. Each sweep owns (rings + 1) * sides consecutive vertices.
    // End caps are written separately, so normal sampling stays inside its sweep.
    armContact.begin()
    vertices.withUnsafeMutableBufferPointer { vertices in
      for k in parts.indices {
        let o = parts[k]
        let shape = axes[k]
        let side: Float = o.origin.x < 0 ? -1 : 1
        let u = min(1, max(0, progress * 1.25))
        let bud: Float =
          action == .molt && budding.contains(k) ? max(0.012, u * u * (3 - 2 * u)) : 1
        let scar = min(1, max(0, injury))
        let loss: Float = o.organ == .tendril ? (physiology?.loss(side: side) ?? 0) : 0
        var growth: Float
        if o.organ == .fin && side == finSide && abs(o.origin.x) > 0.1 {
          growth = bud * (1 - 0.74 * scar)
        } else {
          growth = bud * (1 - 0.83 * loss)
        }
        let damage = trauma?.loss(o, side: side) ?? 0
        growth *= 1 - damage * 0.78
        let flexible =
          o.organ == .tendril || o.organ == .sensory || o.organ == .flagellum
          || o.organ == .streamer
        let eyeShift = 0.023 * sin(time * 2.7 + side)
        var previousGoal = V3.zero
        for r in 0...shape.rings {
          let t = Float(r) / Float(shape.rings)
          let q = t * growth
          var c = o.origin + o.extent * q
          let z = c.z
          // Every attachment follows the same spinal warp at its anatomical depth.
          let tail = max(0, z + 0.42)
          c.x += tail * (0.092 * pace * sin(6.8 * time - 3.85 * z) + drive * 0.14 * z)
          c.y += 0.028 * grace * sin(3 * time - 4 * z) - decay * tail * 0.22
          c.z *= 1 - 0.15 * shock
          c.z -= max(0, -z) * snap * 0.18
          let phase = time * 6.8 + o.phase
          switch o.organ {
          case .tendril:
            // Throw outward, close over the prey, then draw it towards the jaws.
            let coil = 0.19 * sin(phase - 7 * t) * grace + 0.28 * grip - 0.62 * snap
            c.x += side * q * (coil + 0.39 * sin(t * 4) + 0.19 * bloom) + 0.28 * drive * q * q
            c.z += q * (-0.19 * snap + 0.17 * gulp + 0.16 * decay)
            c.y += q * (0.13 * sin(phase - 5 * t) + 0.12 * snap - 0.29 * decay)
          case .streamer:
            c.x += q * (side * 0.19 * sin(t * 3.1) + 0.13 * sin(phase - 6 * t))
            c.y += q * (0.14 * cos(phase - 4 * t) - 0.25 * decay)
          case .mandible:
            c.x += side * q * (0.13 * sin(t * 4) + 0.18 * gulp - 0.18 * snap)
            c.z -= q * snap * 0.14
          case .flagellum:
            c.x += q * q * (0.18 + 0.21 * pace) * sin(phase - 5 * t) * grace
            c.y += q * 0.092 * cos(phase - 5 * t) * grace
          case .fin, .veil:
            let flap = sin(time * 6.8 - 3 * t + o.phase * 0.36)
            c.y += q * q * ((0.12 + 0.23 * pace) * flap - 0.32 * decay)
            c.x += side * q * (0.17 * sin(.pi * t) + 0.18 * bloom - 0.11 * pace - 0.34 * decay)
            c.z += q * q * (0.11 * flap + 0.13 * pace)
          case .sensory:
            c.x += q * (eyeShift * 3 + drive * 0.13)
            c.y += q * (0.05 * cos(phase - 3 * t) - 0.25 * decay)
          case .pupil:
            c.x += eyeShift + drive * 0.019
            c.z += 0.018 * cos(time * 2.6 + side)
          case .gut:
            c.x += 0.068 * sin(t * 11 + time * 1.7)
            c.y += 0.045 * sin(t * 8 - time * 3)
            if active {
              c.y += 0.088 * sin(Float.pi * t) + 0.05 * vital.bolus(t)
              c.x += 0.057 * sin(9 * t + vital.cycle) * vital.digestion
            }
          case .gill:
            c.x += side * q * 0.035 * sin(4 * time - 4 * z)
            c.y += q * 0.028 * cos(4 * time - 4 * z)
            if active {
              c.y += q * (0.043 + 0.068 * vital.effort) * sin(vital.cycle - 4 * z) * grace
            }
          case .spine:
            c.z += q * q * Spine.sweep
            c.y += q * (0.09 * shock - 0.12 * decay)
          case .tissue:
            if !o.axial {
              c.x += q * t * side * 0.15 * sin(phase - t * 5) * pace
              c.y += q * (0.08 + pace * 0.18) * cos(time * 5 + o.phase - t * 4)
            }
          default: break
          }
          if let fusion = o.synthesis {
            fusion.flex(&c, side, time, q, action, beat, gatheringTarget)
          }
          terrestrialGait?.shape(&c, tissue: o, t: t, growth: growth)
          if decay > 0 {
            c.x *= 1 - 0.67 * decay
            c.y *= 1 - 0.67 * decay
            c.z *= 1 - 0.36 * decay
          }
          let j = shape.first + r
          if flexible && !settle && r > 0 {
            // Critically damped response. A forward constraint pass prevents a stretched tentacle.
            let omega: Float = 32 - 19 * t
            let offset = points[j] - c
            let impulse = (velocities[j] + offset * omega) * elapsed
            let attenuation = exp(-omega * elapsed)
            let free = c + (offset + impulse) * attenuation
            let length = norm3(c - previousGoal)
            let tangent = unit3(
              free - points[j - 1], fallback: unit3(c - previousGoal, fallback: [0, 0, 1]))
            points[j] = points[j - 1] + tangent * length
            velocities[j] = (velocities[j] - impulse * omega) * attenuation
          } else {
            points[j] = c
            velocities[j] = .zero
          }
          previousGoal = c
        }

        if o.organ == .tendril && action != .death && action != .molt {
          armContact.solve(
            points: &points, velocities: &velocities, first: shape.first,
            rings: shape.rings, tissue: o, growth: bud * (1 + 0.04 * loss))
        }

        // Project each tip after spring integration. A smooth displacement distributes
        // the correction along the arm without moving its root or changing the spring state.
        let tip = shape.first + shape.rings
        let start = points[shape.first]
        var hold: Float = 0
        var control = V3.zero
        var end = V3.zero
        if o.organ == .tendril, o.synthesis != .forager, let grasp, action != .molt && action != .death {
          hold = grasp.weight * (1 - loss)
          let span = abs(o.extent.z)
          end = grasp.contact(side: side, span: span)
          let back = max(0, min(1, grasp.center.z + 0.28))
          let crossing = max(0, min(1, -side * grasp.center.x))
          // Route each arm around its own flank, lifting over a crossing on the far side.
          control = (start + end) * 0.5
          control.x += side * (0.25 + 0.18 * span + 0.76 * back)
          control.y += 0.28 + 0.12 * span + crossing * 0.54
          control.z -= 0.35 + crossing * 0.72
        }
        func displaced(_ index: Int, _ point: V3) -> V3 {
          guard hold > 0 else { return point }
          let v = Float(index - shape.first) / Float(shape.rings)
          let a = 1 - v
          let curve = start * (a * a) + control * (2 * v * a) + end * (v * v)
          return point + (curve - point) * hold
        }

        // Parallel transport along each deformed curve, including articulated tips.
        var lateral = shape.frame
        for r in 0...shape.rings {
          let t = Float(r) / Float(shape.rings)
          let j = shape.first + r
          let tangent = unit3(
            displaced(min(tip, j + 1), points[min(tip, j + 1)])
              - displaced(max(shape.first, j - 1), points[max(shape.first, j - 1)]),
            fallback: [0, 0, 1])
          let vertical = unit3(cross3(tangent, lateral), fallback: [0, 1, 0])
          lateral = unit3(cross3(vertical, tangent), fallback: shape.frame)
          var radius = growth * (1 - 0.75 * decay)
          var signal = light
          if active {
            // Negative values are unambiguously distinguishable from ordinary
            // UVs, even in a renderer which mirrors the vertical UV axis.
            switch o.organ {
            case .heart:
              signal.y = -(0.12 * grace + 0.88 * contraction)
            case .mantle:
              let meal = vital.bolus((t - 0.066) / 0.874)
              signal.y = -1 + 0.82 * meal
              radius *= 1 + 0.083 * meal
            case .tendril where loss > 0:
              // Compress length more than girth and let the tip swell as it regrows.
              let tipBud = max(0, (t - 0.59) / 0.41)
              signal.y = -loss * tipBud * grace
              radius = bud * (1 - 0.75 * decay) * (1 - loss * (0.44 - 0.48 * tipBud))
            case .gut:
              let meal = vital.bolus(t)
              signal.y = -(0.035 * grace + 0.965 * meal)
              radius *= 1 + 1.09 * meal
            default: break
            }
          }
          // Whole sweeps share a signal range so interpolation never crosses bands.
          if damage > 0 { signal.y = -4 - damage }
          if o.organ == .heart {
            if (trauma?.fever ?? 0) > 0 { signal.y = -6 - contraction }
            if poisoned { signal.y = -8 - contraction }
          }
          if o.organ == .heart { radius *= 1 + 0.22 * contraction }
          if o.organ == .mantle || o.organ == .keel {
            radius *= breath + 0.035 * sin(3 * time - 7 * t) + 0.28 * gulp * (1 - t)
          }
          if o.organ == .gut && !active {
            let bolus = t - progress
            radius *= 1 + 1.4 * gulp * exp(-40 * bolus * bolus)
          }
          if o.organ == .gill { radius *= 1 + 0.19 * sin(4 * time - 2 * t + o.phase) }
          if o.organ == .pupil { radius *= 1 - 0.28 * shock + 0.12 * gulp }
          if o.organ == .electrocyte {
            radius *= 1 + 0.21 * snap + 0.09 * sin(time * 9 + o.phase - 5 * t)
          }
          if let gait = terrestrialGait {
            radius *= gait.radius(o)
            if o.limb?.bone == .lung { signal.y = -10 - gait.inspiration }
          }
          let centre = displaced(j, points[j])
          for l in 0..<shape.sides {
            let i = shape.base + r * shape.sides + l
            let sample = sections[i] * radius
            var point = centre + lateral * sample.x + vertical * sample.y
            if o.organ == .mantle && point.x * finSide > 0 && scar > 0 {
              let notch = max(0, 1 - abs(t - 0.43) * 7)
              point.x *= 1 - 0.21 * scar * notch
            }
            var vertexLight = signal
            if o.organ == .mantle && !marks.isEmpty {
              let across = (vertices[i].uv.x - o.pigment) / 0.19 - 1
              let ridge = scarDepth(marks, axial: t, across: across)
              if ridge > 0 {
                point += (centre - point) * (0.17 * ridge)
                vertexLight.y = -1 - ridge
              }
            }
            vertices[i].p = point
            vertices[i].light = vertexLight
            if r == 0 { vertices[i].n = -tangent }
            if r == shape.rings { vertices[i].n = tangent }
          }
        }
        let sides = shape.sides
        for r in 1..<shape.rings {
          let start = shape.base + r * sides
          let last = start + sides - 1
          var left = vertices[last].p
          for i in start...last {
            let right = vertices[i == last ? start : i + 1].p
            let b = vertices[i + sides].p - vertices[i - sides].p
            vertices[i].n = unit3(cross3(right - left, b), fallback: [0, 1, 0])
            left = vertices[i].p
          }
        }
      }
    }
  }
}
enum Morph {
  static func larva(fins: Int, path: FinPath? = nil) -> [Tissue] {
    var p = [
      Tissue(
        origin: [0, 0, -0.83], extent: [0, 0, 1.67], width: 0.51, thickness: 0.39, pigment: 0,
        phase: 0, axial: true, organ: .mantle),
      Tissue(
        origin: [0, 0.22, -0.55], extent: [0, 0.045, 0.68], width: 0.163, thickness: 0.173,
        pigment: 1,
        phase: 0, axial: true, organ: .heart),
      Tissue(
        origin: [0, 0, 0.44], extent: [0, 0, 1.18], width: 0.135, thickness: 0.09, pigment: 2,
        phase: 1, organ: .flagellum),
    ]
    for i in 0..<fins {
      for x: Float in [-1, 1] {
        let sail = i == 1 && path == .sail
        let span: V3 =
          i == 0 ? [0.78 * x, 0, 0.83] : sail ? [1.32 * x, 0.06, 1.14] : [0.32 * x, -0.06, 1.43]
        p.append(
          Tissue(
            origin: [0.22 * x, 0, Float(i) * 0.3 - 0.34], extent: span,
            width: i == 0 ? 0.28 : sail ? 0.48 : 0.15,
            thickness: i == 0 || sail ? 0.052 : 0.095, pigment: 2, phase: Float(i) * 4 + x,
            organ: .fin))
      }
    }
    return p
  }
}
