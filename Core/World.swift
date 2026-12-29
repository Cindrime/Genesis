import Foundation

enum Sound: Int, CaseIterable { case feed, dash, bite, hit, molt, danger, tide, ancientWarning, lungeWarning }
struct Input {
  var move = V.zero
  var attack = false
  var dash = false
  var dive: Float = 0
  var charge = false
}
struct World: Codable, Sendable {
  var trials: Mastery?
  var shore: Shore?
  var dormantShore: Shore?
  var regions: ProvinceLedger?
  var family: FamilyBook?
  var cultures: CultureRecord?
  var defeat: Defeat?
  var homecoming: Homecoming?
  var storedCharge: Float?
  var heldPrey: GripLock?
  var predatorGrip: GripLock?
  var lockedAim: V?
  var focusLeft: Float?
  var seen: [Species]?
  var mutations: [Gene]?
  var ecology: Ecology?
  var abyss: Abyss?
  var seed: UInt64
  var animals: [Animal] = [Animal(.genesis, .zero)]
  var food: [V] = []
  var clock: Float = 0, tick = 0, mass = 0, kills = 0
  var player: Animal { animals[0] }
  var threats: Bool = false
  static let vents: [V] = [[8, 5], [-10, -4], [0, -15], [13, -10], [-6, 13]]
  var dead: Bool { player.hp <= 0 }
  // A short-lived chemical trail around the hatchling. The first molt disperses it.
  var sheltered: Bool {
    if guardingHatchling { return true }
    return tick < 600 && player.dna.total == 0 && (player.pos - V(0, -3)).length < 8
      && ocean.depth < 10 && player.cooldown <= 0
  }
  static let germinalSeeds: [V] = [[0, -1.3], [0, -2.7], [0, -4], [0, -5.2]]
  init(seed: UInt64) {
    self.seed = seed
    for i in 0..<32 {
      let species = Species(rawValue: i % 6 + 1)!
      animals.append(Animal(species, point(minimum: species.strength >= 2 ? 8 : 2)))
    }
    food = Self.germinalSeeds
    for _ in 0..<96 { food.append(point()) }
  }
  mutating func random() -> Float {
    seed = seed &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
    return Float(seed >> 40) / 16_777_216
  }
  mutating func point(minimum: Float = 0) -> V {
    let t = random() * 6.283185
    return V(cos(t), sin(t)) * sqrt(minimum * minimum + random() * (441 - minimum * minimum))
  }
  func current(_ p: V) -> V { onLand ? .zero : pelagic.flow(at: p) }
  mutating func hurt(
    _ i: Int, _ amount: Float, _ impulse: V, cause: Defeat? = nil, contact: V? = nil
  ) {
    guard animals[i].hp > 0 else { return }
    if i == 0 && impulse.length > 0 {
      guard player.immunity <= 0 else { return }
      animals[0].immunity = 1.1
    }
    let damage = animals[i].modifyDamage(amount * animals[i].dna.armor * animals[i].breach(contact ?? -impulse), cause: cause)
    if impulse.length > 0 {
      animals[i].registerImpact(damage, source: contact ?? -impulse)
      animals[i].fracture(damage, source: contact ?? -impulse)
    }
    if impulse.length > 0 && damage >= 7 && animals[i].dna[.fin] > 0 {
      var wounds = animals[i].wounds ?? Wounds()
      let source = contact ?? -impulse
      let yaw = animals[i].yaw
      wounds.finSide = cos(yaw) * source.x - sin(yaw) * source.y < 0 ? -1 : 1
      wounds.fin = min(1, wounds.fin + damage / 25)
      animals[i].wounds = wounds
    }
    animals[i].hp = max(0, animals[i].hp - damage)
    let recoil = animals[i].dna.phenotype.recoil
    animals[i].vel += impulse * recoil
    if animals[i].hp <= 0 {
      if i == 0 { defeat = cause }
      animals[i].discharge = nil
      animals[i].ambush = nil
      if i == 0 || predatorGrip?.index == i { releaseGrip() }
      if i == 0 || heldPrey?.index == i { heldPrey = nil }
      animals[i].play(.death, 1)
      if i > 0 { mournNative(i, cause) }
      if i > 0 { recordLoss(of: animals[i].kind, cause: cause) }
    } else if impulse.length > 0 {
      animals[i].play(.hit, 0.29)
    }
  }
  mutating func step(_ input: Input, dt: Float = 1 / 60) -> [Sound] {
    if onLand { return walkShore(input, dt) }
    if dead {
      animals[0].remaining = max(0, player.remaining - dt)
      return []
    }
    var events = [Sound]()
    tick += 1
    clock += dt
    let before = player
    let traits = before.dna.phenotype
    updateAbyss(input.dive, dt, &events)
    if dead { return events + [.hit] }
    updateEcology(dt)
    tendCoast(dt)
    for i in animals.indices { recover(i, dt) }
    huntTimers(dt)
    if dead { return events + [.hit] }
    if tick % 480 == 0 { events.append(.tide) }
    animals[0].intent = input.move.limited(1)
    let cost = before.dna.dashPrice
    if input.dash && before.rest <= 0 && before.energy >= cost {
      evade(input.move)
      animals[0].energy -= cost
      animals[0].boost = (before.dna.pair(.fin, .volt) ? 0.45 : 0.34) + traits.dashSpan
      animals[0].immunity = max(player.immunity, traits.dashSafety)
      if before.dna.pair(.volt, .veil) || traits.dashLure {
        for j in animals.indices.dropFirst() where (animals[j].pos - before.pos).length < (traits.dashLure ? 5.4 : 4) {
          animals[j].intent = (before.pos - animals[j].pos).unit
          animals[j].cooldown = max(0.65, animals[j].cooldown)
        }
      }
      animals[0].rest = traits.dashDelay * (trophies.contains(.ancient) ? 0.68 : 1)
      animals[0].play(.dash, 0.36)
      events.append(.dash)
    }
    let regen: Float =
      (before.silentDrift ? 2.4 : 0) + 0.54 + before.dna[.repair] * 1.65
      + (before.dna.pair(.shell, .repair) ? 0.8 : 0) + before.healingBonus
    let healing = before.hp < 100 && before.energy > 22
    let drain = 0.62 + before.vel.length * 0.32 + before.dna[.antenna] * 0.27 + traits.energy
    animals[0].energy = max(0, player.energy - dt * (drain + (healing ? regen : 0)))
    if healing {
      let hp = player.hp
      animals[0].hp = min(100, hp + dt * regen)
      if player.dna[.repair] > 0 { practice(.repair, recovered: player.hp - hp) }
    }
    let field = pelagic
    exchangePlankton(field, dt: dt)
    if player.energy == 0 { hurt(0, dt * 3, .zero, cause: .exhaustion) }
    let beforeCombat = kills
    let organs = abyss?.giant?.rite.opened ?? 0
    if !dead { prepareCombat(input, dt, &events) }
    if let g = abyss?.giant, g.rite.opened > organs {
      events.append(g.released ? .molt : .danger)
    }
    graftMetabolism(dt: dt, previousKills: beforeCombat)
    if !dead { drawFood(dt) }
    let shelter = sheltered
    var nearby = oceanHazard || field.storm(at: player.pos) > 0.25
    let visibleRange = pelagicSight(for: player)
    if tick % 6 == 0, player.dna[.antenna] > 0, trials?.earned(.antenna) != true,
      animals.dropFirst().contains(where: {
        guard $0.rank >= 2, $0.hp > 0 else { return false }
        let distance = ($0.pos - player.pos).length
        return distance > 6 && distance < visibleRange
      })
    { practice(.antenna) }
    for i in animals.indices {
      if animals[i].hp <= 0 {
        if i != 0 {
          animals[i].remaining = max(0, animals[i].remaining - dt)
          if animals[i].remaining <= 0 && mayRepopulate(animals[i].kind) && maySettle(i) {
            let spot = point(minimum: 13)
            if (spot - player.pos).length > 7 { reproduce(i, at: spot) }
          }
        }
        continue
      }
      if i > 0 && (tick + i) % 12 == 0 { think(i) }
      if i > 0 && shelter && animals[i].rank >= 2 {
        let delta = animals[i].pos - player.pos
        if delta.length < 5 {
          animals[i].intent = delta.unit
          animals[i].play(.escape, 0.25)
        }
      }
      let flow = field.flow(at: animals[i].pos)
      swim(i, dt, flow)
      let a = animals[i]
      if i > 0 && tick % 6 == 0 && (a.pos - player.pos).length < visibleRange
        && !discoveries.contains(a.kind)
      {
        seen = discoveries + [a.kind]
      }
      if i > 0 && a.rank >= 2 && (a.pos - player.pos).length < 5 { nearby = true }
      if i > 0 && a.rank >= 2 { predate(i, dt: dt) }
      if Self.vents.contains(where: { ($0 - a.pos).length < Self.ventRadius }) {
        hurt(i, dt * 12, .zero, cause: .vent)
        if i == 0 { nearby = true }
      }
      guard animals[i].hp > 0 else { continue }
      if i == 0 || (tick + i) % 9 == 0,
        let f = activeFood.firstIndex(where: {
          ($0 - a.pos).length < a.size * 0.78 + 0.26 + (i == 0 ? traits.harvest : 0)
            && (i == 0 || !shelter || !Self.germinalSeeds.contains($0))
        })
      {
        let spot = point()
        food[f] = spot
        animals[i].energy = min(100, animals[i].energy + (i == 0 ? seedEnergy : ambientSeedEnergy))
        animals[i].ingest()
        animals[i].cleanse()
        animals[i].play(.feed, 0.31)
        if i == 0 {
          animals[0].hp = min(100, player.hp + traits.seedHealth)
          mass += 1 + (abyss?.biomassBonus ?? 0)
          seedTrials()
          events.append(.feed)
        } else {
          animals[i].hp = min(Float(10 + a.kind.strength * 11), animals[i].hp + 3)
        }
      }
    }
    if !dead { separateMantles(protectingLarva: shelter) }
    incubate(dt, &events)
    if recordReturn() { events.append(.molt) }
    if nearby && !threats { events.append(.danger) }
    threats = nearby
    if player.hp < before.hp && (before.hp - player.hp > 1 || tick % 45 == 0) {
      events.append(.hit)
    }
    return events
  }
}
