import Foundation

extension World {
  /// One deterministic tick on land. The ocean, its inhabitants, the egg timer and
  /// all ocean-specific event triggers remain suspended until the next crossing.
  mutating func walkShore(_ input: Input, _ dt: Float) -> [Sound] {
    guard !dead else {
      animals[0].remaining = max(0, player.remaining - dt)
      return []
    }
    guard var land = shore else { return [] }
    if land.molting && player.transforming {
      // App display frames advance the cinematic, headless runs use this path.
      animals[0].remaining = max(0, player.remaining - dt)
      if player.remaining == 0 {
        animals[0].play(.idle, 0.1)
        shore?.molting = false
      }
      return []
    }
    land.molting = false
    land.elapsed += dt
    tick += 1
    clock += dt
    let before = player
    let previousKills = kills
    var events = [Sound]()
    for i in animals.indices where animals[i].hp > 0 { recover(i, dt) }
    huntTimers(dt)
    if !dead {
      animals[0].intent = input.move.limited(1)
      let dashPrice = 14 + before.dna[.fin] * 3 + before.dna.phenotype.dashCost
      if input.dash && player.rest <= 0 && player.energy >= dashPrice {
        evade(input.move)
        let traits = player.dna.phenotype
        animals[0].energy -= dashPrice
        animals[0].boost = (land.adaptation >= 2 ? 0.35 : 0.25) + traits.dashSpan
        animals[0].immunity = max(player.immunity, traits.dashSafety)
        animals[0].rest = traits.dashDelay * (trophies.contains(.ancient) ? 0.68 : 1)
        animals[0].play(.dash, 0.36)
        events.append(.dash)
      }
      prepareCombat(input, dt, &events)
      land.hunts += kills - previousKills
      if !dead && kills > previousKills && trophies.contains(.devourer) {
        animals[0].hp = min(100, player.hp + 8)
      }
    }
    if !dead { drawFood(dt) }
    var nearby = false
    for i in animals.indices {
      if animals[i].hp <= 0 {
        if i != 0 { regrowResident(i, dt) }
        continue
      }
      if i > 0 && (tick + i) % 8 == 0 { trackLand(i) }
      let direction = animals[i].intent
      if i == 0 {
        let breath: Float = land.oxygen > 0 ? 1 : 0.72
        animals[0].intent *= land.stride * breath
      }
      swim(i, dt, .zero)
      animals[i].intent = direction
      let a = animals[i]
      if i > 0, a.rank >= 2 {
        if (a.pos - player.pos).length < 5 { nearby = true }
        predate(i, dt: dt)
      }
      if i == 0 || (a.rank <= 1 && (tick + i) % 15 == 0) {
        forage(i, &land, &events)
      }
    }
    if !dead {
      separateMantles(protectingLarva: false)
      breathe(&land, dt, &events)
    }
    resolveSanctuary(&land, dt, &events)
    if land.settled && !dead {
      if land.clutch == nil { land.clutch = Clutch() }
      land.clutch?.update(player, tick: tick, dt: dt, sounds: &events)
    }
    if nearby && !threats { events.append(.danger) }
    threats = nearby
    if dead || (player.hp < before.hp && (before.hp - player.hp > 1 || tick % 45 == 0)) {
      events.append(.hit)
    }
    if tick % 480 == 0 { events.append(.tide) }
    shore = land
    return events
  }

  private mutating func breathe(_ land: inout Shore, _ dt: Float, _ sounds: inout [Sound]) {
    let a = player
    let p = a.dna.phenotype
    let acid = Shore.acid(at: a.pos)
    let old = land.oxygen
    if let pool = Shore.pool(at: a.pos) {
      let count = land.visited.count
      if land.clutch?.pools.contains(pool) == true {
        animals[0].energy = min(100, animals[0].energy + 12 * dt)
        animals[0].hp = min(100, animals[0].hp + 5 * dt)
      }
      land.visit(pool)
      if land.visited.count != count { sounds.append(.tide) }
      land.oxygen = min(100, old + 41 * dt)
    } else {
      let rate: Float = [5.4, 2.45, 1.65, 0.7][land.adaptation]
      let demand = a.vel.length * 0.42 + (a.boost > 0 ? 3 : 0)
      let recover: Float = land.adaptation == 3 && a.intent.length < 0.09 ? 3.2 : 0
      let burn: Float = acid ? 6 : 0
      land.oxygen = min(100, max(0, old - dt * (rate + demand + burn - recover)))
      if old >= 30 && land.oxygen < 30 { sounds.append(.danger) }
    }
    let heal = land.oxygen > 20 && a.hp < 100 && a.energy > 22 && !acid
    let regen: Float = heal ? 0.54 + a.dna[.repair] * 1.65 + a.healingBonus : 0
    let exertion = a.vel.length * (land.adaptation >= 2 ? 0.31 : 0.52)
    let drain = 0.57 + exertion + p.energy + a.dna[.antenna] * 0.22
    animals[0].energy = max(0, player.energy - dt * (drain + regen))
    if heal { animals[0].hp = min(100, player.hp + regen * dt) }
    if land.oxygen == 0 { hurt(0, dt * 7, .zero, cause: .suffocation) }
    if acid {
      let insulation: Float = land.adaptation >= 3 ? 0.38 : 1
      hurt(0, dt * 13 * insulation, .zero, cause: .acid)
    }
    if player.energy == 0 { hurt(0, dt * 3, .zero, cause: .exhaustion) }
  }

