import Foundation

enum FinPath: String, Codable, CaseIterable {
  case jet = "Getto"
  case sail = "Vela"
}

struct Wounds: Codable {
  var fin: Float = 0
  var finSide: Float?
  var poison: Float = 0
  var stun: Float = 0
  var tether: Float = 0
}

extension Animal {
  // Slow fin strokes and a quiet jaw make a fully specialized veil effective at close range.
  var silentDrift: Bool {
    kind == .genesis && dna[.veil] == 2 && dna[.antenna] == 2
      && intent.length < 0.45 && boost <= 0 && cooldown < -0.5 && energy > 15
  }
  func concealed(from observer: Animal) -> Bool {
    (silentDrift || cloaked) && (pos - observer.pos).length > (size + observer.size) * 0.82
  }
  var attackAxis: V { intent.length > 0.1 ? intent.unit : V(-sin(yaw), -cos(yaw)) }
  func physicalRange(_ charge: Float) -> Float {
    size + 0.45 + workingTendrils * dna.phenotype.armSpan + charge * dna.phenotype.lunge
  }
  var injury: Float { wounds?.fin ?? 0 }
}

extension DNA {
  func pair(_ g: Gene, _ h: Gene) -> Bool { self[g] > 0 && self[h] > 0 }

  var synergies: [String] {
    var names: [String] = []
    if pair(.volt, .tendril) { names.append("Presa paralizzante") }
    if pair(.shell, .thorn) { names.append("Corazza reattiva") }
    if pair(.antenna, .veil) { names.append("Agguato fantasma") }
    if pair(.repair, .shell) { names.append("Armatura vivente") }
    if pair(.fin, .volt) { names.append("Scatto bioelettrico") }
    if pair(.thorn, .tendril) { names.append("Uncini velenosi") }
    if pair(.volt, .veil) { names.append("Esca fotonica") }
    if self[.veil] == 2 && self[.antenna] == 2 { names.append("Deriva silenziosa") }
    return names
  }
}

extension World {
  var chargeLevel: Float { storedCharge ?? 0 }
  var canSlip: Bool {
    player.rest <= 0 && player.energy >= 14 + 3 * player.dna[.fin] + player.dna.phenotype.dashCost
  }
  var discoveries: [Species] { seen ?? [] }
  // Old saves lack temporal order. Never fabricate a timeline for those upgrades.
  var history: [Gene] { mutations ?? [] }
  mutating func cancelCharge() {
    storedCharge = nil
    lockedAim = nil
  }

  mutating func prepareCombat(_ input: Input, _ dt: Float, _ sounds: inout [Sound]) {
    if input.charge {
      if input.move.length > 0.1 { lockedAim = input.move.unit }
      else if lockedAim == nil { lockedAim = player.attackAxis }
      storedCharge = min(1, chargeLevel + dt / player.dna.phenotype.chargeTime)
      animals[0].intent *= 0.58
    } else if chargeLevel > 0 {
      let amount = chargeLevel
      if input.move.length > 0.1 { lockedAim = input.move.unit }
      defer { cancelCharge() }
      if player.cooldown <= 0 && player.energy >= attackCost(amount)
        && (player.wounds?.stun ?? 0) <= 0 {
        attack(0, charge: amount)
        sounds.append(.bite)
      }
    } else if input.attack && player.cooldown <= 0 {
      attack(0)
      if player.cooldown > 0 { sounds.append(.bite) }
    }
  }

  func attackCost(_ power: Float) -> Float { 3 + player.voltage * 6 + 8 * power + player.dna.phenotype.biteCost }

  mutating func recover(_ i: Int, _ dt: Float) {
    animals[i].metabolize(dt)
    animals[i].mendTrauma(dt)
    guard var state = animals[i].wounds, animals[i].hp > 0 else { return }
    let a = animals[i]
    if state.poison > 0 { hurt(i, 3 * min(dt, state.poison), .zero, cause: .poison) }
    state.poison = max(0, state.poison - dt)
    state.tether = max(0, state.tether - dt)
    state.stun = max(0, state.stun - dt)
    if a.energy > 15 {
      state.fin = max(0, state.fin - dt * (0.035 + a.dna[.repair] * 0.095) * a.dna.phenotype.regrow)
    }
    animals[i].wounds = state
  }

