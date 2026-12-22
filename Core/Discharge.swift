import Foundation

/// A locked bearing. After the signal appears the predator cannot steer the strike.
/// Its centre still drifts with momentum and the local current.
struct Discharge: Codable, Equatable {
  static let duration: Float = 0.55
  static let cosine: Float = 0.99
  let axis: V
  var left: Float = duration

  var progress: Float { 1 - max(0, left) / Self.duration }
  var valid: Bool {
    abs(axis.length - 1) < 0.001 && left > 0 && left <= Self.duration
  }
  func covers(_ offset: V) -> Bool {
    offset.length < 0.001 || (offset.unit * axis).sum() >= Self.cosine
  }
}

extension Animal {
  func reachAgainst(_ target: Animal, charge: Float = 0) -> Float {
    physicalRange(charge) + voltage * 0.81 + dna.phenotype.sparkRange * conduction + target.size * 0.65
  }
}

extension World {
  /// Start decisions stay staggered at 10 Hz. A pending attack updates every simulation step.
  mutating func predate(_ index: Int, dt: Float) {
    let a = animals[index]
    if stageAmbush(index, dt) { return }
    if var pending = a.discharge {
      if a.action == .escape || (a.wounds?.stun ?? 0) > 0 {
        animals[index].discharge = nil
        animals[index].cooldown = max(a.cooldown, 0.5)
        return
      }
      pending.left -= dt
      if pending.left > 0.00001 {
        animals[index].discharge = pending
        return
      }
      animals[index].discharge = nil
      attack(index, sector: pending)
      // A missed strike still commits momentum and costs a full recovery.
      animals[index].cooldown = 1.4
      if animals[index].hp > 0 {
        animals[index].vel += pending.axis * 2
        if animals[index].action != .hit { animals[index].play(.bite, 0.34) }
      }
      return
    }
    guard (tick + index) % 6 == 0, a.action != .escape, a.cooldown <= 0,
      (a.wounds?.stun ?? 0) == 0
    else { return }
    guard a.kind == .frenzy && a.voltage > 0 else {
      attack(index)
      return
    }
    guard let first = attackTargets(index, charge: 0).first else { return }
    let delta = animals[first.id].pos - a.pos
    let axis = delta.length < 0.001 ? V(-sin(a.yaw), -cos(a.yaw)) : delta.unit
    animals[index].discharge = Discharge(axis: axis)
  }

  /// Only telegraph nearby pulses. Select the most imminent one for the HUD.
  var incoming: Int? {
    guard !dead else { return nil }
    var selected: Int?
    var soonest = Float.infinity
    for i in animals.indices.dropFirst() {
      let a = animals[i]
      guard a.hp > 0, let pending = a.discharge, pending.left < soonest, !player.concealed(from: a)
      else { continue }
      let offset = player.pos - a.pos
      if pending.covers(offset) && offset.length < a.reachAgainst(player) {
        selected = i
        soonest = pending.left
      }
    }
    return selected
  }
}
