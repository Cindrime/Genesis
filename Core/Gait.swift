import Foundation

private func gaitUnit(_ p: V3) -> V3 { p / max(0.00001, sqrt((p * p).sum())) }

/// Two links with an outward pole. A smooth blend through the joint and an
/// overlapping terminal pad keep the leg continuous through every angle.
struct LegPose {
  var hip = V3.zero
  var knee = V3.zero
  var heel = V3.zero
  var pad = V3.zero
  var landing = V.zero
  var lift: Float = 0
  var slope = V3.zero

  mutating func solve(_ root: V3, target: V3, side: Float, front: Bool) {
    hip = root
    let d = target - root
    let axis = gaitUnit(d)
    let reach = sqrt((d * d).sum())
    let pole = V3(side, 0.46, front ? 0.91 : -0.75)
    let normal = gaitUnit(pole - axis * (pole * axis).sum())
    // Equal links solve the knee as the intersection of two spheres. At
    // extreme turns the soft tissue extends instead of pulling the foot up.
    let half = reach * 0.5
    let bone: Float = front ? 0.67 : 0.76
    let radius = sqrt(max(0.008, bone * bone - half * half))
    knee = root + d * 0.5 + normal * radius
    heel = target
    pad = heel + V3(side * 0.078, -0.054, -0.095)
    slope = .zero
  }

  func leg(_ u: Float) -> V3 {
    func joint(_ p: V3, _ q: V3, _ r: V3, _ t: Float) -> V3 {
      let a = p + (q - p) * t
      let b = q + (r - q) * t
      return a + (b - a) * t
    }
    // Trim both links by the same fraction of their parameter domain.
    // Quadratic corners preserve position and tangent at the join.
    if u < 0.30 { return hip + (knee - hip) * (u / 0.44) }
    if u < 0.58 {
      let a = hip + (knee - hip) * (0.30 / 0.44)
      let b = knee + (heel - knee) * 0.35
      return joint(a, knee, b, (u - 0.30) / 0.28)
    }
    if u < 0.72 { return knee + (heel - knee) * ((u - 0.44) / 0.40) }
    if u < 0.96 {
      let a = knee + (heel - knee) * 0.7
      let b = heel + (pad - heel) * 0.75
      return joint(a, heel, b, (u - 0.72) / 0.24)
    }
    return heel + (pad - heel) * ((u - 0.84) / 0.16)
  }

  func toe(_ t: Float, digit: Int, side: Float, claw: Bool) -> V3 {
    let fan = Float(digit)
    let spread = 0.147 - 0.044 * lift
    let root = leg(0.91)
    let target = pad + V3(side * 0.148 + fan * spread, -0.039, -0.31 + abs(fan) * 0.082)
    var p = root + (target - root) * t
    p.y += slope[digit + 1] * t
    p.y += 0.041 * sin(.pi * t) + lift * (0.12 * t - 0.16 * t * t)
    if claw { p.y += 0.067 * sin(t * .pi * 0.96) }
    return p
  }
}

/// Track the sole in world space, independently of body orientation. Motion is
/// distance-driven. A foot in flight can finish its step after the player stops.
private struct Sole {
  var from = V.zero
  var current = V.zero
  var progress: Float = 1

  mutating func reset(_ p: V) {
    from = p
    current = p
    progress = 1
  }

  mutating func trace(
    _ neutral: V, drift: V, size: Float, fraction: Float, dt: Float, trigger: Bool
  ) -> Float {
    if progress == 1 && (trigger || (current - neutral).length > 0.79 * size) {
      from = current
      progress = 0
    }
    guard progress < 1 else { return 0 }
    progress = min(1, progress + max(fraction * 2.18, dt * 4.9))
    let u = progress * progress * (3 - 2 * progress)
    let lead = min(0.26, 0.205 * (1 - progress) + 0.072)
    let to = neutral + (drift * lead).limited(size * (0.31 + 0.55 * (1 - progress)))
    current = from + (to - from) * u
    return max(0, sin(progress * .pi))
  }
}

struct Gait {
  let adaptation: Int
  let role: Species
  private(set) var oxygen: Float = 100
  private(set) var inspiration: Float = 0
  private(set) var step: Float = 0
  private(set) var legs = [LegPose](repeating: LegPose(), count: 4)
  private var feet = [Sole](repeating: Sole(), count: 4)
  private var lastTime: Float?
  private var lastPosition = V.zero
  private var lastYaw: Float = 0
  private var respiratoryPhase: Float = 0
  private var strength: Float = 0
  private var plates: Float = 0

  init(adaptation: Int, role: Species) {
    self.adaptation = adaptation
    self.role = role
  }

  static func socket(_ i: Int) -> V3 {
    [i % 2 == 0 ? -0.268 : 0.268, -0.074, i < 2 ? -0.32 : 0.35]
  }

  private func footpoint(_ i: Int, position: V, yaw: Float, size: Float) -> V {
    let side: Float = i % 2 == 0 ? -1 : 1
    let span: Float = role == .dart ? 0.84 : role == .warden ? 1.12 : 1
    let x = side * (i < 2 ? 0.94 : 1.09) * span
    let z: Float = i < 2 ? -0.71 : 0.84
    let c = cos(yaw), s = sin(yaw)
    return position + V(c * x + s * z, c * z - s * x) * size
  }

