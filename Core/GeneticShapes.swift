import Foundation

/// A graft is grown from its anatomical attachment, mirrored around the spine.
/// All geometry joins the same sweep buffer and follows the original spinal warp.
private struct GraftShape {
  let role: Organ
  let root: V3
  let end: V3
  let radius: Float
  let depth: Float
  let pigment: Float

  init(_ role: Organ, _ root: V3, _ end: V3, _ radius: Float, _ depth: Float, _ pigment: Float) {
    self.role = role
    self.root = root
    self.end = end
    self.radius = radius
    self.depth = depth
    self.pigment = pigment
  }

  func pair(_ fusion: Synthesis? = nil, into parts: inout [Tissue]) {
    for side: Float in [-1, 1] {
      let mirror = V3(side, 1, 1)
      let origin = root * mirror
      let length = end * mirror - origin
      let offset = side * 0.79 + 3 * root.z + end.x
      parts.append(
        Tissue(
          origin: origin, extent: length, width: radius, thickness: depth,
          pigment: pigment, phase: offset, axial: role == .shell,
          jaw: role == .mandible || role == .tendril, organ: role, synthesis: fusion))
    }
  }
}

extension DNA {
  func sproutTraits(into tissues: inout [Tissue]) {
    guard let genome else { return }
    for entry in genome.entries { entry.trait.shape.pair(into: &tissues) }
    for synthesis in genome.syntheses { synthesis.shape.pair(synthesis, into: &tissues) }
  }
}

extension Trait {
  fileprivate var shape: GraftShape {
    switch self {
    // Caudal vanes vs broad lateral rudders.
    case .foil: return .init(.fin, [0.09, 0.12, 0.46], [0.54, 0.23, 1.66], 0.20, 0.064, 2)
    case .keel: return .init(.keel, [0.10, 0.14, 0.05], [0.34, 0.42, 1.29], 0.12, 0.10, 3)
    case .afterburner:
      return .init(.electrocyte, [0.09, 0.14, 0.27], [0.42, 0.21, 1.93], 0.109, 0.093, 5)
    case .fan: return .init(.veil, [0.23, 0.14, -0.36], [1.32, 0.25, 0.78], 0.35, 0.045, 6)
    case .rudder: return .init(.fin, [0.18, -0.09, 0.32], [1.15, -0.07, 1.49], 0.22, 0.069, 2)
    case .slipstream:
      return .init(.streamer, [0.13, 0.12, 0.28], [0.87, 0.19, 2.24], 0.076, 0.048, 1)
    // Frontal jaw reinforcement vs light filtering arms.
    case .sucker:
      return .init(.mandible, [0.18, 0.09, -0.58], [0.54, 0.15, -1.23], 0.101, 0.105, 7)
    case .ligature:
      return .init(.tendril, [0.22, 0.06, -0.46], [0.74, 0.25, -1.66], 0.095, 0.065, 2)
    case .maw: return .init(.mandible, [0.22, 0.10, -0.4], [0.22, 0.26, -1.38], 0.14, 0.12, 4)
    case .lash: return .init(.tendril, [0.24, 0.06, -0.31], [1.08, -0.11, -2.14], 0.055, 0.050, 1)
    case .silk: return .init(.streamer, [0.23, -0.07, -0.30], [1.21, 0.04, -1.38], 0.06, 0.038, 1)
    case .net: return .init(.veil, [0.24, 0.08, -0.31], [1.01, 0.02, -1.58], 0.24, 0.036, 6)
    // Recurved flanking barbs vs forward ramming lances.
    case .quill: return .init(.spine, [0.27, 0.12, 0.08], [0.93, 0.43, 0.52], 0.117, 0.08, 4)
    case .barb: return .init(.spine, [0.27, 0.09, 0.21], [0.76, 0.31, 1.01], 0.12, 0.09, 4)
    case .venom:
      return .init(.electrocyte, [0.29, 0.20, 0.02], [0.69, 0.43, 0.64], 0.134, 0.085, 7)
    case .caltrop: return .init(.spine, [0.28, 0.10, -0.25], [0.94, 0.37, -0.79], 0.092, 0.08, 3)
    case .splinter: return .init(.spine, [0.28, 0.13, -0.38], [0.79, 0.41, -1.10], 0.089, 0.09, 1)
    case .lance: return .init(.spine, [0.18, 0.11, -0.47], [0.56, 0.31, -1.69], 0.116, 0.085, 4)
    // Dorsal bracing vs lateral pressure bladders.
    case .plating: return .init(.shell, [0.19, 0.26, -0.39], [0.70, 0.41, 0.68], 0.27, 0.108, 3)
    case .rivet: return .init(.gill, [0.26, 0.22, -0.27], [0.67, 0.51, 0.43], 0.069, 0.065, 1)
    case .vault: return .init(.shell, [0.15, 0.25, 0.13], [0.44, 0.52, 1.11], 0.30, 0.18, 3)
    case .chamber: return .init(.gill, [0.27, 0.11, -0.35], [0.67, 0.24, 0.29], 0.17, 0.161, 2)
    case .scale: return .init(.shell, [0.22, 0.16, 0.25], [0.89, 0.27, 0.78], 0.19, 0.106, 4)
    case .prism: return .init(.gill, [0.27, 0.18, -0.11], [1.02, 0.34, 0.32], 0.15, 0.14, 5)
    // Flash channels along the upper flank vs paired posterior capacitors.
    case .capacitor:
      return .init(.electrocyte, [0.19, 0.23, -0.45], [0.72, 0.34, -0.07], 0.136, 0.10, 5)
    case .relay: return .init(.sensory, [0.21, 0.22, -0.36], [1.16, 0.39, -0.59], 0.064, 0.052, 5)
    case .storm:
      return .init(.streamer, [0.25, 0.19, -0.09], [1.75, 0.48, -0.41], 0.106, 0.063, 5)
    case .coil: return .init(.gill, [0.19, 0.19, 0.22], [0.43, 0.32, 0.88], 0.123, 0.082, 1)
    case .spark:
      return .init(.electrocyte, [0.19, 0.23, 0.08], [0.56, 0.37, 0.78], 0.09, 0.081, 5)
    case .corona: return .init(.streamer, [0.16, 0.16, 0.33], [1.17, 0.39, 1.64], 0.107, 0.051, 5)
    // Transparent fans vs conspicuous decoy eyes on the tail.
    case .diffuser: return .init(.veil, [0.24, 0.23, -0.48], [0.98, 0.29, 0.25], 0.25, 0.043, 6)
    case .shadow: return .init(.veil, [0.23, 0.20, -0.05], [1.17, 0.27, 1.05], 0.33, 0.041, 6)
    case .eclipse: return .init(.veil, [0.18, 0.21, 0.27], [1.21, 0.43, 1.93], 0.46, 0.044, 6)
    case .decoy: return .init(.iris, [0.16, 0.15, 0.27], [0.43, 0.34, 0.71], 0.14, 0.13, 4)
    case .mirage: return .init(.veil, [0.17, 0.12, 0.14], [0.89, 0.18, 1.50], 0.30, 0.038, 6)
    case .wisp: return .init(.sensory, [0.11, 0.14, 0.52], [0.56, 0.42, 1.64], 0.068, 0.064, 1)
    // Rostral ocelli vs sensory cilia laid against the current.
    case .lens: return .init(.iris, [0.22, 0.22, -0.42], [0.48, 0.37, -0.71], 0.128, 0.093, 5)
    case .beacon:
      return .init(.sensory, [0.20, 0.24, -0.36], [0.52, 0.67, -1.11], 0.075, 0.061, 4)
    case .spectrum:
      return .init(.sensory, [0.20, 0.24, -0.33], [0.84, 0.42, -1.65], 0.056, 0.071, 5)
    case .scent:
      return .init(.sensory, [0.17, -0.04, -0.52], [0.74, 0.02, -1.28], 0.047, 0.045, 7)
    case .radar: return .init(.sensory, [0.26, 0.04, -0.11], [1.45, 0.31, -0.29], 0.056, 0.060, 1)
    case .reflex: return .init(.sensory, [0.26, 0.11, 0.24], [1.41, 0.22, 0.97], 0.064, 0.048, 7)
    // Regrowing branchlets vs rounded energy reservoirs.
    case .suture: return .init(.gill, [0.16, 0.15, 0.16], [0.43, 0.44, 0.77], 0.084, 0.063, 7)
    case .graft: return .init(.gill, [0.18, 0.18, 0.03], [0.74, 0.51, 0.38], 0.076, 0.089, 7)
    case .renewal: return .init(.gill, [0.21, 0.17, 0.23], [0.92, 0.56, 0.85], 0.135, 0.081, 7)
    case .pouch: return .init(.gill, [0.21, 0.07, 0.12], [0.51, 0.12, 0.81], 0.168, 0.131, 7)
    case .filter: return .init(.gill, [0.28, 0.08, -0.13], [0.76, 0.12, 0.43], 0.123, 0.121, 2)
    case .symbiont:
      return .init(.electrocyte, [0.23, 0.12, 0.31], [0.55, 0.33, 1.18], 0.138, 0.145, 7)
    }
  }
}

