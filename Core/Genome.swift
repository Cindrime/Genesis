import Foundation

/// Raw IDs are stable in archives. Two exclusive tracks of three grafts per organ.
enum Trait: Int, Codable, Hashable, CaseIterable, Identifiable {
  case foil, keel, afterburner, fan, rudder, slipstream
  case sucker, ligature, maw, lash, silk, net
  case quill, barb, venom, caltrop, splinter, lance
  case plating, rivet, vault, chamber, scale, prism
  case capacitor, relay, storm, coil, spark, corona
  case diffuser, shadow, eclipse, decoy, mirage, wisp
  case lens, beacon, spectrum, scent, radar, reflex
  case suture, graft, renewal, pouch, filter, symbiont

  var id: Int { rawValue }
  var family: Gene { Gene(rawValue: rawValue / 6)! }
  var branch: Int { (rawValue / 3) % 2 }
  var tier: Int { rawValue % 3 + 1 }
  var cost: Int { family.cost + [3, 10, 19][tier - 1] }
  var minimumRank: Int { [1, 3, 5][tier - 1] }
  var parent: Trait? { tier == 1 ? nil : Trait(rawValue: rawValue - 1) }

  static func tree(for gene: Gene) -> [Trait] {
    allCases.filter { $0.family == gene }
  }
  var track: String {
    [
      "Spinta", "Virata", "Presa", "Filtrazione", "Difesa", "Duello",
      "Fortino", "Profondità", "Arco", "Risparmio", "Ombra", "Diversivo",
      "Visione", "Istinto", "Ricrescita", "Riserva",
    ][rawValue / 3]
  }
  var name: String {
    [
      "Lama", "Carena", "Postbruciatore", "Ventaglio", "Timone", "Deriva",
      "Ventosa", "Legaccio", "Fauce", "Frusta", "Seta", "Rete",
      "Aculeo", "Arpione", "Veleno", "Tribolo", "Scheggia", "Lancia",
      "Piastre", "Rivetto", "Volta", "Camera", "Scaglia", "Prisma",
      "Condensatore", "Relè", "Tempesta", "Bobina", "Scintilla", "Corona",
      "Diffusore", "Penombra", "Eclissi", "Finto occhio", "Miraggio", "Fuoco fatuo",
      "Lente", "Faro", "Spettro", "Olfatto", "Sonar", "Riflesso",
      "Sutura", "Innesto", "Rinnovo", "Sacca", "Filtro", "Simbionte",
    ][rawValue]
  }

  /// Short Italian copy for the two-column lab. Effects apply only to the bearer.
  var effect: String {
    switch self {
    case .foil: return "+0,55 velocità · −0,5 agilità"
    case .keel: return "Scatto −4 energia · +5% danni subiti"
    case .afterburner: return "Scatto più lungo di 0,18 s · recupero +0,3 s"
    case .fan: return "+1,5 agilità · −0,18 velocità"
    case .rudder: return "Giro più rapido · scatto più corto di 0,04 s"
    case .slipstream: return "Recupero scatto −0,36 s · costo +3"
    case .sucker: return "Trazione +40% · −0,12 velocità"
    case .ligature: return "Presa +0,34 s · attacco +1 energia"
    case .maw: return "Morso +7 su preda trattenuta · −0,5 agilità"
    case .lash: return "Presa +0,28 per tentacolo · morso −2"
    case .silk: return "Raccolta +0,3 · −0,12 velocità"
    case .net: return "Attira i semi entro 2,1 · consumo +0,14/s"
    case .quill: return "Contrattacco +25% · −0,45 agilità"
    case .barb: return "Contrattacco respinge di più · morso −1"
    case .venom: return "Contrattacco avvelena per 2 s · consumo +0,1/s"
    case .caltrop: return "Carica +0,35 di portata · −0,15 velocità"
    case .splinter: return "Morso +3 · +5% danni subiti"
    case .lance: return "Carica piena +9 danni · attacco +2 energia"
    case .plating: return "−12% danni subiti · −0,2 velocità"
    case .rivet: return "−40% spinta subita · −0,45 agilità"
    case .vault: return "−24% danni sotto 35 salute · scatto +3 energia"
    case .chamber: return "Profondità sicura +20 m · morso −1"
    case .scale: return "−55% danni da calore · scatto +2 energia"
    case .prism: return "−30% danni da titani · −0,18 velocità"
    case .capacitor: return "Scarica +4 danni · attacco +2 energia"
    case .relay: return "Scarica a catena +1,2 di portata · morso −1"
    case .storm: return "Arco da 55% carica e +7 danni · recupero +0,1 s"
    case .coil: return "Attacco −3 energia · scarica −2 danni"
    case .spark: return "Recupero attacco −0,08 s · morso −1"
    case .corona: return "Scarica +0,58 di portata · consumo +0,13/s"
    case .diffuser: return "Ai nemici sembri più distante · morso −1"
    case .shadow: return "Invisibile quasi fermo · consumo +0,1/s"
    case .eclipse: return "Agguato invisibile +8 danni · −0,2 velocità"
    case .decoy: return "Schivata +0,09 s · scatto +2 energia"
    case .mirage: return "Invisibile nello scatto · recupero +0,12 s"
    case .wisp: return "Scatto confonde i nemici vicini · costo +4"
    case .lens: return "Vista +1,25 · consumo +0,08/s"
    case .beacon: return "Vista +1,8 · più visibile ai nemici"
    case .spectrum: return "Limita l’oscurità · attacco +1 energia"
    case .scent: return "Raccolta +0,25 · morso −1"
    case .radar: return "Avviso sorgenti a 0,9 s · scatto +1 energia"
    case .reflex: return "Carica in 0,56 s · consumo +0,14/s"
    case .suture: return "Cura +0,8/s · usa più energia"
    case .graft: return "Pinne e braccia ricrescono il 70% più in fretta · agilità −0,4"
    case .renewal: return "Cura sotto 35 salute +2/s · usa più energia"
    case .pouch: return "Seme +5 energia · −0,13 velocità"
    case .filter: return "Veleno dimezzato · morso −1"
    case .symbiont: return "Seme cura 4 salute · consumo +0,12/s"
    }
  }
}