  /// The respiration oscillator integrates frequency to avoid a phase jump
  /// whenever speed, oxygen or the player's held input suddenly changes.
  mutating func advance(
    _ animal: Animal, time: Float, oxygen: Float, height: Float, yaw: Float,
    growth: Float = 1, ground: (V) -> Float
  ) {
    let dt = time - (lastTime ?? time)
    let distance = (animal.pos - lastPosition).length / animal.size
    let turn = atan2(sin(yaw - lastYaw), cos(yaw - lastYaw))
    let reset = lastTime == nil || dt < 0 || dt > 0.23 || distance > 1.8 || abs(turn) > 1.6
    self.oxygen = min(100, max(0, oxygen))
    let stress = 1 - self.oxygen / 100
    let drive = min(1, animal.vel.length / max(1, animal.dna.speed))
    let rate = 3.4 + 3.6 * drive + 4.7 * stress
    if reset {
      step = 0
      respiratoryPhase = time * rate
      strength = drive
    } else {
      respiratoryPhase += dt * rate
      strength += (drive - strength) * min(1, dt * 8)
    }
    respiratoryPhase.formTruncatingRemainder(dividingBy: 2 * .pi)
    inspiration = (0.5 + 0.5 * sin(respiratoryPhase)) * (0.57 + 0.22 * drive + 0.21 * stress)
    plates = adaptation == 3 ? growth : 0
    defer {
      lastTime = time
      lastPosition = animal.pos
      lastYaw = yaw
    }
    let stride: Float = role == .dart ? 1.11 : role == .warden ? 1.49 : 1.34
    let fraction = reset ? 0 : min(0.45, (distance + 0.72 * abs(turn)) / stride)
    let prior = step
    step = (step + fraction).truncatingRemainder(dividingBy: 1)
    guard adaptation >= 2 else { return }
    let c = cos(yaw), s = sin(yaw)
    for i in 0..<4 {
      let neutral = footpoint(i, position: animal.pos, yaw: yaw, size: animal.size)
      let old = footpoint(i, position: lastPosition, yaw: lastYaw, size: animal.size)
      let motion = (neutral - old) / max(0.001, dt)
      if reset { feet[i].reset(neutral) }
      let diagonal = i == 0 || i == 3
      let start = diagonal ? (prior < 0.5 && step >= 0.5) : (prior > step || prior == 0 && step > 0)
      let lift = feet[i].trace(neutral, drift: motion, size: animal.size, fraction: fraction,
                               dt: max(0, dt), trigger: start)
      let anchor = feet[i].current
      let local = (anchor - animal.pos) / animal.size
      let rise: Float = animal.action == .dash ? 0.31 : 0.18
      let floor = ground(anchor)
      let y = (floor - height) / animal.size + 0.111 + lift * rise
      let target = V3(c * local.x - s * local.y, y, s * local.x + c * local.y)
      var root = Self.socket(i)
      root.x += 0.052 * sin(2 * .pi * step) * strength * (i < 2 ? 1 : -1)
      root.y += 0.03 * inspiration
      legs[i].solve(root, target: target, side: i % 2 == 0 ? -1 : 1, front: i < 2)
      legs[i].landing = anchor
      legs[i].lift = lift
      // An ankle and its toe pads can lie on different sides of a pool lip.
      let side: Float = i % 2 == 0 ? -1 : 1
      var slope = V3.zero
      for digit in -1...1 {
        let tip = legs[i].toe(1, digit: digit, side: side, claw: false)
        let xz = V(c * tip.x + s * tip.z, c * tip.z - s * tip.x)
        slope[digit + 1] = (ground(animal.pos + xz * animal.size) - floor) / animal.size
      }
      legs[i].slope = slope
    }
  }

  func radius(_ tissue: Tissue) -> Float {
    if tissue.limb?.bone == .lung { return 0.83 + 0.56 * inspiration }
    if tissue.organ == .mantle { return 1 + 0.044 * inspiration }
    if tissue.organ == .iris || tissue.organ == .pupil { return 1.17 + 0.12 * plates }
    return 1
  }

  /// The continuous limb and all its toes share the same socket throughout
  /// budding. Original membranes fold clear of the legs while the tail trails.
  func shape(_ point: inout V3, tissue: Tissue, t: Float, growth: Float) {
    let side: Float = tissue.origin.x < 0 ? -1 : 1
    guard let tag = tissue.limb else {
      if adaptation < 2 && strength > 0.01 {
        let phase = step * (2 * .pi) - point.z * 2.85
        point.x += 0.13 * strength * sin(phase)
        point.y += 0.06 * strength * cos(phase)
        point.z += 0.048 * strength * sin(phase * 2)
      }
      switch tissue.organ {
      case .iris, .pupil:
        point.y += 0.023 + 0.015 * plates
        point.x += side * 0.012
      case .shell where abs(tissue.extent.x) > 0.9:
        // A wide aquatic shield hinges in over the shoulders on land.
        point.x += (tissue.origin.x - point.x) * (0.32 + 0.13 * plates)
        point.y += t * (0.24 + 0.15 * plates)
        point.z += 0.25 * t
      case .fin, .veil:
        point.y += t * (0.19 + 0.14 * plates)
        point.x += (tissue.origin.x - point.x) * (0.36 + 0.15 * plates)
      case .flagellum, .streamer:
        point.y -= 0.14 * t * t
      default: break
      }
      return
    }
    switch tag.bone {
    case .leg, .toe:
      let pose = legs[tag.slot]
      let p = tag.bone == .leg
        ? pose.leg(t)
        : pose.toe(t, digit: tag.digit, side: side, claw: role.strength >= 2)
      point = pose.hip + (p - pose.hip) * growth
    case .lung:
      point.x += side * 0.058 * inspiration * sin(.pi * t) * growth
      point.y += 0.063 * inspiration * growth
    case .rib:
      let arch = sin(.pi * t) * growth
      point.x += side * arch * (0.08 + 0.052 * inspiration)
      point.y += arch * (0.17 + 0.07 * inspiration)
    case .vertebra:
      point.y += 0.025 * inspiration
    case .crest:
      point.x += t * 0.055 * sin(2 * .pi * step + tissue.phase) * growth
    }
  }
}
