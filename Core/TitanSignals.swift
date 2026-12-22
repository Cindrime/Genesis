import Foundation

/// The signal describes the titan's actual field at this simulation step.
/// The next strike remains a prediction until a swimmer enters its radius.
enum TitanSignal: Equatable {
  case nurture, rest, warning, strike
}

extension Colossus {
  static let ancientPeriod: Float = 2 * .pi / 1.7
  static let advanceNotice: Float = 2.2
  static let waveHalfWidth: Float = 0.6
  static let lungeAt: Float = Titan.devourer.duration * 0.32

  // Keep the five complete pulses of the former oscillator. The incomplete
  // leading and trailing lobes had no time for an entry or exit cue.
  var ancientPeakOffset: Float? {
    guard kind == .ancient else { return nil }
    let period = Self.ancientPeriod
    let peak = max(1, ceil((age - Self.waveHalfWidth) / period)) * period
    guard peak + Self.waveHalfWidth <= kind.duration else { return nil }
    return peak - age
  }

  /// Countdown to the start of the field, not to the maximum of the impulse.
  var warningTime: Float? {
    if released { return nil }
    switch kind {
    case .devourer:
      return windingUp ? max(0, Self.lungeAt - age) : nil
    case .ancient:
      guard let offset = ancientPeakOffset else { return nil }
      let remaining = offset - Self.waveHalfWidth
      return remaining >= 0 && remaining <= Self.advanceNotice ? remaining : nil
    case .leviathan, .mother: return nil
    }
  }

  var warningProgress: Float? {
    guard let remaining = warningTime else { return nil }
    let length = kind == .ancient ? Self.advanceNotice : Self.lungeAt
    return min(1, max(0, 1 - remaining / length))
  }

  var signal: TitanSignal {
    if released { return .rest }
    if kind == .mother { return .nurture }
    if warningTime != nil { return .warning }
    return pulse > 0 ? .strike : .rest
  }
}

extension Colossus {
  // Distances refer to the centre of each swimmer, independent of its fins.
  var strikeRadius: Float {
    switch kind {
    case .mother: return 0
    case .leviathan: return radius * 0.70
    case .devourer: return radius * 0.85
    case .ancient: return radius * 0.62
    }
  }

  var windingUp: Bool { kind == .devourer && progress <= 0.32 }

  func canStrike(at point: V) -> Bool {
    signal == .strike && (point - pos).length < strikeRadius
  }

  func forecast(_ seconds: Float) -> V {
    var future = self
    future.age = min(kind.duration, age + max(0, seconds))
    return future.pos
  }

  var trailDuration: Float {
    if released { return 0 }
    switch kind {
    case .devourer: return max(0, kind.duration * 0.7 - age)
    case .leviathan: return min(2, kind.duration - age)
    case .mother, .ancient: return 0
    }
  }

  func instruction(for player: V) -> String {
    switch kind {
    case .mother: return "Madre delle Spore · Recupera energia"
    case .leviathan: return "Leviatano · Evita il vortice"
    case .devourer:
      return windingUp ? "Divoratore · Esci dalla scia" : "Divoratore · Schiva di lato"
    case .ancient:
      if signal == .rest { return "L’Antico · Quiete" }
      return (player - pos).length < strikeRadius
        ? "L’Antico · Esci dal cerchio" : "L’Antico · Resta fuori"
    }
  }
}

extension Abyss {
  // A continuous optical transition around each physical boundary.
  var hue: V3 {
    let palette: [V3] = [
      [0.08, 0.87, 1], [0.44, 0.32, 1], [1, 0.18, 0.10], [0.15, 0.30, 0.59], [1, 0.65, 0.25],
    ]
    for (i, start) in [Float(32), 72, 108, 156].enumerated() {
      if depth < start + 5 {
        let t = max(0, (depth - start + 5) * 0.1)
        return palette[i] + (palette[i + 1] - palette[i]) * (t * t * (3 - 2 * t))
      }
    }
    return palette[4]
  }
}

extension Colossus {
  // Radius depicted in both views. The Mother feeds swimmers out to 2.6 radii.
  var fieldRadius: Float { kind == .mother ? radius * 2.6 : strikeRadius }

  // xyz = linear tint, w = intensity (active), -(1 + progress) (preparation),
  // -3 (dormant) or 2 + pulse (nurturing).
  var fieldColor: SIMD4<Float> {
    switch signal {
    case .nurture: return [0.09, 0.94, 0.71, 2 + pulse]
    case .rest: return [0.28, 0.70, 0.94, -3]
    case .warning: return [1, 0.56, 0.08, -1 - (warningProgress ?? 0)]
    case .strike: return [1, 0.085, 0.045, pulse]
    }
  }
}
