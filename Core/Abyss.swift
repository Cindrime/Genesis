import Foundation

enum Biome: Int, CaseIterable, Codable {
  case cradle, forest, fissure, silence, sanctuary

  init(depth: Float) {
    switch depth {
    case ..<32: self = .cradle
    case ..<72: self = .forest
    case ..<108: self = .fissure
    case ..<156: self = .silence
    default: self = .sanctuary
    }
  }

  var name: String {
    [
      "Culla Primordiale", "Foresta Sinaptica", "Fosse Cremisi", "Abisso Silente",
      "Santuario dei Titani",
    ][rawValue]
  }

  var guardian: Titan? {
    switch self {
    case .cradle: return nil
    case .forest: return .mother
    case .fissure: return .leviathan
    case .silence: return .devourer
    case .sanctuary: return .ancient
    }
  }
}

enum Titan: Int, CaseIterable, Codable {
  case leviathan, mother, devourer, ancient

  var name: String {
    ["Leviatano", "Madre delle Spore", "Divoratore Abissale", "L’Antico"][rawValue]
  }

  var hostile: Bool { self != .mother }
  var duration: Float { [15, 17, 11, 22][rawValue] }
}

/// A passing giant has its own clock. Saving mid-attack preserves the wind-up.
struct Colossus: Codable {
  let kind: Titan
  let center: V
  let yaw: Float
  var age: Float = 0
  var bond: Covenant?

  var radius: Float { [3.15, 2.45, 2.65, 4.65][kind.rawValue] }
  var progress: Float { min(1, max(0, age / kind.duration)) }
  var forward: V { V(-sin(yaw), -cos(yaw)) }
  var pos: V {
    let t = progress
    let along: Float
    switch kind {
    case .leviathan: along = (t - 0.5) * 22
    case .mother: along = (t - 0.5) * 13
    case .devourer:
      // Hover at the edge, telegraph, then cross the observed position in one lunge.
      let s = min(1, max(0, (t - 0.32) / 0.38))
      along = 12 * s * s * (3 - 2 * s) - 6 + (t - 0.51) * 4
    case .ancient: along = 0
    }
    let lateral = V(-forward.y, forward.x)
    return center + forward * along + lateral * (0.62 * sin(t * Float.pi * 4))
  }
  var pulse: Float {
    let t = progress
    let envelope = max(0, sin(Float.pi * t))
    switch kind {
    case .leviathan: return envelope * (0.7 + 0.3 * cos(4 * age))
    case .mother: return envelope * (0.55 + 0.45 * cos(2.4 * age))
    case .devourer: return envelope * min(1, max(0, (t - 0.15) * 5))
    case .ancient:
      guard let offset = ancientPeakOffset, abs(offset) < Self.waveHalfWidth else {
        return 0
      }
      let wave = max(0, cos((Float.pi * 0.5) * offset / Self.waveHalfWidth))
      return envelope * wave * wave * wave
    }
  }
}

/// One moving water layer shared by the player and the local community.
/// The surface game needs no Abyss instance or additional random numbers.
struct Abyss: Codable {
  static let maximumDepth: Float = 200
  var depth: Float = 0
  var giant: Colossus?
  var symbionts: [Titan]?
  var temperature: Float = 24
  var pressure: Float { 1 + depth * 0.1 }
  var biome: Biome { Biome(depth: depth) }
  var biomassBonus: Int { [0, 0, 1, 1, 2][biome.rawValue] }
  var visibility: Float { [1, 0.88, 0.8, 0.53, 0.68][biome.rawValue] }
  var deepest: Float = 0
  fileprivate var ledger = [Titan]()
  mutating func recordEncounter(_ titan: Titan) {
    if !ledger.contains(titan) { ledger.append(titan) }
  }
  var encounters: Set<Titan> { Set(ledger) }
  var valid: Bool {
    guard soundCovenant else { return false }
    guard (0...Self.maximumDepth).contains(depth), (depth...Self.maximumDepth).contains(deepest),
      (0...46).contains(temperature), (0...34).contains(wait), (0...1.15).contains(spray),
      (0..<4096).contains(sporeIndex), ledger.count == encounters.count
    else { return false }
    guard let giant else { return true }
    return giant.kind == biome.guardian && (0..<giant.kind.duration).contains(giant.age)
      && giant.center.length <= 21 && giant.yaw.isFinite
  }
  var wait: Float = 4
  var spray: Float = 0
  var sporeIndex = 0

  func sight(for genome: DNA) -> Float {
    let clarity = min(1, visibility + 0.18 * genome[.antenna] + genome.phenotype.clarity)
    return genome.sight * clarity
  }

  mutating func descend(_ control: Float, _ dt: Float, clock: Float) {
    // Full input crosses the 200 m water column in about 17 seconds.
    depth = min(Self.maximumDepth, max(0, depth + min(1, max(-1, control)) * dt * 12))
    deepest = max(deepest, depth)
    switch biome {
    case .cradle: temperature = 24 - depth * 0.1
    case .forest: temperature = 21 - (depth - 32) * 0.18
    case .fissure: temperature = 36 + 10 * sin(clock * 0.84 + depth * 0.07)
    case .silence: temperature = 7 - (depth - 108) * 0.1
    case .sanctuary: temperature = 2.5 + 0.5 * cos(clock)
    }
  }
}

