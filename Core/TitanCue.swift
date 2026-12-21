import Foundation

extension Colossus {
  // Crossing a threshold, rather than polling the current phase alone, survives a restore
  // inside the warning. No timer or "played" flag to migrate from older saves.
  func warningCue(previousAge: Float) -> Sound? {
    guard previousAge < age, warningProgress != nil else { return nil }
    var prior = self
    prior.age = max(previousAge, 0)
    switch kind {
    case .ancient:
      guard previousAge <= 0 || prior.warningProgress == nil else { return nil }
      return .ancientWarning
    case .devourer:
      // Delay the trill until the last third of the 3.52 s wind-up, away from spawn audio.
      let threshold = Self.lungeAt - 1.2
      guard age >= threshold, previousAge < threshold else { return nil }
      return .lungeWarning
    default: return nil
    }
  }
}

extension Sound {
  var titanAlarm: TitanAlarm? {
    switch self {
    case .ancientWarning: return .ancient
    case .lungeWarning: return .lunge
    default: return nil
    }
  }
}

enum TitanAlarm {
  case ancient, lunge
  var titan: Titan { self == .ancient ? .ancient : .devourer }
  var spacing: Float { self == .ancient ? 0.38 : 0.13 }
  var count: Int { self == .ancient ? 2 : 3 }
  var duration: Float { self == .ancient ? 1.12 : 0.69 }

  func render() -> [Float] {
    var samples = [Float](repeating: 0, count: Int(44100 * duration))
    for beat in 0..<count {
      let start = Int(44100 * spacing * Float(beat))
      let n = beat == count - 1 ? samples.count - start : Int(44100 * spacing * 0.88)
      let f = self == .ancient ? 196 - Double(beat) * 49 : 440 + Double(beat) * 110
      let sweep = self == .ancient ? -0.18 : 0.27
      for k in 0..<n {
        let t = Double(k) / Double(n - 1)
        let phase = 2 * Double.pi * f * Double(k) / 44100 * (1 + 0.5 * sweep * t)
        let y = sin(phase) + 0.4 * sin(2.01 * phase) + 0.16 * sin(phase * 3)
        let envelope = min(1, t * 20) * (1 - t) * (1 - t)
        samples[start + k] = Float(y * envelope * 0.12)
      }
    }
    return samples
  }
}

// Drive haptics from the display clock, with no delayed tasks that could outlive a pause.
struct AlarmSequence {
  let alarm: TitanAlarm
  private var time: Float = 0
  private var next = 0

  init(_ alarm: TitanAlarm) { self.alarm = alarm }
  var finished: Bool { time >= alarm.duration }
  mutating func advance(_ dt: Float) -> Float? {
    defer { time += max(0, dt) }
    guard next < alarm.count, time >= alarm.spacing * Float(next) else { return nil }
    defer { next += 1 }
    return alarm == .ancient ? 0.87 : 0.50 + Float(next) * 0.20
  }
}
