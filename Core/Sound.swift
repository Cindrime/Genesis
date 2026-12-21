import Foundation

extension Sound {
  func render() -> [Float] {
    if let alarm = titanAlarm { return alarm.render() }
    let i = rawValue
    let duration: Double = [0.24, 0.44, 0.22, 0.36, 1.58, 0.9, 2.7][i]
    let f: Double = [530, 135, 190, 88, 215, 132, 76][i]
    let sweep: Double = [1.4, -0.6, -0.75, -0.49, 2.1, 0.28, 0.13][i]
    let n = Int(duration * 44100)
    var data = [Float](repeating: 0, count: n)
    var phase = 0.0
    var noise = UInt32(i + 1)
    var filtered = 0.0
    for k in 0..<n {
      let t = Double(k) / Double(n)
      phase += 2 * Double.pi * f * (1 + sweep * t) / 44100
      let envelope = sin(t * Double.pi) * (1 - t)
      var sample = sin(phase + 0.38 * sin(phase * 1.52)) + 0.32 * sin(phase * 2.01)
      if self == .hit || self == .dash || self == .bite {
        // Reproducible, band-limited turbulence independent of the world generator.
        noise = noise &* 1_664_525 &+ 1_013_904_223
        let white = Double(noise) / Double(UInt32.max) - 0.5
        filtered += (white - filtered) * (self == .dash ? 0.09 : 0.42)
        sample += filtered * 0.68
      }
      if self == .molt { sample += sin(phase * 1.5) * 0.45 + sin(phase * 1.25) * 0.5 }
      data[k] = Float(sample * envelope * 0.23)
    }
    return data
  }
}

// Every layer uses the same modal pitch collection, at 80 bpm. Different phrase lengths
// let notes drift above the bass without regenerating the music on the audio thread.
enum ScoreLayer: Int, CaseIterable, Sendable {
  case tide, glass, hunt, heart

  static let rate = 22050
  var beats: Int { [32, 24, 16, 1][rawValue] }
  var peak: Float { [0.17, 0.12, 0.15, 0.17][rawValue] }
  var pan: Float { [0, -0.27, 0.23, 0][rawValue] }

  func render() -> [Float] {
    let beat = 0.75
    let count = Int(Double(Self.rate * beats) * beat)
    var samples = [Float](repeating: 0, count: count)

    // Each note fades individually and any release beyond the loop wraps to its start.
    func partial(
      _ start: Double, _ duration: Double, _ attack: Double, _ midi: Double, _ amp: Double
    ) {
      let rate = Double(Self.rate)
      let origin = Int(start * rate * beat)
      let length = Int(duration * rate * beat)
      let frequency = 440 * pow(2, (midi - 69) / 12)
      let step = 2 * Double.pi * frequency / rate
      let rotX = cos(step)
      let rotY = sin(step)
      var x = 1.0
      var y = 0.0
      for j in 0..<length {
        let t = Double(j) / Double(length)
        let u = t < attack ? t / attack : (1 - t) / (1 - attack)
        let envelope = u * u * (3 - 2 * u)
        samples[(origin + j) % count] += Float(amp * y * envelope)
        (x, y) = (x * rotX - y * rotY, y * rotX + x * rotY)
      }
    }

    switch self {
    case .tide:
      for (i, key) in [38.0, 41, 36, 43].enumerated() {
        let t = 8 * Double(i)
        partial(t, 12, 0.38, key, 1)
        partial(t, 12, 0.38, key + 0.07, 0.46)
        partial(t + 0.75, 10, 0.46, key + 7, 0.52)
        partial(t + 2, 9, 0.28, key + 19, 0.25)
      }
    case .glass:
      let motif: [(Double, Double)] = [
        (0, 69), (1.5, 72), (2.25, 76), (6, 74), (8.5, 65),
        (12, 67), (13.5, 69), (16, 62), (19.75, 72), (21, 69),
      ]
      for (t, key) in motif {
        partial(t, 3.8, 0.03, key, 0.72)
        partial(t, 1.3, 0.045, key + 12.05, 0.21)
        partial(t + 0.75, 3.2, 0.09, key + 7, 0.17)
        partial(t + 1.5, 2.1, 0.08, key, 0.10)
      }
    case .hunt:
      for i in 0..<16 {
        let t = Double(i)
        let key = [38.0, 38, 45, 41, 38, 43, 36, 45][i % 8]
        partial(t, 0.89, 0.04, key, i % 4 == 0 ? 1 : 0.68)
        partial(t, 0.68, 0.08, key + 12, 0.27)
        if i % 4 != 2 { partial(t + 0.5, 0.38, 0.07, key + 19, 0.39) }
      }
    case .heart:
      // One short pulse per haptic, with a second harmonic audible on phone speakers.
      partial(0, 0.175, 0.12, 39, 1)
      partial(0, 0.12, 0.1, 51, 0.61)
      partial(0, 0.08, 0.1, 58, 0.32)
    }
    if self == .heart { samples = Array(samples.prefix(Self.rate * 14 / 100)) }
    let factor = peak / max(0.001, samples.reduce(0) { max($0, abs($1)) })
    for i in samples.indices { samples[i] *= factor }
    return samples
  }
}

struct Soundscape {
  static let effectGain: Float = 0.32
  static let scoreGain: Float = 0.57
  struct Mix {
    let levels: SIMD3<Float>
    let pulse: Float
  }
  private var intensity: Float = 0
  private var levels = SIMD3<Float>.zero
  private var phase: Float = 0
  private var echo: Float = 0

  mutating func update(
    dt: Float, health: Float, danger: Bool, depth: Float, giant: Float,
    stage: Int, transforming: Bool, volume: Float
  ) -> Mix {
    let dt = min(0.1, max(0, dt))
    let fear = min(1, max(0, (55 - health) / 47))
    let water = min(1, max(0, depth / 200))
    let surge = min(1, max(0, giant))
    let urgency = max(fear, danger ? 0.83 : 0, surge)
    intensity += (urgency - intensity) * (1 - exp(-dt * (urgency > intensity ? 4 : 0.76)))
    let color = Float(max(0, min(stage, 3))) / 3
    let bed = 0.46 + water * 0.47
    let bells = (0.53 + 0.25 * color) * (1 - 0.86 * water) * (1 - 0.76 * intensity)
    let target: SIMD3<Float> = transforming ? [0.31, 0.14, 0] : [bed, bells, intensity * 0.95]
    levels += (target - levels) * (1 - exp(-dt * 3.2))

    // Clock and threshold crossings use elapsed time rather than frame counts.
    var pulse: Float = 0
    if health > 0 && !transforming && intensity > 0.27 {
      let speed = (60 + 68 * intensity) / 60
      phase += dt * speed
      if echo > 0 {
        echo -= dt
        if echo <= 0 { pulse = 0.5 * intensity }
      }
      if phase >= 1 {
        phase -= 1
        pulse = intensity
        echo = 0.18
      }
    } else {
      phase = 0
      echo = 0
    }
    return Mix(levels: levels * min(1, max(0, volume)), pulse: pulse)
  }
}
