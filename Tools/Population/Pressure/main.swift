import Foundation

// Stress a single family without births from other donors. Change pressure in blocks.
print("biome,species,births,insulatedAfterTwo,veilOrFinAfterChase")
for biome in Biome.allCases {
  for species in Species.allCases where species != .genesis {
    let base = species.genome
    var insulated = 0
    var escaped = 0
    var births = 0
    for seed in 4026...4057 {
      var pool = Ecology(seed: UInt64(seed))
      var parent = pool.offspring(kind: species, at: .zero, parent: nil, biome: biome)
      let lineage = parent.temperament!.lineage
      for generation in 1...96 {
        let phase = (generation - 1) % 12
        pool.shockPressure = phase < 2 ? 1 : 0
        pool.chasePressure = (2..<4).contains(phase) ? 1 : 0
        let child = pool.offspring(kind: species, at: .zero, parent: parent, biome: biome)
        let traits = child.temperament!
        precondition(
          child.kind == species && traits.lineage == lineage && traits.generation == generation)
        precondition(traits.valid && traits.fearRemaining == 0 && child.wounds == nil)
        precondition(child.dna.total <= base.total + 2 && child.energy == 72)
        precondition(traits.insulation <= 0.35 * child.dna[.shell])
        for g in Gene.allCases { precondition((base[g]...2).contains(child.dna[g])) }
        if phase == 1 {
          precondition(child.dna[.shell] == 2 && abs(child.shockFactor - 0.3) < 0.001)
          insulated += 1
        }
        if phase == 3 {
          precondition(child.dna[.veil] > base[.veil] || child.dna[.fin] > base[.fin])
          escaped += 1
        }
        parent = child
        births += 1
      }
    }
    print("\(biome.rawValue),\(species.rawValue),\(births),\(insulated),\(escaped)")
  }
}