  private mutating func forage(_ index: Int, _ land: inout Shore, _ sounds: inout [Sound]) {
    let a = animals[index]
    let traits = a.dna.phenotype
    let radius = a.size * 0.76 + 0.24 + traits.harvest
    guard a.hp > 0, let n = food.firstIndex(where: { ($0 - a.pos).length < radius }) else { return }
    // Respawn away from the consumer, the player and corrosive vents.
    var spot = point()
    for _ in 0..<12 {
      if !Shore.acid(at: spot), (spot - player.pos).length >= 5, (spot - a.pos).length >= 2 {
        break
      }
      spot = point()
    }
    if Shore.acid(at: spot) || (spot - player.pos).length < 5 {
      spot = player.pos.x > 0 ? [-15, 8] : [15, 8]
    }
    food[n] = spot
    animals[index].energy = min(100, a.energy + traits.seedPower)
    animals[index].hp = min(100, a.hp + traits.seedHealth)
    animals[index].ingest()
    animals[index].cleanse()
    animals[index].play(.feed, 0.31)
    if index == 0 {
      land.fruits += 1
      mass += 1
      sounds.append(.feed)
    }
  }

  private mutating func regrowResident(_ i: Int, _ dt: Float) {
    // Residents leave the field after their death animation. One regulated
    // migration slot per species repopulates empty territories away from the player.
    animals[i].remaining = max(0, animals[i].remaining - dt)
    guard i > 1, animals[i].remaining == 0, (tick + i * 31) % 840 == 0,
      (animals[i].home - player.pos).length > 5
    else { return }
    animals[i] = Animal(animals[i].kind, animals[i].home)
  }

  private mutating func trackLand(_ i: Int) {
    let a = animals[i]
    guard a.ambush == nil && a.discharge == nil else { return }
    let delta = player.pos - a.pos
    let scent = delta.length * (1 + 0.17 * player.dna[.veil] + player.dna.phenotype.disguise)
    let visible = !player.concealed(from: a) && !dead
    let t = clock * 0.63 + Float(i) * 1.23
    let orbit = V(cos(t), sin(t * 0.67))
    let home = a.home - a.pos
    let roam = (home + orbit * 2.2).limited(0.73)
    var direction = roam
    switch a.kind {
    case .frenzy:
      if home.length > 4.7 {
        direction = home.unit
      } else if visible && scent < 6.7 {
        direction = delta.unit
      }
    case .warden:
      if visible && (player.pos - a.home).length <= 4.1 && scent < 5.3 {
        direction = delta.unit
      }
    case .stalker:
      if visible && scent < 6.4 {
        let flank = V(-delta.y, delta.x).unit
        direction = (delta + flank * (delta.length > 4.5 ? 2 : 0)).unit
      } else if let victim = animals.dropFirst().filter({ $0.hp > 0 && $0.rank < 2 })
        .min(by: { ($0.pos - a.pos).length < ($1.pos - a.pos).length }),
        (victim.pos - a.pos).length < 4.7
      {
        direction = (victim.pos - a.pos).unit
      }
    case .grazer, .dart:
      let danger = animals.indices.first { j in
        j != i && animals[j].hp > 0 && animals[j].rank >= 2
          && !animals[j].concealed(from: a) && (animals[j].pos - a.pos).length < 3.35
      }
      if let danger {
        direction = (a.pos - animals[danger].pos).unit
        animals[i].play(.escape, 0.24)
      } else if let ripe = food.min(by: { ($0 - a.pos).length < ($1 - a.pos).length }),
        (ripe - a.pos).length < 3.9 && a.energy < 90
      {
        direction = (ripe - a.pos).unit
      }
      animals[i].energy = max(0, a.energy - 0.39)
    default: break
    }
    for vent in Shore.hazards {
      let escape = a.pos - vent
      if escape.length < Shore.hazardRadius + 0.55 { direction += escape.unit * 1.2 }
    }
    animals[i].intent = direction.limited(1)
  }

  private mutating func resolveSanctuary(
    _ land: inout Shore, _ dt: Float, _ sounds: inout [Sound]
  ) {
    guard animals.indices.contains(1) else { return }
    let offset = player.pos - Shore.nest
    if !land.alphaDefeated && animals[1].hp <= 0 {
      land.alphaDefeated = true
      land.windup = 0
      sounds.append(.tide)
    }
    guard !dead else { return }
    if land.alphaDefeated {
      guard land.adaptation == 3, !land.settled else { return }
      if offset.length <= Shore.rootRadius {
        land.roots = min(Shore.rootTime, land.roots + dt)
        if land.settled { sounds.append(.molt) }
      } else {
        land.roots = 0
      }
    } else if land.windup > 0 {
      land.windup = max(0, land.windup - dt)
      if land.windup == 0 {
        land.respite = 3.6
        if offset.length <= Shore.shockRadius {
          let axis = offset.length > 0.01 ? offset.unit : V(0, 1)
          hurt(0, 24, axis * 7, cause: .resonance)
        }
        sounds.append(.tide)
      }
    } else if land.respite > 0 {
      land.respite = max(0, land.respite - dt)
    } else if offset.length < Shore.shockRadius + 0.3 {
      land.windup = Shore.chargeTime
      sounds.append(.ancientWarning)
    }
  }
}
