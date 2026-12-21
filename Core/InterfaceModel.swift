import Foundation

/// Pure display projections. The simulation remains authoritative for purchases.
enum MutationOffer: Equatable {
  case maxed
  case hunt(Int)
  case gather(Int)
  case available(Int)

  init(_ gene: Gene, dna: DNA, mass: Int, kills: Int, goal: Int) {
    let price = dna.price(gene)
    if dna[gene] >= 2 {
      self = .maxed
    } else if goal > kills {
      self = .hunt(goal - kills)
    } else if price > mass {
      self = .gather(price - mass)
    } else {
      self = .available(price)
    }
  }
  var ready: Bool {
    if case .available = self { return true }
    return false
  }
  var prompt: String {
    switch self {
    case .maxed: return "Grado massimo"
    case .hunt(let n): return n == 1 ? "Cattura un’altra preda" : "Cattura altre \(n) prede"
    case .gather(let n): return "Raccogli altra biomassa · \(n)"
    case .available(let n): return "Muta · \(n) biomassa"
    }
  }
}

struct LineageStep: Identifiable {
  let id: Int
  let gene: Gene
  let rank: Int
  let arrival: String?
  static func trace(_ genes: [Gene]) -> [Self] {
    var dna = DNA()
    return genes.enumerated().map { index, gene in
      let old = dna.stage
      dna.ranks[gene.rawValue] += 1
      return Self(
        id: index, gene: gene, rank: Int(dna[gene]), arrival: dna.stage > old ? dna.title : nil)
    }
  }
}

enum SwimStick {
  static let radius: Float = 44
  static let deadZone: Float = 4
  static func movement(_ p: V) -> V {
    let distance = p.length
    guard distance.isFinite, distance > deadZone else { return .zero }
    let power = min(1, (distance - deadZone) / (radius - deadZone))
    return p.unit * power
  }
}

extension Species {
  var displayName: String {
    switch self {
    case .genesis: "Genesi"
    case .grazer: "Filtratore"
    case .dart: "Freccia"
    case .stalker: "Cacciatore"
    case .warden: "Guardiano"
    case .frenzy: "Assalitore"
    case .siphon: "Sifone"
    }
  }
  var fieldNote: String {
    switch self {
    case .genesis: "La tua stirpe. La sua forma cambia con ogni mutazione."
    case .grazer: "Segue le sorgenti di cibo. Intercettalo vicino ai semi verdi."
    case .dart: "Nuota veloce grazie alle pinne. Tagliagli la strada con uno scatto."
    case .stalker: "I tentacoli lo aiutano a catturare prede distanti. Evita la presa."
    case .warden: "Difende il territorio con spine e corazza. Allontanati dal suo rifugio."
    case .frenzy: "Insegue le prede con accelerazioni e scariche. Conserva energia per la fuga."
    case .siphon: "I sensori individuano la preda da lontano. Evita il raggio della scarica."
    }
  }
}

/// Stay in the lighter profile briefly after overheating to avoid oscillating detail levels.
struct FrameGuide {
  private var recoveryEnd: TimeInterval = 0
  mutating func reduced(at now: TimeInterval, hot: Bool, lowPower: Bool) -> Bool {
    if hot { recoveryEnd = now + 30 }
    return lowPower || now < recoveryEnd
  }
}
