import Foundation

/// Structural loss on the two halves of one organ, in the swimmer's own frame.
/// The destroyed socket persists through a molt. The genome is never rewritten.
struct Lesion: Codable, Equatable {
  var left: Float = 0
  var right: Float = 0
  var peak: Float { max(left, right) }
  var mean: Float { (left + right) * 0.5 }
  var valid: Bool { (0...1).contains(left) && (0...1).contains(right) }
  subscript(_ side: Float) -> Float {
    get { side < 0 ? left : right }
    set { if side < 0 { left = newValue } else { right = newValue } }
  }

  mutating func mend(_ progress: Float) {
    left = max(0, left - progress)
    right = max(0, right - progress)
  }
}

struct Trauma: Codable, Equatable {
  var jaw = Lesion()
  var eye = Lesion()
  var shell = Lesion()
  var charge = Lesion()
  var fever: Float = 0
  var respite: Float = 0
  var valid: Bool {
    eye.valid && jaw.valid && shell.valid && charge.valid
      && (0...5).contains(fever) && (0...8).contains(respite)
      && (fever == 0 || respite == 0)
  }

  var ailment: String? {
    if fever > 0 { return "Febbre di marea · Cerca semi" }
    let peak = max(eye.peak, jaw.peak, shell.peak, charge.peak)
    guard peak > 0.01 else { return nil }
    if peak == eye.peak { return "Occhio · Vista ridotta" }
    if peak == shell.peak { return "Breccia · Fianco scoperto" }
    if peak == jaw.peak { return "Mandibola · Morso debole" }
    return "Elettrociti · Scarica ridotta"
  }

  /// The green repair vesicles share their topology with violet generators.
  /// Only the latter should disappear when a bank is severed.
  func loss(_ tissue: Tissue, side: Float) -> Float {
    switch tissue.organ {
    case .mandible: return jaw[side]
    case .iris, .pupil, .sensory: return eye[side]
    case .electrocyte where tissue.pigment == 5: return charge[side]
    case .shell: return shell[side]
    default: return 0
    }
  }
}

extension Animal {
  var fever: Float { trauma?.fever ?? 0 }
  var needsSeed: Bool { (wounds?.poison ?? 0) > 0 || fever > 0 }
  var biteForce: Float { 1 - 0.7 * (trauma?.jaw.mean ?? 0) }
  var voltage: Float { dna[.volt] * conduction }
  var conduction: Float {
    let fraction = 1 - (trauma?.charge.mean ?? 0)
    return fraction < 0.2 ? 0 : fraction
  }
  var sightFactor: Float { 1 - 0.54 * (trauma?.eye.mean ?? 0) }

  /// No shell bonus through a breach. The opposite flank and resistance to the
  /// water column are unchanged. Apply this multiplier only to directional hits.
  func breach(_ source: V) -> Float {
    guard let armor = trauma?.shell, armor.peak > 0, source.length > 0.001 else { return 1 }
    let side = cos(yaw) * source.x - sin(yaw) * source.y
    return 1 + 0.38 * dna[.shell] * armor[side]
  }

  /// Head-on hits break a jaw, oblique blows an eye. Lateral attacks strip
  /// the carapace. A rear approach can disable the electrical attack.
  mutating func fracture(_ damage: Float, source: V) {
    guard damage >= 7, source.length > 0.001, dna.stage > 0 else { return }
    let d = source.unit
    let side = cos(yaw) * d.x - sin(yaw) * d.y
    let axial = sin(yaw) * d.x + cos(yaw) * d.y
    let loss = min(1, damage / (kind == .genesis ? 14 : 11))
    var state = trauma ?? Trauma()
    if axial < -0.91 {
      state.jaw[side] = min(1, state.jaw[side] + loss)
    } else if axial < -0.42 {
      state.eye[side] = min(1, state.eye[side] + loss)
    } else if axial > 0.45 && dna[.volt] > 0 {
      state.charge[side] = min(1, state.charge[side] + loss)
    } else if dna[.shell] > 0 {
      state.shell[side] = min(1, state.shell[side] + loss)
    } else {
      return
    }
    trauma = state
    if voltage == 0 { discharge = nil }
  }

  mutating func mendTrauma(_ dt: Float) {
    guard hp > 0, var s = trauma else { return }
    s.respite = max(0, s.respite - dt)
    if s.fever > 0 {
      energy = max(0, energy - min(dt, s.fever) * 2.4)
      s.fever = max(0, s.fever - dt)
      if s.fever == 0 { s.respite = 8 }
    }
    if energy > 22 {
      let progress = dt * (0.08 + 0.1 * dna[.repair])
      s.eye.mend(progress)
      s.jaw.mend(progress)
      s.shell.mend(progress)
      s.charge.mend(progress)
    }
    trauma = s == Trauma() ? nil : s
  }

  mutating func cleanse() {
    guard needsSeed else { return }
    wounds?.poison = 0
    if trauma == nil { trauma = Trauma() }
    trauma?.fever = 0
    trauma?.respite = 8
  }

  mutating func catchFever(_ duration: Float) {
    guard hp > 0, kind != .siphon, fever <= 0, (trauma?.respite ?? 0) <= 0 else { return }
    if trauma == nil { trauma = Trauma() }
    trauma?.fever = duration
  }
}

extension World {
  /// Only the initial five-second aura can pass to a neighbour. Echoes last
  /// at most 2.5 seconds and cannot chain, regardless of iteration order.
  mutating func shareFever() {
    let protect = sheltered
    for i in animals.indices where animals[i].fever > 2.5 && animals[i].hp > 0 {
      let a = animals[i]
      for j in animals.indices where j != i && !(j == 0 && protect) {
        let b = animals[j]
        if (b.pos - a.pos).length < (a.size + b.size) * 1.1 {
          animals[j].catchFever(2.5)
        }
      }
    }
  }

  /// Only successful attacks count. Immunity blocks all attached effects.
  mutating func onContact(_ i: Int, _ j: Int, offset: V, charge: Float) {
    let a = animals[i]
    guard i > 0, animals[j].hp > 0 else { return }
    if a.kind == .siphon && a.voltage > 0 { animals[j].catchFever(5) }
    guard offset.length < a.physicalRange(charge) + animals[j].size * 0.65 else { return }
    if a.kind == .warden && (animals[j].trauma?.respite ?? 0) <= 0 {
      var w = animals[j].wounds ?? Wounds()
      w.poison = max(2.4, w.poison)
      animals[j].wounds = w
    }
    if j == 0, predatorGrip == nil, a.workingTendrils >= 0.16, offset.length < 3 * a.size {
      let behind = sin(a.yaw) * offset.x + cos(a.yaw) * offset.y > 0
      predatorGrip = GripLock(index: i, behind: behind)
      var wounds = player.wounds ?? Wounds()
      wounds.tether = Self.gripTime
      animals[0].wounds = wounds
    }
  }
}
