import Foundation

extension World {
  // Save files from the first prototype have no complete timeline.
  // Never infer an ancestor from an unordered set of mutations.
  var imprint: Gene? {
    guard player.dna.total == 16, history.count == 16 else { return nil }
    return history.first
  }
}

extension Gene {
  var crest: String {
    [
      "Ali di marea", "Braccia nastriformi", "Raggiera", "Scudo lunare", "Archi di plasma",
      "Velo notturno", "Antenne a ventaglio", "Rosetta vitale",
    ][rawValue]
  }

  var pigment: V3 {
    [
      [0.08, 0.96, 1], [1, 0.38, 0.68], [1, 0.48, 0.14], [0.26, 0.59, 0.97],
      [0.62, 0.28, 1], [0.17, 0.94, 0.69], [1, 0.81, 0.26], [0.54, 1, 0.28],
    ][rawValue]
  }

  // Append, never reorder, for stable tissue matching through the final molt.
  var crown: [Tissue] {
    var parts = [Tissue]()
    for x: Float in [-1, 1] {
      func branch(
        _ organ: Organ, _ root: V3, _ end: V3, _ radius: Float, _ height: Float, _ dye: Float
      ) {
        let start = V3(root.x * x, root.y, root.z)
        parts.append(
          Tissue(
            origin: start, extent: V3(end.x * x, end.y, end.z) - start,
            width: radius, thickness: height, pigment: dye, phase: x + end.z * 3,
            axial: organ == .shell, jaw: organ == .tendril, organ: organ))
      }
      switch self {
      case .fin:
        branch(.fin, [0.28, 0.19, -0.24], [2.28, 0.15, 0.38], 0.62, 0.08, 0)
        branch(.streamer, [0.33, 0.3, -0.31], [2.18, 0.18, 0.15], 0.046, 0.045, 1)
      case .tendril:
        branch(.tendril, [0.22, 0.21, -0.43], [1.32, 0.24, -2.44], 0.15, 0.09, 0)
        branch(.tendril, [0.25, 0.15, -0.52], [1.69, 0.17, -1.73], 0.09, 0.07, 2)
      case .thorn:
        for i in -2...2 {
          let n = Float(i)
          branch(
            .spine, [0.23, 0.25, n * 0.14], [2.08 - n * n * 0.16, 0.33, n * 0.8], 0.14, 0.12, 4)
        }
      case .shell:
        branch(.shell, [0.14, 0.33, -0.56], [1.65, 0.14, 1.36], 0.7, 0.32, 0)
        branch(.shell, [0.16, 0.32, -0.62], [1.68, 0.12, 0.78], 0.31, 0.25, 3)
      case .volt:
        for i in 0..<3 {
          let n = Float(i)
          branch(
            .electrocyte, [0.21, 0.27, -0.4 + n * 0.29],
            [1.62 + n * 0.11, 0.33, -0.87 + n * 0.71], 0.16, 0.11, 5)
        }
      case .veil:
        branch(.veil, [0.3, 0.15, -0.32], [1.94, 0.21, 2.02], 0.74, 0.04, 6)
        branch(.veil, [0.12, 0.18, 0.33], [1.1, 0.1, 2.51], 0.52, 0.06, 0)
      case .antenna:
        for i in 0..<3 {
          let n = Float(i)
          branch(
            .sensory, [0.13 + n * 0.045, 0.19, -0.56],
            [0.29 + n * 0.75, 0.35, -2.21 + n * n * 0.3], 0.047, 0.05, 1)
        }
      case .repair:
        for i in -2...2 {
          let n = Float(i)
          branch(
            .gill, [0.23, 0.34, n * 0.14], [1.72 - n * n * 0.18, 0.55, n * 0.7], 0.25, 0.18, 7)
        }
      }
    }
    return parts
  }
}

extension World {
  /// Recover the last graft even when the menu has already drawn the adult skin.
  func growingParts(in parts: [Tissue]) -> Set<Int> {
    if player.action == .molt, player.dna.lastTrait != nil,
      let changes = player.dna.genome?.entries
    {
      var prior = player.dna
      prior.genome = Genome(Array(changes.dropLast()))
      let old = prior.anatomy() + (imprint?.crown ?? [])
      return Set(parts.indices.filter { !old.contains(parts[$0]) })
    }
    guard player.action == .molt, let last = history.last, player.dna[last] > 0 else { return [] }
    var prior = player.dna
    prior.ranks[last.rawValue] -= 1
    if last == .fin { prior.finPath = nil }
    let old = prior.anatomy()
    return Set(parts.indices.filter { !old.contains(parts[$0]) })
  }
}