enum Synthesis: Int, CaseIterable, Hashable {
  case whip, guardPlate, phantom, forager, turbine

  var pair: (Gene, Gene) {
    switch self {
    case .whip: return (.volt, .tendril)
    case .guardPlate: return (.shell, .thorn)
    case .phantom: return (.veil, .antenna)
    case .forager: return (.repair, .tendril)
    case .turbine: return (.fin, .volt)
    }
  }
  var name: String {
    [
      "Fruste bioelettriche", "Corazza a risonanza", "Predatore invisibile",
      "Appendici autonome", "Propulsione elettroimpulsiva",
    ][rawValue]
  }
  var effect: String {
    [
      "La presa stordisce più a lungo.", "Le piastre amplificano il contrattacco.",
      "Rimani invisibile nuotando piano.", "Due braccia attirano i semi.",
      "La pinna elettrica accelera lo scatto.",
    ][rawValue]
  }
}

/// Save only the purchase ledger. Derive fast lookup, anatomy and bonuses from it,
/// so a corrupt or older archive cannot inject an inconsistent stat multiplier.
final class Genome: Codable, Hashable, Sendable {
  struct Graft: Codable, Hashable {
    let trait: Trait
    let after: Int
  }

  let entries: [Graft]
  let syntheses: [Synthesis]
  let effects: Phenotype
  private let bits: UInt64

  init?(_ entries: [Graft]) {
    guard !entries.isEmpty, entries.count <= 24 else { return nil }
    var seen: UInt64 = 0
    var rank = 0
    var families = Set<Gene>()
    var effects = Phenotype()
    for entry in entries {
      let trait = entry.trait
      guard (max(rank, trait.minimumRank)...16).contains(entry.after) else { return nil }
      rank = entry.after
      let bit = UInt64(1) << trait.rawValue
      guard seen & bit == 0 else { return nil }
      if let previous = trait.parent {
        guard seen & (UInt64(1) << previous.rawValue) != 0 else { return nil }
      } else {
        guard families.insert(trait.family).inserted else { return nil }
      }
      effects.adopt(trait)
      seen |= bit
    }
    let fusions = Synthesis.allCases.filter {
      families.contains($0.pair.0) && families.contains($0.pair.1)
    }
    for fusion in fusions { effects.fuse(fusion) }
    self.entries = entries
    self.syntheses = fusions
    self.bits = seen
    self.effects = effects
  }

  func has(_ trait: Trait) -> Bool { bits & (UInt64(1) << trait.rawValue) != 0 }

  static func == (lhs: Genome, rhs: Genome) -> Bool {
    lhs === rhs || lhs.entries == rhs.entries
  }
  func hash(into hasher: inout Hasher) { hasher.combine(entries) }

  convenience init(from decoder: Decoder) throws {
    let container = try decoder.singleValueContainer()
    let ledger = try container.decode([Graft].self)
    guard let valid = Genome(ledger) else {
      throw DecodingError.dataCorruptedError(
        in: container, debugDescription: "Invalid graft sequence")
    }
    self.init(valid.entries)!
  }
  func encode(to encoder: Encoder) throws {
    var container = encoder.singleValueContainer()
    try container.encode(entries)
  }
}

