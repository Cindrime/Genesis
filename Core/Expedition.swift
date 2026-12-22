import Foundation

/// A route through the ocean without changing the open-ended survival rules.
struct Homecoming: Codable, Equatable {
  let tick: Int
  let dna: DNA
  let depth: Float
  let kills: Int
}

extension World {
  var objective: String {
    if onLand { return shoreObjective }
    if homecoming != nil { return "Ciclo compiuto · Esplorazione libera" }
    if dead { return "Ciclo interrotto" }
    switch player.dna.stage {
    case 0: return "Assimila quattro semi e sviluppa il primo organo."
    case 1: return "Raggiungi Predominio con cinque gradi e due catture."
    case 2: return "Raggiungi Apice con nove gradi e cinque catture."
    default: break
    }
    let sea = ocean
    if let target = Biome.allCases.first(where: { zone in
      guard let guardian = zone.guardian else { return false }
      return !sea.encounters.contains(guardian)
    }) {
      if target == sea.biome { return "Resta nel bioma finché compare il titano." }
      let direction = target.rawValue > sea.biome.rawValue ? "Scendi" : "Risali"
      let depth = [0, 44, 85, 123, 164][target.rawValue]
      let hint =
        Float(depth) > safeDepth ? " Sviluppa il carapace per resistere alla pressione." : ""
      return "\(direction) a \(depth) m · \(target.name)." + hint
    }
    return "Torna vivo nella Culla, a meno di dieci metri di profondità."
  }

  mutating func recordReturn() -> Bool {
    guard homecoming == nil, !dead, player.dna.stage == 3, let sea = abyss, sea.depth < 10,
      sea.encounters.count == Titan.allCases.count
    else { return false }
    homecoming = Homecoming(tick: tick, dna: player.dna, depth: sea.deepest, kills: kills)
    return true
  }
}
