import Foundation

/// One trial per organ per life. Progress comes from the simulation, never from
/// the shop, a mutation preview, or elapsed wall time.
extension Gene {
  var trial: String {
    switch self {
    case .fin: return "Raccogli 3 semi mentre scatti"
    case .tendril: return "Colpisci 2 volte oltre la portata del morso con i tentacoli"
    case .thorn: return "Ferisci un assalitore con le spine"
    case .shell: return "Raccogli 3 semi a 40 m o più"
    case .volt: return "Ferisci 2 bersagli con una sola scarica"
    case .veil: return "Raccogli 2 semi entro 5 m da un predatore senza mordere"
    case .antenna: return "Segui sul sonar un predatore visibile oltre 6 m per 5 s totali"
    case .repair: return "Rigenera 12 salute in mare senza usare dosi"
    }
  }
  var quota: Int {
    switch self {
    case .fin, .shell: return 3
    case .tendril, .veil: return 2
    case .thorn, .volt: return 1
    case .antenna: return 50  // 10 Hz samples
    case .repair: return 12
    }
  }
}

struct Mastery: Codable, Equatable {
  private(set) var progress = Array(repeating: 0, count: Gene.allCases.count)
  private(set) var healing: Float = 0
  var spent = 0
  var tracked: Gene?
  var last: Gene?
  var completedAt: Int?

  func count(_ g: Gene) -> Int { progress[g.rawValue] }
  func earned(_ g: Gene) -> Bool { count(g) == g.quota }
  var total: Int { Gene.allCases.filter(earned).count }

  mutating func record(_ g: Gene, tick: Int, recovered: Float) {
    if g == .repair {
      healing = min(Float(g.quota), healing + max(0, recovered))
      progress[g.rawValue] = Int(healing)
    } else {
      progress[g.rawValue] += 1
    }
    if earned(g) {
      last = g
      completedAt = tick
      if tracked == g { tracked = nil }
    }
  }

  func valid(_ world: World) -> Bool {
    guard progress.count == Gene.allCases.count, (0...12).contains(healing),
      Int(healing) == count(.repair),
      Gene.allCases.allSatisfy({
        (0...$0.quota).contains(count($0))
          && (count($0) == 0 || world.player.dna[$0] > 0)
      }),
      (last == nil) == (completedAt == nil), (last == nil) == (total == 0),
      last.map(earned) ?? true, completedAt.map({ (0...world.tick).contains($0) }) ?? true,
      tracked.map({ !earned($0) && world.player.dna[$0] > 0 }) ?? true,
      spent >= 0, spent.isMultiple(of: World.dosePrice), spent <= world.pearlsEarned
    else { return false }
    return true
  }
}

extension World {
  var mastery: Mastery { trials ?? Mastery() }
  var masteryGoal: Int { player.dna.total >= 8 ? 4 : 2 }
  var huntGoal: Int { player.dna.total >= 8 ? 5 : 2 }
  var requiredKills: Int {
    guard player.dna.total >= 4, (trials?.total ?? 0) < masteryGoal else { return 0 }
    return huntGoal
  }

  mutating func practice(_ g: Gene, recovered: Float = 0) {
    guard !dead, player.dna[g] > 0, trials?.earned(g) != true else { return }
    if trials == nil { trials = Mastery() }
    trials?.record(g, tick: tick, recovered: recovered)
  }

  mutating func seedTrials() {
    if player.boost > 0 { practice(.fin) }
    if ocean.depth >= 40 { practice(.shell) }
    if player.dna[.veil] > 0 && player.cooldown <= 0 && chargeLevel == 0,
      animals.dropFirst().contains(where: {
        $0.hp > 0 && $0.rank >= 2 && ($0.pos - player.pos).length < 5
      })
    {
      practice(.veil)
    }
  }

  mutating func track(_ gene: Gene?) {
    if let g = gene, player.dna[g] == 0 || mastery.earned(g) { return }
    if trials == nil { trials = Mastery() }
    trials?.tracked = gene
  }

  static let dosePrice = 2
  var pearlsEarned: Int { chapter.rawValue + (trials?.total ?? 0) }
  var pearls: Int { pearlsEarned - (trials?.spent ?? 0) }
}
