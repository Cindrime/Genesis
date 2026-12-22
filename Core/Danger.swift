import Foundation

enum Defeat: Codable, Equatable {
  case attack(Species)
  case counter(Species)
  case titan(Titan)
  case exhaustion, heat, pressure, vent, poison
  case suffocation, acid, resonance

  var label: String {
    switch self {
    case let .attack(kind): return "Attacco · " + kind.displayName
    case let .counter(kind): return "Spine · " + kind.displayName
    case let .titan(kind): return kind.name
    case .suffocation: return "Asfissia"
    case .acid: return "Corrosione"
    case .resonance: return "Onda dell’Alfa"
    case .exhaustion: return "Energia esaurita"
    case .heat: return "Calore estremo"
    case .pressure: return "Pressione critica"
    case .vent: return "Sorgente termica"
    case .poison: return "Veleno"
    }
  }

  var advice: String {
    switch self {
    case .counter: return "Attacca dalla testa o da lontano con una scarica."
    case .attack: return "Scatta di lato prima che il predatore si avvicini."
    case .titan(.devourer): return "Lascia la scia prima dell’affondo."
    case .titan: return "Tieni il nucleo fuori dal cerchio del titano."
    case .suffocation: return "Segui la freccia verso una pozza prima che finisca l’ossigeno."
    case .acid: return "Evita le fratture rosse. Una pelle più spessa attenua la corrosione."
    case .resonance: return "Esci dal cerchio dell’Alfa prima che si chiuda."
    case .exhaustion: return "Conserva energia per la risalita e cerca i semi verdi."
    case .heat: return "Attraversa le Fosse quando la temperatura scende."
    case .pressure: return "Sviluppa il carapace prima di tornare in profondità."
    case .vent: return "Evita l’anello rosso anche durante lo scatto."
    case .poison: return "Cerca un seme verde per neutralizzare il veleno del Guardiano."
    }
  }
}

struct VentAlert: Equatable {
  let index: Int
  let inside: Bool
  var message: String { inside ? "Sorgente · Esci dall’anello" : "Sorgente sulla rotta" }
}

extension World {
  static let ventRadius: Float = 1.48

  /// Project the swimmer's centre for 420 ms (900 ms with Sonar) with the local current. This is
  /// only an early warning. Damage still depends on the actual position.
  var ventAlert: VentAlert? {
    if onLand { return nil }
    guard !dead else { return nil }
    let p = player.pos
    let to = p + (player.vel + current(p)) * player.dna.phenotype.warning
    var best: VentAlert?
    var nearest = Float.infinity
    for (index, vent) in Self.vents.enumerated() {
      let d = (vent - p).length
      if d < Self.ventRadius { return VentAlert(index: index, inside: true) }
      if d < nearest && Spine.gapSquared(vent, p, to) < Self.ventRadius * Self.ventRadius {
        nearest = d
        best = VentAlert(index: index, inside: false)
      }
    }
    return best
  }

  /// Use the actual target ordering, cone and physical reach. Bites only hit
  /// the nearest candidate. A discharge can also hit secondary targets.
  var counterTarget: Int? {
    guard !dead, player.immunity <= 0 else { return nil }
    let charge = chargeLevel
    for target in attackTargets(0, charge: charge) {
      if animals[target.id].counters(player, charge: charge) { return target.id }
      if player.voltage == 0 { break }
    }
    return nil
  }
}