extension DNA {
  var dashPrice: Float { 14 + self[.fin] * 3 + phenotype.dashCost }
  var specializations: [Trait] { genome?.entries.map(\.trait) ?? [] }
  var syntheses: [Synthesis] { genome?.syntheses ?? [] }
  var lastTrait: Trait? {
    guard let last = genome?.entries.last, last.after == total else { return nil }
    return last.trait
  }
  var phenotype: Phenotype { genome?.effects ?? Phenotype.neutral }

  func validTraits(history: [Gene]? = nil) -> Bool {
    guard let genome else { return true }
    guard ranks.count == 8 else { return false }
    for entry in genome.entries {
      let needed = entry.trait.tier == 3 ? 2 : 1
      guard entry.after <= total, ranks[entry.trait.family.rawValue] >= needed else { return false }
      if let history, history.count == total {
        let had = history.prefix(entry.after).filter { $0 == entry.trait.family }.count
        if had < needed { return false }
      }
    }
    return true
  }
}

struct TraitOffer {
  let prompt: String
  let ready: Bool
  let previewable: Bool

  init(_ trait: Trait, world: World) {
    let dna = world.player.dna
    let family = trait.family
    let installed = dna.specializations
    let block: String?
    if world.dead {
      block = "Ciclo interrotto"
    } else if installed.contains(trait) {
      block = "Attivo"
    } else if dna[family] < 1 {
      block = "Sviluppa " + family.name
    } else if installed.contains(where: { $0.family == family && $0.branch != trait.branch }) {
      block = "Ramo alternativo escluso"
    } else if let parent = trait.parent, !installed.contains(parent) {
      block = "Prima sviluppa " + parent.name
    } else if trait.tier == 3 && dna[family] < 2 {
      block = "Serve " + family.name + " II"
    } else if dna.total < trait.minimumRank {
      block = "Servono \(trait.minimumRank) gradi di base"
    } else {
      block = nil
    }
    previewable = block == nil
    ready = previewable && world.mass >= trait.cost
    if let block {
      prompt = block
    } else if !ready {
      prompt = "Raccogli altra biomassa · \(trait.cost - world.mass)"
    } else {
      prompt = "Innesta · \(trait.cost) biomassa"
    }
  }
}

extension World {
  func offer(_ trait: Trait) -> TraitOffer { TraitOffer(trait, world: self) }

  @discardableResult
  private mutating func install(_ trait: Trait) -> Bool {
    var entries = player.dna.genome?.entries ?? []
    entries.append(.init(trait: trait, after: player.dna.total))
    guard let next = Genome(entries) else { return false }
    animals[0].dna.genome = next
    animals[0].play(.molt, 1.6)
    return true
  }

  @discardableResult
  mutating func specialize(_ trait: Trait) -> Bool {
    guard offer(trait).ready, install(trait) else { return false }
    mass -= trait.cost
    return true
  }

  func traitProjection(_ trait: Trait, fraction: Float) -> World? {
    guard fraction.isFinite, fraction > 0, offer(trait).previewable else { return nil }
    var copy = self
    guard copy.install(trait) else { return nil }
    if fraction >= 1 {
      copy.animals[0].play(.idle, 1)
    } else {
      copy.animals[0].remaining = (1 - 0.8 * fraction) * copy.player.duration
    }
    return copy
  }
}

extension World {
  /// Only test the next available tier in each family. Both branches cost the same.
  var hasAffordableTrait: Bool {
    let dna = player.dna
    guard !dead, dna.total > 0 else { return false }
    for family in Gene.allCases where dna[family] > 0 {
      let last = dna.genome?.entries.last { $0.trait.family == family }?.trait
      if last?.tier == 3 { continue }
      let next = last.map { $0.rawValue + 1 } ?? (family.rawValue * 6)
      if let trait = Trait(rawValue: next), mass >= trait.cost, dna.total >= trait.minimumRank,
        trait.tier < 3 || dna[family] == 2
      {
        return true
      }
    }
    return false
  }

  /// Pick the first legal preview. A completed branch opens on its terminal organ.
  func focusTrait(for family: Gene) -> Trait {
    let tree = Trait.tree(for: family)
    return tree.first(where: { offer($0).previewable })
      ?? player.dna.specializations.last(where: { $0.family == family }) ?? tree[0]
  }
}

extension DNA {
  /// A synthesis can unlock at most once, on purchase of the second family's first graft.
  func unlocks(_ trait: Trait) -> [Synthesis] {
    guard trait.tier == 1 else { return [] }
    let installed = specializations
    let family = trait.family
    guard !installed.contains(where: { $0.family == family }) else { return [] }
    return Synthesis.allCases.filter { fusion in
      let (a, b) = fusion.pair
      return (family == a && installed.contains { $0.family == b })
        || (family == b && installed.contains { $0.family == a })
    }
  }
}
