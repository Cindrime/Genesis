import Foundation

/// Mono sources positioned on the screen's horizontal axis. A soft centre
/// avoids an abrupt stereo flip when a swimmer passes directly overhead.
struct Hydrophone {
  var biome: Biome = .cradle
  var onLand = false
  var flow: Float = 0
  var alarm: Float = 0
  var hazardPan: Float = 0
  var titanPan: Float = 0
  var lanterns: Float = 0
  var lanternPan: Float = 0
  var motion: Float = 0
  var calling = false
  var transforming = false

  static func bearing(_ delta: V) -> Float {
    0.84 * delta.x / sqrt(0.94 + (delta * delta).sum())
  }

  func pan(for sound: Sound) -> Float {
    if sound.titanAlarm != nil { return titanPan }
    switch sound {
    case .danger, .hit: return hazardPan
    case .tide: return flow
    case .dash: return motion
    default: return 0
    }
  }

  mutating func listen(_ delta: V, reach: Float, urgency: Float) {
    let fraction = min(1, delta.length / reach)
    let strength = max(0, urgency * (1 - fraction * fraction))
    if strength > alarm {
      alarm = min(1, strength)
      hazardPan = Self.bearing(delta)
    }
  }

  init() {}

  init(_ world: World) {
    let hero = world.player
    let sea = world.ocean
    let field = world.pelagic
    biome = sea.biome
    transforming = hero.transforming || world.dead
    motion = Self.bearing(hero.vel) * 0.72
    if world.onLand, let coast = world.shore {
      onLand = true
      flow = 0.33 * sin(coast.elapsed * 0.41)
      // No underwater warnings, ocean vents or submerged choir on dry land.
      alarm = min(1, max(0, (42 - coast.oxygen) / 33))
      let nest = Shore.nest - hero.pos
      for acid in Shore.hazards {
        listen(acid - hero.pos, reach: Shore.hazardRadius + 1.4, urgency: 0.79)
      }
      for a in world.animals.dropFirst(2) where a.hp > 0 && a.rank >= 2 {
        listen(a.pos - hero.pos, reach: 5.2, urgency: 0.88)
      }
      if !coast.alphaDefeated {
        listen(nest, reach: 8, urgency: 0.72)
        if coast.windup > 0 {
          alarm = 1
          calling = true
          titanPan = Self.bearing(nest)
          hazardPan = titanPan
        }
      }
      return
    }
    flow = Self.bearing(field.flow(at: hero.pos)) * 0.79
    let school = field.school - hero.pos
    lanternPan = Self.bearing(school)
    lanterns = field.schoolPower * max(0, 1 - school.length / 9.5)
    let spore = field.storm(at: hero.pos)
    if spore > 0 { listen(field.eye - hero.pos, reach: 10, urgency: spore) }
    for vent in World.vents {
      listen(vent - hero.pos, reach: World.ventRadius + 1.65, urgency: 0.76)
    }
    let distance = min(7.5, world.pelagicSight(for: hero))
    for a in world.animals.dropFirst() where a.hp > 0 && a.rank >= 2 {
      let delta = a.pos - hero.pos
      let close = (delta * delta).sum() < distance * distance
      guard close, !a.concealed(from: hero) else { continue }
      let charge: Float = a.discharge != nil ? 1.32 : 0.74 + Float(a.rank) * 0.05
      listen(delta, reach: distance, urgency: charge)
    }
    if let giant = sea.giant {
      let delta = giant.pos - hero.pos
      titanPan = Self.bearing(delta)
      calling = giant.warningProgress != nil
      if calling || giant.signal == .strike {
        // A telegraphed colossus always takes priority over smaller swimmers.
        alarm = 1
        hazardPan = titanPan
      } else if giant.kind.hostile && giant.signal != .rest {
        listen(delta, reach: 13, urgency: 0.65)
      }
    }
  }
}

/// Eight bounded mono loops stay independent of the four original stems.
/// Biome gains use a common coefficient so their sum never exceeds one.
struct AcousticMix {
  var gains = SIMD8<Float>.zero
  var bearing = SIMD8<Float>.zero
  var duck: Float = 1

  mutating func advance(_ scene: Hydrophone, dt elapsed: Float) {
    let dt = min(0.1, max(0, elapsed))
    let blend = 1 - exp(-dt * 2.45)
    let turn = 1 - exp(-dt * 6.8)
    let duckTarget: Float = scene.calling ? 0.34 : scene.transforming ? 0.56 : 1
    duck += (duckTarget - duck) * (1 - exp(-dt * (duckTarget < duck ? 14 : 1.7)))
    let place = scene.onLand ? WaterVoice.shore.rawValue : scene.biome.rawValue
    for layer in WaterVoice.allCases where layer != .current && layer != .choir {
      let i = layer.rawValue
      let target: Float = i == place ? 1 : 0
      gains[i] += (target - gains[i]) * blend
      bearing[i] += (scene.flow - bearing[i]) * turn
    }
    let danger = WaterVoice.current.rawValue
    let lights = WaterVoice.choir.rawValue
    let alarm = scene.transforming ? 0 : scene.alarm
    let pace: Float = alarm > gains[danger] ? 7.8 : 1.65
    gains[danger] += (alarm - gains[danger]) * (1 - exp(-dt * pace))
    gains[lights] += (scene.lanterns * (1 - alarm * 0.8) - gains[lights]) * blend
    bearing[danger] += (scene.hazardPan - bearing[danger]) * turn
    bearing[lights] += (scene.lanternPan - bearing[lights]) * turn
  }