extension Synthesis {
  fileprivate var shape: GraftShape {
    switch self {
    case .whip: return .init(.tendril, [0.22, 0.18, -0.43], [1.25, 0.18, -2.25], 0.089, 0.072, 8)
    case .guardPlate:
      return .init(.shell, [0.31, 0.19, -0.19], [1.44, 0.51, 0.26], 0.26, 0.115, 9)
    case .phantom: return .init(.veil, [0.26, 0.23, -0.18], [1.76, 0.37, 1.62], 0.46, 0.036, 10)
    case .forager:
      return .init(.tendril, [0.28, -0.02, -0.15], [1.43, 0.02, -0.96], 0.069, 0.068, 11)
    case .turbine: return .init(.fin, [0.09, 0.13, 0.43], [0.57, 0.24, 2.03], 0.23, 0.08, 12)
    }
  }

  func flex(
    _ p: inout V3, _ side: Float, _ time: Float, _ t: Float,
    _ action: Motion, _ beat: Float, _ seed: V3?
  ) {
    switch self {
    case .whip:
      let lash: Float = action == .bite ? beat : 0
      p.x += side * t * (0.18 + 0.36 * lash) * sin(10 * time - 8 * t)
      p.z -= 0.23 * t * lash
    case .guardPlate:
      let guardLift: Float = action == .hit ? beat : 0
      p.y += t * (0.29 * guardLift + 0.05 * sin(time * 4))
      p.z -= 0.38 * t * guardLift
    case .phantom:
      let spread: Float = action == .idle || action == .swim ? 1 : 0.2
      p.x += side * t * spread * (0.13 + 0.12 * sin(time * 4 - 9 * t))
      p.y += t * spread * 0.24 * sin(time * 4 - 6 * t)
    case .forager:
      if let seed, side * seed.x >= 0 {
        p += (seed - p) * (t * t)
        p.y += 0.29 * sin(Float.pi * t)
      } else {
        p.z += t * 0.22 * cos(4 * time + side * 2 - 7 * t)
        p.y += t * 0.14 * sin(7 * time + side * 2)
      }
    case .turbine:
      let impulse: Float = action == .dash ? beat : 0
      p.z += 0.28 * t * impulse
      p.x += t * side * (0.1 + impulse * 0.21) * cos(9 * time - t * 6)
    }
  }
}
