extension World {
  /// Reconstruct only the anatomy and pose. The habitat is the current one and the returned
  /// value is for display, never to be saved or substituted for the live run.
  func ancestor(_ step: Int) -> World? {
    guard let hero = animals.first, hero.kind == .genesis,
      hero.dna.ranks.count == Gene.allCases.count,
      hero.dna.ranks.allSatisfy({ (0...2).contains($0) }),
      (hero.dna[.fin] == 2) == (hero.dna.finPath != nil),
      history.count == hero.dna.total, (0...history.count).contains(step)
    else { return nil }

    // Reject partial timelines even if a damaged save happens to have the right length.
    var remaining = hero.dna.ranks
    var genome = DNA()
    for (index, gene) in history.enumerated() {
      guard remaining[gene.rawValue] > 0 else { return nil }
      remaining[gene.rawValue] -= 1
      if index < step { genome.ranks[gene.rawValue] += 1 }
    }
    if let traits = hero.dna.genome {
      guard hero.dna.validTraits(history: history) else { return nil }
      genome.genome = Genome(traits.entries.filter { $0.after <= step })
    }
    if genome[.fin] == 2 { genome.finPath = hero.dna.finPath }

    var exhibit = self
    // Historical genomes do not store the time of a titan encounter.
    exhibit.abyss?.symbionts = nil
    exhibit.abyss?.giant = nil
    exhibit.mutations = Array(history.prefix(step))
    exhibit.animals[0] = Animal(.genesis, hero.pos)
    exhibit.animals[0].dna = genome
    exhibit.cancelCharge()
    exhibit.predatorGrip = nil
    exhibit.focusLeft = nil
    exhibit.heldPrey = nil
    exhibit.defeat = nil
    exhibit.homecoming = nil
    exhibit.threats = false
    return exhibit
  }

  /// Real stage entries and the final crest, expressed in the same units as the slider.
  var lineageMilestones: [Int] {
    guard ancestor(history.count) != nil else { return [] }
    let entries = LineageStep.trace(history).compactMap { $0.arrival == nil ? nil : $0.id + 1 }
    return [0] + entries + (imprint == nil ? [] : [history.count])
  }
}