extension World {
  var ocean: Abyss { abyss ?? Abyss() }
  var safeDepth: Float {
    min(Abyss.maximumDepth, 42 + 33 * Float(player.dna.stage) + 31 * player.dna[.shell] + player.dna.phenotype.pressure)
  }
  var oceanHazard: Bool {
    guard let layer = abyss else { return false }
    if layer.depth > safeDepth || layer.temperature > 39 { return true }
    if layer.giant?.rite.covers(player.pos) == true { return true }
    guard let titan = layer.giant, titan.kind.hostile, titan.signal != .rest else { return false }
    return (titan.pos - player.pos).length < titan.radius * 2.35
  }
  mutating func updateAbyss(_ control: Float, _ dt: Float, _ events: inout [Sound]) {
    guard (abyss?.depth ?? 0) > 0 || control > 0 else { return }
    var layer = ocean
    let previous = layer.biome
    layer.descend(control, dt, clock: clock)
    if previous != layer.biome {
      layer.giant = nil
      layer.wait = 4
      events.append(.tide)
    }
    let compression = max(0, layer.depth - safeDepth)
    let heat = max(0, layer.temperature - 39) * (trophies.contains(.leviathan) ? 0.5 : 1) * player.dna.phenotype.safeHeat
    let frost = max(0, 9 - layer.temperature)
    if compression + heat > 0 {
      hurt(
        0, (compression * 0.047 + heat * 0.55) * dt, .zero,
        cause: heat * 0.55 > compression * 0.047 ? .heat : .pressure)
    }
    if frost > 0 {
      animals[0].energy = max(0, player.energy - frost * 0.31 * dt)
    }
    if !dead {
      advanceGuardian(&layer, dt, &events)
      if layer.biome == .forest || layer.biome == .sanctuary {
        // Spores drift on eddies around the five vents. No new food allocation.
        let rate: Float = layer.biome == .forest ? 0.25 : -0.46
        for i in food.indices {
          let offset = food[i] - Self.vents[i % Self.vents.count]
          let flow = V(-offset.y, offset.x).limited(1)
          food[i] = (food[i] + flow * (rate * dt)).limited(21.8)
        }
      }
    }
    abyss = layer
  }

  private mutating func advanceGuardian(_ layer: inout Abyss, _ dt: Float, _ events: inout [Sound])
  {
    guard let kind = layer.biome.guardian else { return }
    if layer.giant == nil {
      layer.wait = max(0, layer.wait - dt)
      guard layer.wait <= 0 else { return }
      // Reading the seed leaves the simulation's respawn sequence untouched.
      let yaw = Float(seed >> 40) / 16_777_216 * 2 * Float.pi
      let intercept = (player.pos + player.vel.limited(2) * 0.8).limited(kind == .ancient ? 17.5 : 20.5)
      layer.giant = Colossus(kind: kind, center: intercept, yaw: yaw)
      layer.recordEncounter(kind)
      layer.spray = 0
      events.append(kind.hostile ? .danger : .tide)
    }
    guard var giant = layer.giant else { return }
    if giant.released {
      advanceRite(&giant, dt, &layer, &events)
      if giant.rite.remaining <= 0 {
        layer.giant = nil
        layer.wait = 34
      } else {
        layer.giant = giant
      }
      return
    }
    let previousAge = giant.age
    giant.age += dt
    guard giant.progress < 1 else {
      layer.giant = nil
      layer.wait = 34
      return
    }
    advanceRite(&giant, dt, &layer, &events)
    layer.giant = giant
    if giant.released { return }
    if let cue = giant.warningCue(previousAge: previousAge) { events.append(cue) }
    let pos = giant.pos
    let pulse = giant.pulse
    let radius = giant.radius
    if kind == .mother {
      layer.spray = max(0, layer.spray - dt)
      if layer.spray <= 0 && !food.isEmpty {
        // Redistribute remote nutrients only. No food appears under the player.
        let supply = activeFood.count
        let point = Int(giant.age * 20) % supply
        if let source = activeFood.indices.first(where: {
          (food[($0 + point) % supply] - player.pos).length > 8
        }) {
          let theta = Float(layer.sporeIndex) * 2.399963
          let target = (pos + V(cos(theta), sin(theta)) * radius).limited(21.8)
          if (target - player.pos).length > 1 {
            food[(source + point) % supply] = target
          }
          layer.sporeIndex = (layer.sporeIndex + 1) % 4096
        }
        layer.spray = 1.15
      }
    }
    let strike: Float = giant.signal == .strike ? giant.strikeRadius : 0
    let direction = giant.forward
    for i in animals.indices where animals[i].hp > 0 {
      let delta = pos - animals[i].pos
      let r = delta.length / radius
      guard r < 2.6 else { continue }
      let gain = pulse * (1 - r / 2.6)
      switch kind {
      case .mother:
        animals[i].energy = min(100, animals[i].energy + gain * 8 * dt)
      case .leviathan:
        animals[i].vel += delta.unit * (gain * 35 * dt)
        if delta.length < strike { hurt(i, 22 * pulse * dt, .zero, cause: .titan(giant.kind)) }
      case .devourer:
        if delta.length < strike {
          hurt(i, 52 * pulse * dt, .zero, cause: .titan(giant.kind))
          animals[i].vel += direction * (gain * 20 * dt)
        }
      case .ancient:
        let outward = r < 0.001 ? direction : -delta.unit
        animals[i].vel += outward * (gain * 56 * dt)
        if delta.length < strike { hurt(i, 32 * pulse * dt, .zero, cause: .titan(giant.kind)) }
      }
    }
  }
}