  mutating func swim(_ i: Int, _ dt: Float, _ flow: V) {
    let a = animals[i]
    var thrust = a.discharge.map { $0.axis * 0.12 } ?? a.intent
    if !onLand && a.dna[.fin] == 2 {
      if a.dna.finPath == .sail {
        animals[i].vel += (a.intent * a.dna.speed - a.vel) * min(1, dt * 6)
      } else if a.boost > 0 {
        thrust *= 1.35
      }
    }
    if a.injury > 0 {
      thrust *= 1 - 0.43 * a.injury
      thrust += V(-thrust.y, thrust.x) * (a.injury * -0.52 * (a.wounds?.finSide ?? -1))
    }
    if let wounds = a.wounds {
      if wounds.tether > 0 { thrust *= 0.2 }
      if wounds.stun > 0 { thrust = .zero }
    }
    animals[i].intent = thrust
    animals[i].advance(dt, flow)
    if i == 0, let axis = lockedAim {
      let delta = atan2(-axis.x, -axis.y) - animals[i].yaw
      animals[i].yaw += atan2(sin(delta), cos(delta)) * min(1, dt * 13)
    }
    animals[i].intent = a.intent
  }

  func attackTargets(_ i: Int, charge: Float, sector: Discharge? = nil) -> [(
    id: Int, distance: Float
  )] {
    let a = animals[i]
    let aim = i == 0 && charge > 0 ? biteAxis : a.attackAxis
    if i == 0 && a.voltage == 0 && abyss?.giant?.accepts(a, charge: charge, aim: aim) == true {
      return []
    }
    var candidates = [(id: Int, distance: Float)]()
    for j in animals.indices where j != i && animals[j].hp > 0 {
      let b = animals[j]
      let d = b.pos - a.pos
      if d.length >= a.reachAgainst(b, charge: charge) { continue }
      if let sector {
        if a.kind == .stalker {
          if !Ambush.covers(d, axis: sector.axis) { continue }
        } else if !sector.covers(d) { continue }
      }
      if charge > 0 && d.length > 0.01 && (d.unit * aim).sum() < Self.cone(charge) { continue }
      if i != 0 && shelteredInAmber(b) { continue }
      if b.concealed(from: a) { continue }
      let territorial = onLand && j == 0 && (a.kind == .warden || a.kind == .stalker)
      if i != 0 && !territorial && (a.rank < 2 || a.rank < b.rank || (j != 0 && a.rank == b.rank)) {
        continue
      }
      candidates.append((j, d.length))
    }
    prioritize(&candidates, from: a.pos, aim: aim, charge: charge)
    return candidates
  }

