import Foundation

/// A mark is fixed to a flank and a longitudinal coordinate on the mantle.
/// It survives molts and healing but belongs only to the animal that was struck.
struct BattleScar: Codable, Equatable {
  let side: Float
  let t: Float
  var severity: Float

  var valid: Bool {
    abs(side) == 1 && (0.18...0.82).contains(t) && severity > 0 && severity <= 1
  }
}

struct Physiology: Codable, Equatable {
  var effort: Float = 0
  var digestion: Float = 0
  var leftLoss: Float = 0
  var rightLoss: Float = 0
  var scars: [BattleScar] = []

  static let scarLimit = 5
  static let transit: Float = 1.65

  func loss(side: Float) -> Float { side < 0 ? leftLoss : rightLoss }

  var valid: Bool {
    (0...1).contains(effort) && (0...1).contains(digestion)
      && (0...1).contains(leftLoss) && (0...1).contains(rightLoss)
      && scars.count <= Self.scarLimit && scars.allSatisfy(\.valid)
  }

  /// Keep the first distinct injuries. Repeated blows can widen a wound,
  /// but never delete an existing mark or grow an unbounded history.
  mutating func mark(_ hit: BattleScar) {
    if let i = scars.firstIndex(where: { $0.side == hit.side && abs($0.t - hit.t) < 0.065 }) {
      scars[i].severity = min(1, scars[i].severity + hit.severity * 0.35)
    } else if scars.count < Self.scarLimit {
      scars.append(hit)
    }
  }
}

extension Animal {
  /// Only intact portions of both arms count towards the extra contact radius.
  var workingTendrils: Float {
    let count = dna[.tendril]
    guard count > 0, let p = physiology else { return count }
    return count * (1 - 0.5 * (p.leftLoss + p.rightLoss))
  }

  mutating func ingest() {
    // Zero denotes an empty tract. A meal continues travelling through the gut
    // even if the bite or feed motion is superseded by a dash or a hit.
    if physiology == nil { physiology = Physiology() }
    physiology?.digestion = 0.001
  }

  mutating func registerImpact(_ damage: Float, source: V) {
    guard damage >= 5, source.length > 0.001 else { return }
    let dir = source.unit
    let x = cos(yaw) * dir.x - sin(yaw) * dir.y
    let z = sin(yaw) * dir.x + cos(yaw) * dir.y
    let flank: Float = x < 0 ? -1 : 1
    let t = min(0.82, max(0.18, 0.5 + 0.32 * z))
    var p = physiology ?? Physiology()
    p.mark(BattleScar(side: flank, t: t, severity: min(1, damage / 26)))
    if dna[.tendril] > 0 {
      // A rear blow is partly shielded by the trunk.
      let cut = damage / 30 * (1 - 0.7 * max(0, z))
      if flank < 0 { p.leftLoss = min(1, p.leftLoss + cut) }
      else { p.rightLoss = min(1, p.rightLoss + cut) }
    }
    physiology = p
  }

  mutating func metabolize(_ dt: Float) {
    guard hp > 0, dt > 0 else { return }
    var p = physiology ?? Physiology()
    let stress = max(0, 1 - energy / 35) * 0.38 + (action == .hit ? 0.35 : 0)
    let activity = boost > 0 ? 1 : min(1, vel.length / max(1, dna.speed) * 0.7 + stress)
    p.effort += (activity - p.effort) * min(1, dt * (activity > p.effort ? 6 : 1.35))
    if p.digestion > 0 {
      p.digestion += dt / Physiology.transit
      if p.digestion >= 1 { p.digestion = 0 }
    }
    if energy > 22 && (p.leftLoss > 0 || p.rightLoss > 0) {
      // Repair changes speed, not total energy per unit of rebuilt arm.
      let delta = dt * (0.055 + 0.112 * dna[.repair]) * dna.phenotype.regrow
      let left = min(p.leftLoss, delta)
      let right = min(p.rightLoss, delta)
      let cost = (left + right) * 4
      let fraction = cost > 0 ? min(1, (energy - 22) / cost) : 0
      p.leftLoss -= left * fraction
      p.rightLoss -= right * fraction
      energy = max(22, energy - cost * fraction)
    }
    physiology = p
  }
}