  /// The bass line and danger accent converge on the same origin. Keeping
  /// the bass hard-panned to its quiet position could mask a leftward threat.
  var huntPan: Float {
    let i = WaterVoice.current.rawValue
    let pan = ScoreLayer.hunt.pan
    return pan + (bearing[i] - pan) * min(1, gains[i] * 1.65)
  }

  func level(_ layer: WaterVoice, volume: Float) -> Float {
    gains[layer.rawValue] * duck * min(1, max(0, volume))
  }
}

enum WaterVoice: Int, CaseIterable, Sendable {
  case cradle, forest, fissure, silence, sanctuary, current, choir, shore

  var beats: Int { self == .current || self == .choir ? 4 : 8 }
  var crest: Float {
    switch self {
    case .current: return 0.031
    case .choir: return 0.019
    default: return 0.041
    }
  }

  /// Same D-minor pitch collection and 80 bpm as the base score. Generated
  /// off the real-time thread; each resonator wraps its decaying tail onto
  /// the beginning of the phrase. The renderer never needs a live oscillator.
  func render() -> [Float] {
    let rate = Double(ScoreLayer.rate)
    let beat = 0.75
    let count = Int(Double(beats) * beat * rate)
    var samples = [Float](repeating: 0, count: count)
    func tone(_ start: Double, _ span: Double, _ midi: Double, _ amplitude: Double,
              attack: Double = 0.16, slide: Double = 0, silt: Double = 0) {
      let origin = Int(start * beat * rate)
      let n = Int(span * beat * rate)
      let step = (2 * Double.pi / rate) * 440 * pow(2, (midi - 69) / 12)
      let delta = step * slide / Double(n)
      var phase = 0.0
      var seed = UInt32(origin + rawValue + 1)
      var mist = 0.0
      for i in 0..<n {
        let u = Double(i) / Double(n)
        let ramp = min(u / attack, (1-u) / (1-attack))
        let rise = ramp * ramp * (3 - 2 * ramp)
        phase += step + delta * Double(i)
        if silt > 0 {
          seed = seed &* 1_664_525 &+ 1_013_904_223
          mist += (Double(seed) / Double(UInt32.max) - 0.5 - mist) * 0.064
        }
        let wave = sin(phase + 0.2 * sin(phase * 2.01)) + mist * silt
        samples[(origin + i) % count] += Float(wave * rise * amplitude)
      }
    }

    switch self {
    case .cradle:
      // Soft breath of the membrane and the answering high overtone.
      tone(0, 7.8, 57, 0.73, attack: 0.53, slide: 0.003)
      tone(3.75, 4.7, 64, 0.56, attack: 0.38, slide: -0.003)
      tone(5.5, 2.8, 69, 0.27)
    case .forest:
      for (i, note) in [62.0, 69, 74, 65, 72, 69].enumerated() {
        let t = [0.0, 1, 1.75, 3.5, 5, 6.75][i]
        tone(t, 1.9, note, 0.75, attack: 0.04, slide: -0.012)
        tone(t+0.38, 1.6, note+12.02, 0.15, attack: 0.08)
      }
    case .fissure:
      for (i, beat) in [0.0, 1.25, 2.5, 4, 6.75, 7.5].enumerated() {
        tone(beat, 1.32, i.isMultiple(of: 2) ? 45 : 50, 0.9, attack: 0.08, slide: -0.18, silt: 4.2)
      }
      tone(2, 5, 38, 0.48, attack: 0.55, silt: 1.9)
    case .silence:
      tone(0.25, 6.5, 43, 0.64, attack: 0.61, slide: -0.04, silt: 0.84)
      tone(4.5, 3.8, 74, 0.42, attack: 0.08, slide: -0.035)
      tone(5.6, 2.9, 73.96, 0.24, attack: 0.11, slide: -0.043)
    case .sanctuary:
      for (i, note) in [50.0, 57, 65, 69, 76].enumerated() {
        tone(Double(i) * 1.28, 6.2, note, 1 - Double(i)*0.12, attack: 0.35)
        tone(Double(i) * 1.28 + 0.13, 5.7, note+0.09, 0.24, attack: 0.42)
      }
    case .shore:
      // A broken interval above the surf; shorter attacks replace the drone.
      tone(0, 7.8, 50, 0.53, attack: 0.48, slide: 0.013, silt: 8.5)
      tone(4.5, 5.3, 57, 0.48, attack: 0.57, slide: -0.02, silt: 9.8)
      for (t, key) in [(0.25, 62.0), (1.0, 69.0), (2.5, 74.0), (4.25, 67.0), (6.0, 65.0)] {
        tone(t, 1.6, key, 0.88, attack: 0.018, slide: -0.006)
        tone(t, 0.59, key+19.02, 0.29, attack: 0.027)
      }
    case .current:
      for t in [0.0, 0.52, 1.5, 2, 2.78, 3.54] {
        tone(t, 0.7, 50, 0.94, attack: 0.07, slide: -0.46, silt: 5.1)
        tone(t+0.07, 0.36, 62, 0.31, attack: 0.14, slide: -0.27)
      }
    case .choir:
      for (i, note) in [69.0, 72, 76, 81, 79, 76, 72].enumerated() {
        tone(0.5 * Double(i), 1.35, note, 0.74, attack: 0.06, slide: 0.022)
      }
    }
    let peak = samples.reduce(Float.zero) { max($0, abs($1)) }
    let gain = crest / max(0.001, peak)
    for i in samples.indices { samples[i] *= gain }
    return samples
  }
}
