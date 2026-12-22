import Foundation

extension World {
  /// Only the travelling lineage can change its stage. The smaller residents
  /// walk with soft limbs. The warden and the alpha carry a rib cage.
  func amphibianStage(index: Int) -> Int? {
    guard let shore else { return nil }
    if index == 0 { return shore.adaptation }
    return animals[index].rank >= 3 ? 3 : 2
  }

  var changingStance: Bool { shore?.molting == true && player.transforming }

  var landGrowth: Float {
    guard changingStance else { return 1 }
    let u = min(1, max(0, player.progress * 1.25))
    return u * u * (3 - 2 * u)
  }

  func landBuds(in parts: [Tissue]) -> Set<Int> {
    guard let shore, changingStance else {
      return Set(growingParts(in: parts).filter { parts[$0].limb == nil })
    }
    return Set(parts.indices.filter { parts[$0].limb?.bone.arrival == shore.adaptation })
  }

  /// A single elevation function keeps the camera, mantle contacts and the
  /// roots of the grabbing tentacles in the same frame as the planted feet.
  func bodyY(_ i: Int, at time: Float) -> Float {
    guard let stage = amphibianStage(index: i) else {
      return 0.09 * sin(2 * time + Float(i))
    }
    let a = animals[i]
    let heights: [Float] = [0.37, 0.40, 0.615, 0.685]
    let lower = heights[max(0, stage - 1)]
    let growth: Float = i == 0 ? landGrowth : 1
    let level = lower + (heights[stage] - lower) * growth
    let drive = min(1, a.vel.length / max(1, a.dna.speed))
    let cadence = time * 10.1 + Float(i)
    let step = (0.008 + 0.029 * drive) * sin(cadence)
    let impulse: Float = a.action == .dash ? 0.11 : a.action == .bite ? -0.07 : 0
    let collapse = a.action == .death ? a.progress : 0
    let lift = level + step + impulse * sin(.pi * a.progress)
    return Shore.ground(at: a.pos) + a.size * (lift * (1 - collapse) + 0.16 * collapse)
  }
}
