import Foundation

/// The tissue enum remains shared with aquatic forms. This extra tag links a
/// terrestrial sweep to a joint, air sac or rib instead of adding rigid meshes.
enum LandBone {
  case lung, leg, toe, vertebra, rib, crest

  var arrival: Int {
    switch self {
    case .lung: return 1
    case .leg, .toe: return 2
    case .vertebra, .rib, .crest: return 3
    }
  }

  func topology(_ high: Bool) -> (Int, Int) {
    switch self {
    case .leg: return high ? (22, 10) : (14, 7)
    case .toe: return high ? (9, 6) : (6, 4)
    case .lung: return high ? (14, 10) : (9, 7)
    case .vertebra: return high ? (7, 7) : (5, 5)
    case .rib, .crest: return high ? (10, 6) : (7, 4)
    }
  }

  func profile(_ t: Float) -> Float {
    let curve = sin(.pi * t)
    switch self {
    case .leg:
      let thigh = 0.63 * exp(-48 * (t - 0.20) * (t - 0.20))
      let calf = 0.33 * exp(-119 * (t - 0.61) * (t - 0.61))
      let pad = 0.36 * exp(-260 * (t - 0.93) * (t - 0.93))
      return pow(curve, 0.34) * (0.56 + thigh + calf + pad)
    case .toe:
      return pow(curve, 0.42) * (1.13 - 0.77 * t + 0.96 * exp(-142 * (t - 0.84) * (t - 0.84)))
    case .lung: return pow(curve, 0.55) * (1 + 0.11 * sin(27 * t))
    case .rib: return pow(curve, 0.42) * (1.23 - 0.62 * t)
    case .vertebra: return pow(curve, 0.31) * (1 + 0.15 * cos(13 * t))
    case .crest: return pow(curve, 0.72) * (1.53 - t)
    }
  }
}

struct LandPart: Equatable {
  let bone: LandBone
  let slot: Int
  let digit: Int
}

extension DNA {
  /// Preserve the entire aquatic organism, including acquired gene fusions.
  /// Only the new circuits are added on land. Re-entry into the sea is lossless.
  func landAnatomy(adaptation: Int, role: Species) -> [Tissue] {
    var parts = anatomy()
    guard adaptation > 0 else { return parts }
    func add(
      _ bone: LandBone, _ n: Int, _ start: V3, _ vector: V3,
      _ width: Float, _ height: Float, _ code: Float, digit: Int = 0
    ) {
      let phase = Float(n) * 0.83 + Float(digit)
      let tag = LandPart(bone: bone, slot: n, digit: digit)
      parts.append(Tissue(
        origin: start, extent: vector, width: width, thickness: height, pigment: code,
        phase: phase, axial: true, limb: tag))
    }
    for i in 0..<2 {
      let side: Float = i == 0 ? -1 : 1
      add(.lung, i, [side * 0.18, 0.13, -0.31], [side * 0.09, 0.02, 0.75],
          0.164, 0.216, 21)
    }
    guard adaptation > 1 else { return parts }
    for i in 0..<4 {
      let side: Float = i % 2 == 0 ? -1 : 1
      let front = i < 2
      let heavy: Float = role == .warden || role == .frenzy ? 0.047 : 0
      let girth = (front ? Float(0.126) : 0.156) + heavy + 0.009 * self[.shell]
      let hip = Gait.socket(i)
      let heel = V3(side * (front ? 0.94 : 1.09), -0.50, front ? -0.71 : 0.84)
      add(.leg, i, hip, heel - hip, girth, girth * 0.91, 22)
      // Broad feet for marsh grazers, fine toes for the dart, talons on hunters.
      let digits = role == .grazer || role == .dart ? [-1, 1] : [-1, 0, 1]
      for index in digits {
        let span: Float = role == .dart ? 0.031 : role == .grazer ? 0.053 : 0.044
        let toe = V3(side * 0.13 + Float(index) * 0.13, -0.064, -0.24)
        add(.toe, i, heel, toe, span, span * 0.72, 23, digit: index)
      }
    }
    guard adaptation > 2 else { return parts }
    for i in 0..<7 {
      let u = Float(i) / 6
      let z = -0.48 + u * 1.24
      let arc = sin(0.38 + 2.4 * u)
      let y = 0.195 + 0.124 * arc
      add(.vertebra, i, [0, y, z - 0.04], [0, 0.026, 0.25], 0.103, 0.084, 24)
      if i < 5 {
        for side: Float in [-1, 1] {
          add(.rib, i, [0, y, z + 0.01], [side * (0.42 + 0.04 * arc), -y, 0.15],
              0.047, 0.033, 24)
        }
      }
      if i > 0 && i < 6 {
        let sail: Float = role == .frenzy ? 0.46 : role == .warden ? 0.22 : 0.125
        add(.crest, i, [0, y, z], [0, 0.07 + sail * arc, 0.28], 0.038, 0.087, 25)
      }
    }
    return parts
  }
}