  mutating func attack(_ i: Int, charge: Float = 0, sector: Discharge? = nil) {
    let a = animals[i]
    guard a.hp > 0, a.cooldown <= 0, (a.wounds?.stun ?? 0) == 0 else { return }
    let volt = a.voltage
    let traits = a.dna.phenotype
    if i == 0 {
      let cost = attackCost(charge)
      guard a.energy >= cost else { return }
      animals[0].energy -= cost
    }
    let aim = i == 0 && charge > 0 ? biteAxis : a.attackAxis
    let candidates = attackTargets(i, charge: charge, sector: sector)
    if candidates.isEmpty && i != 0 { return }
    animals[i].cooldown = i == 0 ? traits.cooldown + charge * 0.36 : 1.4
    animals[i].play(.bite, 0.34)
    if charge > 0 { animals[i].vel += aim * (charge * 5) }
    if i == 0 && strikeTitan(a, charge: charge, aim: aim) && volt == 0 { return }
    var struck = Set<Int>()
    for candidate in candidates {
      let j = candidate.id
      guard animals[j].hp > 0 else { continue }
      let b = animals[j]
      let d = b.pos - a.pos
      var power = i == 0 ? a.dna.power : Float(3 + a.rank * 2)
      if i == 0 && a.dna.pair(.veil, .antenna) && !threats { power *= 1.35 }
      power *= a.biteForce
      witnessAttack(j, by: i, charge: charge)
      let canGrip = a.workingTendrils >= 0.16
      let direction = d.length > 0.001 ? d.unit : aim
      let impulse: Float = canGrip ? traits.attraction : 3
      let blast = (volt * 5 + traits.discharge * a.conduction) * b.shockFactor
      let strike = power * (1 + charge * 1.1) + blast + a.bonusImpact(b, charge: charge)
      hurt(
        j, strike, direction * impulse,
        cause: .attack(a.kind), contact: -direction)
      if animals[j].hp < b.hp {
        onContact(i, j, offset: d, charge: charge)
        if i == 0 {
          let edge = a.physicalRange(charge) + b.size * 0.65
          if canGrip && d.length < edge && d.length >= edge - a.workingTendrils * traits.armSpan {
            practice(.tendril)
          }
          if volt > 0 && !struck.isEmpty { practice(.volt) }
        }
        struck.insert(j)
      }
      if animals[j].hp <= 0 {
        if i == 0 {
          mass += 2 + b.rank
          kills += 1
        }
        animals[i].ingest()
        animals[i].energy = min(100, animals[i].energy + 9)
      } else if i == 0 && canGrip && d.length < a.physicalRange(charge) + b.size * 0.65
      {
        var wounds = animals[j].wounds ?? Wounds()
        if heldPrey == nil && d.length <= a.size * 3 {
          heldPrey = GripLock(index: j, behind: sin(a.yaw) * d.x + cos(a.yaw) * d.y > 0)
        }
        wounds.tether = traits.tether
        if volt > 0 { wounds.stun = traits.stun * b.shockFactor }
        if a.dna[.thorn] > 0 { wounds.poison = 1.8 }
        animals[j].wounds = wounds
      }
      if b.counters(a, charge: charge) {
        let multiplier: Float = b.dna[.shell] > 0 && b.hp < 50 ? 1.45 : 1
        let defense = b.dna.phenotype
        let reflected: Float = 6 * b.dna[.thorn] * multiplier * defense.counter
        let prior = animals[i].hp
        hurt(i, reflected, -direction * defense.recoilSpike, cause: .counter(b.kind))
        if j == 0 && animals[i].hp < prior { practice(.thorn) }
        if defense.toxic && animals[i].hp > 0 && animals[i].hp < a.hp {
          var wound = animals[i].wounds ?? Wounds()
          wound.poison = max(2, wound.poison)
          animals[i].wounds = wound
        }
        if animals[i].hp <= 0 { return }
      }
      if volt == 0 { break }
    }
    // A sufficiently charged discharge jumps once beyond the immediate cone.
    if i == 0 && charge >= traits.arcGate && volt > 0, let source = candidates.first?.id {
      let p = animals[source].pos
      if let j = animals.indices.filter({ $0 != i && animals[$0].hp > 0 && !struck.contains($0) })
        .min(by: { (animals[$0].pos - p).length < (animals[$1].pos - p).length }),
        (animals[j].pos - p).length < traits.arcRange
      {
        witnessAttack(j, by: 0)
        let prior = animals[j].hp
        hurt(j, (volt * 12 + traits.arcPower * a.conduction) * animals[j].shockFactor, (animals[j].pos - p).unit,
          cause: .attack(.genesis))
        if !struck.isEmpty && animals[j].hp < prior { practice(.volt) }
        if animals[j].hp <= 0 {
          kills += 1
          animals[0].ingest()
          mass += 2 + animals[j].rank
        }
      }
    }
  }
}
