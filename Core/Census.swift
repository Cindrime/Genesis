import Foundation

/// Snapshot requested by the paused journal. A carrier counts once even at rank two.
struct Census: Equatable {
  static let traits: [Gene] = [.fin, .veil, .antenna, .shell]
  let living: Int
  let families: Int
  let oldestGeneration: Int
  let entries: Int
  let insulated: Int
  let favored: Gene?
  let carriers: [Gene: Int]

  init(_ world: World, only species: Species? = nil) {
    var ids = Set<UInt64>()
    var residents = 0
    var highest = 0
    var protected = 0
    var extra = [Gene: Int]()
    for animal in world.animals.dropFirst() where animal.hp > 0 {
      guard species == nil || species == animal.kind else { continue }
      residents += 1
      if let t = animal.temperament {
        ids.insert(t.lineage)
        highest = max(highest, t.generation)
        if t.insulation > 0 { protected += 1 }
      }
      let base = animal.kind.genome
      for gene in Self.traits where animal.dna[gene] > base[gene] {
        extra[gene, default: 0] += 1
      }
    }
    living = residents
    families = ids.count
    oldestGeneration = highest
    entries = world.ecology?.births ?? 0
    insulated = protected
    favored = world.ocean.biome.favoredTrait
    carriers = extra
  }

  var fieldAdvice: String {
    switch favored {
    case .veil:
      return
        "Nella foresta il mimetismo favorisce la fuga. Sviluppa i sensori per seguire le prede."
    case .shell: return "Qui si diffondono i carapaci. Carica l’affondo per colpire più forte."
    case .antenna:
      return "Nel buio i sensori estendono la caccia. Usa il mimetismo per passare inosservato."
    case .fin: return "Le pinne danno un vantaggio tra i vortici. Intercetta le prede in curva."
    default:
      return
        "Nella Culla nessun organo è favorito. La tua caccia può cambiare le prossime generazioni."
    }
  }
}
