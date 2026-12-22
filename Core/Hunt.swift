import Foundation

/// A stalker coils, then crosses up to 2.64 units on a fixed line.
/// Only animals still in front of the mouth at impact can be clasped.
struct Ambush: Codable, Equatable {
  static let duration: Float = 0.76
  static let rush: Float = 0.22
  static let speed: Float = 12
  let axis: V
  var left: Float = duration
  var progress: Float { 1 - left / Self.duration }
  var valid: Bool { abs(axis.length - 1) < 0.001 && left > 0 && left <= Self.duration }

  static func covers(_ offset: V, axis: V) -> Bool {
    let along = (offset * axis).sum()
    return along > 0 && (offset - along * axis).length < 0.72
  }

  func reach(_ hunter: Animal, _ prey: Animal) -> Float {
    min(left, Self.rush) * Self.speed + hunter.reachAgainst(prey)
  }
}

extension World {
  static let gripTime: Float = 0.78
  static let focusSpan: Float = 0.21
  var combatScale: Float { !dead && (focusLeft ?? 0) > 0 ? 0.4 : 1 }
  var biteAxis: V { lockedAim ?? player.attackAxis }
  static func cone(_ charge: Float) -> Float { 0.48 + 0.30 * charge }

  /// A charged bite favours the bearing the player actually lined up.
  /// A tap still snaps to the nearest victim, including behind the head.
  func prioritize(
    _ targets: inout [(id: Int, distance: Float)], from origin: V, aim: V, charge: Float
  ) {
    func score(_ target: (id: Int, distance: Float)) -> Float {
      guard charge > 0 else { return target.distance }
      let direction = (animals[target.id].pos - origin).unit
      return target.distance + (1 - (direction * aim).sum()) * 4 * charge
    }
    targets.sort { score($0) < score($1) }
  }

  mutating func huntTimers(_ dt: Float) {
    if let left = focusLeft { focusLeft = left > dt ? left - dt : nil }
    if tick % 10 == 0 { shareFever() }
    if let lock = predatorGrip, !tension(lock.index, 0, dt) { releaseGrip() }
    if let lock = heldPrey, !tension(0, lock.index, dt) {
      if animals.indices.contains(lock.index) { animals[lock.index].wounds?.tether = 0 }
      heldPrey = nil
    }
  }

  /// A damped, tension-only spring. Equal impulses exchange momentum
  /// between both bodies. The mantle solver still owns hard contact.
  private mutating func tension(_ i: Int, _ j: Int, _ dt: Float) -> Bool {
    guard animals.indices.contains(i), animals.indices.contains(j) else { return false }
    let a = animals[i], b = animals[j]
    let delta = b.pos - a.pos
    let d = delta.length
    guard a.hp > 0, b.hp > 0, a.workingTendrils >= 0.16, d < 3 * a.size,
      (a.wounds?.stun ?? 0) <= 0, (b.wounds?.tether ?? 0) > 0 else { return false }
    let axis = delta.unit
    let extensionLength = max(0, d - a.mantleSupport(axis) - b.mantleSupport(axis) - 0.09)
    if extensionLength > 0 {
      let speed = ((b.vel - a.vel) * axis).sum()
      let force = min(24, max(0, 29 * extensionLength + 3.8 * speed))
      let impulse = axis * force * dt
      animals[i].vel += impulse / (a.size * a.size)
      animals[j].vel -= impulse / (b.size * b.size)
    }
    return true
  }

  mutating func releaseGrip() {
    guard predatorGrip != nil else { return }
    predatorGrip = nil
    animals[0].wounds?.tether = 0
  }

  func grasp(by i: Int, at time: Float) -> Grasp? {
    if i == 0 { return grasp(at: time) }
    guard !dead, let lock = predatorGrip, lock.index == i, animals.indices.contains(i),
      animals[i].hp > 0, let left = player.wounds?.tether, left > 0 else { return nil }
    let h = bodyY(0, at: time) - bodyY(i, at: time)
    let g = Grasp(
      index: 0, hunter: animals[i], prey: player, height: h,
      remaining: left * 0.28 / Self.gripTime, behind: lock.behind)
    return g.weight > 0 ? g : nil
  }

