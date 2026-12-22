import Foundation

/// A cached, derived profile. A new copy is built only when the genome changes.
/// The default exactly preserves base combat, movement and nutrient rules.
struct Phenotype: Equatable {
  static let neutral = Phenotype()
  var speed: Float = 0
  var agility: Float = 0
  var turn: Float = 9
  var power: Float = 0
  var armor: Float = 1
  var pressure: Float = 0
  var safeHeat: Float = 1
  var titanDamage: Float = 1
  var poisonDamage: Float = 1
  var emergencyShell: Float = 1
  var recoil: Float = 1
  var dashCost: Float = 0
  var dashSpan: Float = 0
  var dashDelay: Float = 1.2
  var dashSafety: Float = 0.16
  var dashSpeed: Float = 2.45
  var dashBlind = false
  var dashLure = false
  var energy: Float = 0
  var seedPower: Float = 18
  var seedHealth: Float = 0
  var harvest: Float = 0
  var pullRadius: Float = 0
  var pullSpeed: Float = 0
  var heal: Float = 0
  var emergencyHeal: Float = 0
  var regrow: Float = 1
  var sight: Float = 0
  var clarity: Float = 0
  var warning: Float = 0.42
  var disguise: Float = 0
  var stealth: Float = 0
  var ambush: Float = 0
  var attraction: Float = -3
  var tether: Float = 0.28
  var crush: Float = 0
  var armSpan: Float = 0.68
  var counter: Float = 1
  var recoilSpike: Float = 2
  var toxic = false
  var lunge: Float = 0.94
  var impact: Float = 0
  var chargeTime: Float = 0.82
  var biteCost: Float = 0
  var cooldown: Float = 0.47
  var discharge: Float = 0
  var sparkRange: Float = 0
  var arcRange: Float = 2.8
  var arcGate: Float = 0.8
  var arcPower: Float = 0
  var stun: Float = 0.24

  mutating func adopt(_ trait: Trait) {
    switch trait {
    case .foil:
      speed += 0.55
      agility -= 0.5
    case .keel:
      dashCost -= 4
      armor *= 1.05
    case .afterburner:
      dashSpan += 0.18
      dashDelay += 0.3
    case .fan:
      agility += 1.5
      speed -= 0.18
    case .rudder:
      turn = 13
      dashSpan -= 0.04
    case .slipstream:
      dashDelay -= 0.36
      dashCost += 3
    case .sucker:
      attraction = -4.2
      speed -= 0.12
    case .ligature:
      tether += 0.34
      biteCost += 1
    case .maw:
      crush = 7
      agility -= 0.5
    case .lash:
      armSpan += 0.28
      power -= 2
    case .silk:
      harvest += 0.3
      speed -= 0.12
    case .net:
      pullRadius += 2.1
      pullSpeed += 1.6
      energy += 0.14
    case .quill:
      counter *= 1.25
      agility -= 0.45
    case .barb:
      recoilSpike = 4.5
      power -= 1
    case .venom:
      toxic = true
      energy += 0.1
    case .caltrop:
      lunge += 0.35
      speed -= 0.15
    case .splinter:
      power += 3
      armor *= 1.05
    case .lance:
      impact = 9
      biteCost += 2
    case .plating:
      armor *= 0.88
      speed -= 0.2
    case .rivet:
      recoil = 0.6
      agility -= 0.45
    case .vault:
      emergencyShell = 0.76
      dashCost += 3
    case .chamber:
      pressure = 20
      power -= 1
    case .scale:
      safeHeat = 0.45
      dashCost += 2
    case .prism:
      titanDamage = 0.7
      speed -= 0.18
    case .capacitor:
      discharge += 4
      biteCost += 2
    case .relay:
      arcRange += 1.2
      power -= 1
    case .storm:
      arcGate = 0.55
      arcPower += 7
      cooldown += 0.1
    case .coil:
      biteCost -= 3
      discharge -= 2
    case .spark:
      cooldown -= 0.08
      power -= 1
    case .corona:
      sparkRange = 0.58
      energy += 0.13
    case .diffuser:
      disguise += 0.52
      power -= 1
    case .shadow:
      stealth = 0.28
      energy += 0.1
    case .eclipse:
      ambush = 8
      speed -= 0.2
    case .decoy:
      dashSafety += 0.09
      dashCost += 2
    case .mirage:
      dashBlind = true
      dashDelay += 0.12
    case .wisp:
      dashLure = true
      dashCost += 4
    case .lens:
      sight += 1.25
      energy += 0.08
    case .beacon:
      sight += 1.8
      disguise -= 0.19
    case .spectrum:
      clarity = 0.27
      biteCost += 1
    case .scent:
      harvest += 0.25
      power -= 1
    case .radar:
      warning = 0.9
      dashCost += 1
    case .reflex:
      chargeTime = 0.56
      energy += 0.14
    case .suture: heal += 0.8
    case .graft:
      regrow = 1.7
      agility -= 0.4
    case .renewal: emergencyHeal = 2
    case .pouch:
      seedPower += 5
      speed -= 0.13
    case .filter:
      poisonDamage = 0.5
      power -= 1
    case .symbiont:
      seedHealth = 4
      energy += 0.12
    }
  }

