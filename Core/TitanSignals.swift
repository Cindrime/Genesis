import Foundation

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
    !windingUp && pulse > 0 && (point - pos).length < strikeRadius
  }

  func forecast(_ seconds: Float) -> V {
    var future = self
    future.age = min(kind.duration, age + max(0, seconds))
    return future.pos
  }

  var trailDuration: Float {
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
      return (player - pos).length < strikeRadius
        ? "L’Antico · Esci dal cerchio" : "L’Antico · Resta all’esterno"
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