  var springing: Int? {
    guard !dead else { return nil }
    var selected: Int?
    var soonest = Float.infinity
    for i in animals.indices.dropFirst() {
      let a = animals[i]
      guard let lunge = a.ambush, lunge.left < soonest, a.hp > 0,
        !player.concealed(from: a) else { continue }
      let delta = player.pos - a.pos
      let along = (delta * lunge.axis).sum()
      if along < lunge.reach(a, player) && Ambush.covers(delta, axis: lunge.axis) {
        selected = i
        soonest = lunge.left
      }
    }
    return selected
  }

  /// Called only when a dash was actually paid for. Real-time display and
  /// pose clocks slow together. The simulation always ticks in 1/60 s.
  mutating func evade(_ move: V) {
    releaseGrip()
    guard move.length > 0.25 else { return }
    func lateral(_ axis: V, _ left: Float) -> Bool {
      left <= 0.15 && abs((move.unit * axis).sum()) <= 0.55
    }
    var perfect = false
    if let i = incoming, let pulse = animals[i].discharge {
      perfect = lateral(pulse.axis, pulse.left)
    }
    if let i = springing, let pounce = animals[i].ambush {
      perfect = perfect || lateral(pounce.axis, pounce.left)
    }
    guard perfect else { return }
    focusLeft = Self.focusSpan
    animals[0].immunity = max(player.immunity, Self.focusSpan)
    animals[0].cooldown = min(0, player.cooldown)
  }

  mutating func stageAmbush(_ i: Int, _ dt: Float) -> Bool {
    let a = animals[i]
    guard a.kind == .stalker else { return false }
    if var strike = a.ambush {
      guard a.action != .escape, (a.wounds?.stun ?? 0) <= 0, !sheltered, !dead else {
        animals[i].ambush = nil
        animals[i].cooldown = max(0.65, a.cooldown)
        return true
      }
      strike.left -= dt
      if strike.left > 0 {
        animals[i].ambush = strike
      } else {
        animals[i].ambush = nil
        attack(i, sector: Discharge(axis: strike.axis))
        animals[i].cooldown = 1.65
        if animals[i].hp > 0 {
          animals[i].vel *= 0.21
          if animals[i].action != .hit { animals[i].play(.bite, 0.34) }
        }
      }
      return true
    }
    guard (tick + i) % 6 == 0, a.cooldown <= 0, a.action != .escape,
      !dead, !sheltered, (a.wounds?.stun ?? 0) <= 0, (onLand || a.rank >= player.rank),
      !player.concealed(from: a) else { return false }
    let delta = player.pos - a.pos
    let d = delta.length
    guard d > 3.45 && d < min(4.35, pelagicSight(for: a)),
      (a.intent * delta.unit).sum() > 0.78, attackTargets(i, charge: 0).isEmpty
    else { return false }
    animals[i].ambush = Ambush(axis: delta.unit)
    animals[i].vel = .zero
    return true
  }
}

extension Animal {
  /// Use remaining time to avoid frame-rate-dependent overshoot at both
  /// ends of the launch. The fixed bearing supersedes ordinary pursuit.
  mutating func commitAmbush(_ strike: Ambush, _ dt: Float) {
    let burst = max(0, min(Ambush.rush, strike.left) - max(0, strike.left - dt))
    let heading = atan2(-strike.axis.x, -strike.axis.y)
    yaw += atan2(sin(heading - yaw), cos(heading - yaw)) * min(1, dt * 13)
    vel = strike.axis * (Ambush.speed * burst / max(dt, 0.00001))
    if burst > 0 && action != .dash { play(.dash, Ambush.rush) }
  }
}