  mutating func fuse(_ synthesis: Synthesis) {
    switch synthesis {
    case .whip: stun += 0.15
    case .guardPlate: counter *= 1.35
    case .phantom: stealth += 0.60
    case .forager:
      pullRadius = pullRadius == 0 ? 1.9 : pullRadius + 0.55
      pullSpeed += 1.4
    case .turbine: dashSpeed += 0.6
    }
  }
}

extension Animal {
  func modifyDamage(_ damage: Float, cause: Defeat?) -> Float {
    guard let effects = dna.genome?.effects else { return damage }
    let base = hp < 35 ? damage * effects.emergencyShell : damage
    switch cause {
    case .titan?: return base * effects.titanDamage
    case .vent?: return base * effects.safeHeat
    case .poison?: return base * effects.poisonDamage
    default: return base
    }
  }

  var cloaked: Bool {
    guard let p = dna.genome?.effects else { return false }
    if boost > 0 { return p.dashBlind }
    return intent.length < p.stealth && cooldown < -0.5 && energy > 15
  }

  var healingBonus: Float {
    guard let p = dna.genome?.effects else { return 0 }
    return p.heal + (hp < 35 ? p.emergencyHeal : 0)
  }

  func bonusImpact(_ target: Animal, charge: Float) -> Float {
    guard let p = dna.genome?.effects else { return 0 }
    let crush: Float = (target.wounds?.tether ?? 0) > 0 ? p.crush : 0
    // cooldown and intent come from the pre-attack snapshot, before reveal.
    return crush + charge * p.impact + (concealed(from: target) ? p.ambush : 0)
  }
}

extension World {
  /// Only real food can move. A net also functions when no arms were fused.
  /// A foraging pair loses its extra pull in proportion to arm damage.
  var gatheringIndex: Int? {
    guard let p = player.dna.genome?.effects, p.pullRadius > 0, !dead else { return nil }
    var radius = p.pullRadius
    var best: Int?
    for index in food.indices {
      let d = (food[index] - player.pos).length
      if d < radius {
        best = index
        radius = d
      }
    }
    return best
  }

  mutating func drawFood(_ dt: Float) {
    guard let index = gatheringIndex else { return }
    let p = player.dna.phenotype
    let intact = player.workingTendrils / max(1, player.dna[.tendril])
    let distance = min((player.pos - food[index]).length, p.pullSpeed * dt * intact)
    food[index] += (player.pos - food[index]).unit * distance
  }

  /// Express a nearby nutrient in the hunter's local frame, preserving arm reach.
  var gatheringTarget: V3? {
    guard player.dna.syntheses.contains(.forager), let index = gatheringIndex else { return nil }
    let d = ((food[index] - player.pos) / player.size).limited(1.75)
    let s = sin(player.yaw)
    let c = cos(player.yaw)
    return [c * d.x - s * d.y, 0, s * d.x + c * d.y]
  }
}
