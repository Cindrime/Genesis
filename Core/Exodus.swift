import Foundation

/// The chapter is a projection of the simulation. No parallel quest flags,
/// no claim button and no way to collect the same milestone twice.
enum Chapter: Int, CaseIterable {
  case birth, growth, apex, giants, surface, passage, lungs, alpha, roots, exodus, victory
  var title: String {
    switch self {
    case .birth: return "Il primo battito"
    case .growth: return "Una forma per vivere"
    case .apex: return "Oltre il branco"
    case .giants: return "Le quattro voci"
    case .surface: return "La risalita"
    case .passage: return "La soglia"
    case .lungs: return "Il primo respiro"
    case .alpha: return "Il custode"
    case .roots: return "Un posto per nascere"
    case .exodus: return "La grande schiusa"
    case .victory: return "Due nuove colonie"
    }
  }
  var goal: String {
    switch self {
    case .birth: return "Segui i semi verdi. Con 4 biomasse puoi sviluppare pinne o sensori."
    case .growth: return "Raggiungi 5 gradi. Completa 2 prove degli organi oppure cattura 2 prede."
    case .apex: return "Raggiungi 9 gradi. Completa 4 prove oppure cattura 5 prede in totale."
    case .giants: return "Incontra i titani a 44, 85, 123 e 164 m. I patti sono facoltativi."
    case .surface: return "Torna vivo nella Culla sotto i 10 m di profondità."
    case .passage: return "Nella Culla, a meno di 10 m, premi Emergi."
    case .lungs:
      return
        "Sviluppa polmoni, arti e scheletro. Raccogli 10 frutti, visita 3 pozze e caccia sulla riva."
    case .alpha: return "Sconfiggi l’Alfa a nord. Esci dall’anello prima dell’onda."
    case .roots: return "Resta al centro del nido per 3 secondi consecutivi."
    case .exodus:
      return
        "Porta un uovo dal nido a una pozza nord e un altro a sud. Difendi ciascuna per 3 s. Hai 22 s per il trasporto. Il carapace attenua la corrosione."
    case .victory:
      return
        "Le colonie ora ripristinano salute ed energia. Puoi tornare in mare e completare i patti rimasti."
    }
  }
}

/// One egg per trip. Every new clutch belongs to the island, including when
/// the traveller returns to the ocean. Moisture advances only on the island.
struct Clutch: Codable, Equatable {
  static let duration: Float = 22
  static let guardTime: Float = 3
  private(set) var guarding: Float = 0
  private(set) var pools: [Int] = []
  private(set) var moisture: Float = 0
  private(set) var finish: Int?
  var carrying: Bool { moisture > 0 }

  func accepts(_ i: Int) -> Bool {
    finish == nil && (pools.isEmpty ? (1...2) : (3...4)).contains(i)
  }

  func valid(_ land: Shore, tick: Int) -> Bool {
    land.settled && pools.count <= 2 && Set(pools).count == pools.count
      && pools.enumerated().allSatisfy { index, pool in
        (index == 0 ? (1...2) : (3...4)).contains(pool) && land.visited.contains(pool)
      }
      && (0..<Self.guardTime).contains(guarding) && (carrying || guarding == 0)
      && (0...Self.duration).contains(moisture)
      && (finish != nil) == (pools.count == 2)
      && (finish.map { !carrying && (0...tick).contains($0) } ?? true)
  }

  mutating func update(_ animal: Animal, tick: Int, dt: Float, sounds: inout [Sound]) {
    guard finish == nil, animal.hp > 0 else { return }
    let pos = animal.pos
    if let pool = Shore.pool(at: pos), carrying, accepts(pool) {
      guarding += dt
      guard guarding >= Self.guardTime else { return }
      guarding = 0
      pools.append(pool)
      moisture = 0
      if pools.count == 2 { finish = tick }
      sounds.append(.molt)
      return
    }
    guarding = 0
    if (pos - Shore.nest).length <= Shore.rootRadius {
      if !carrying { sounds.append(.feed) }
      moisture = Self.duration
      return
    }
    guard carrying else { return }
    let burn: Float = Shore.acid(at: pos) ? 7 / (1 + animal.dna[.shell]) : 0
    moisture = max(0, moisture - (1 + burn) * dt)
    if !carrying { sounds.append(.danger) }
  }
}

extension Shore {
  var brood: Clutch { clutch ?? Clutch() }
  func nextPool(from pos: V) -> Int? {
    poolsToSeed.min { (Self.pools[$0] - pos).length < (Self.pools[$1] - pos).length }
  }
  var poolsToSeed: [Int] { Self.pools.indices.filter { brood.accepts($0) } }
}

extension World {
  var chapter: Chapter {
    if let land = shore ?? dormantShore {
      if land.brood.finish != nil { return .victory }
      if land.settled { return .exodus }
      if land.adaptation < 3 { return .lungs }
      return land.alphaDefeated ? .roots : .alpha
    }
    if homecoming != nil { return .passage }
    switch player.dna.stage {
    case 0: return .birth
    case 1: return .growth
    case 2: return .apex
    default: return ocean.encounters.count < Titan.allCases.count ? .giants : .surface
    }
  }

  var journalPlace: String { onLand ? "Riva delle due lune" : ocean.biome.name }
  var menuPlace: String { onLand ? journalPlace : "\(Int(ocean.depth)) m" }

  static func pearlLabel(_ amount: Int) -> String {
    amount == 1 ? "1 perla" : "\(amount) perle"
  }

  var missionLine: String {
    if !onLand && dormantShore != nil && chapter != .victory {
      return canEmerge ? "Premi Emergi per tornare alla riva" : "Risali nella Culla a meno di 10 m"
    }
    switch chapter {
    case .birth: return mass < 4 ? "Segui i semi verdi · \(mass)/4" : "Sviluppa il primo organo"
    case .growth, .apex:
      let count = player.dna.total
      let level = chapter == .growth ? 5 : 9
      if count == level - 1 && kills < requiredKills {
        return "Prove \(mastery.total)/\(masteryGoal) oppure prede \(kills)/\(huntGoal)"
      }
      return "Gradi \(count)/\(level) · "
        + (chapter == .growth ? "Verso Predominio" : "Verso Apice")
    case .giants, .surface: return objective
    case .passage:
      return canEmerge ? "Premi Emergi · Cerca terra" : "Risali nella Culla a meno di 10 m"
    case .victory: return "Esodo compiuto · Esplorazione libera"
    default: return shoreObjective
    }
  }
}
