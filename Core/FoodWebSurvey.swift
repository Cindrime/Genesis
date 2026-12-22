import Foundation

/// A snapshot for the paused journal. Never computed on the swimming HUD.
struct FoodWebSurvey: Equatable {
  struct Entry: Identifiable, Equatable {
    let kind: Species
    let stock: SpeciesStock
    let insulated: Int
    let agile: Int
    let hunger: Float
    var id: Species { kind }

    var priority: Int {
      if stock.absent { return 7 }
      if stock.recovering { return 6 }
      if insulated > 0 || agile > 0 { return 5 }
      if stock.pressure.dominant != nil { return 4 }
      if stock.shortage >= 0.5 { return 3 }
      if hunger > 0 { return 2 }
      return stock.shortage > 0 ? 1 : 0
    }

    var status: String {
      if stock.living < stock.capacity {
        let delay = Int(ceil(stock.nextArrival))
        let eta = delay > 0 ? "tra circa \(delay) s" : "in arrivo"
        if stock.absent { return "Scomparsa locale · Migrazione " + eta }
        if stock.recovering { return "Ricolonizzazione · Rinforzi " + eta }
        return "Nuovo arrivo " + eta
      }
      return "Popolazione stabile"
    }

    var trend: String {
      var notes = [String]()
      if stock.taken > 0 { notes.append("Tue catture \(stock.taken)") }
      if stock.localLosses > 0 { notes.append("Scomparse \(stock.localLosses)") }
      if insulated > 0 { notes.append("Isolanti \(insulated)") }
      if agile > 0 { notes.append("Schivata \(agile)") }
      if let tactic = stock.pressure.dominant {
        let name = tactic == .pulse ? "Scariche" : tactic == .lunge ? "Affondi" : "Morsi"
        notes.append(name + " \(Int(stock.pressure.peak * 100))%")
      }
      return notes.joined(separator: "  ·  ")
    }

    var cause: String? {
      guard stock.living < stock.capacity, let last = stock.lastCause else { return nil }
      switch last {
      case .attack(.genesis): return "Ultima perdita · Il tuo attacco"
      case .counter(.genesis): return "Ultima perdita · Le tue spine"
      default: return "Ultima perdita · " + last.label
      }
    }

    var diet: String {
      guard let prey = kind.staple else { return "Si nutre di semi." }
      if hunger > 0 { return "Scarseggia la preda \(prey.displayName). Consuma più energia." }
      return "Caccia soprattutto la specie " + prey.displayName + "."
    }

    var advice: String {
      if stock.absent || stock.recovering {
        switch kind {
        case .stalker, .siphon:
          return "I consumatori di semi hanno meno nemici. Risparmia i nuovi predatori."
        case .grazer, .dart:
          return "Restano più nutrienti nei semi. Raccoglili e lascia crescere la colonia."
        case .warden: return "L’Assalitore perde la sua preda preferita. Sorveglia i semi."
        default: return "La prima nuova stirpe arriva da fuori. Risparmiala finché si riproduce."
        }
      }
      if insulated > 0 {
        return "Il carapace isolante attenua scarica e stordimento. Punta sul danno fisico."
      }
      if agile > 0 {
        return "Le pinne reagiscono alla carica. Fingi un affondo e correggi la mira dopo lo scatto."
      }
      switch stock.pressure.dominant {
      case .pulse: return "Le tue scariche favoriscono l’isolamento nei piccoli. Alterna bersaglio."
      case .lunge: return "I tuoi affondi favoriscono la schivata nei piccoli. Prova il morso."
      case .bite: return "I morsi favoriscono pinne o mimetismo. Intercetta la preda in curva."
      case nil:
        if stock.shortage >= 0.5 { return "Cambia preda prima che la colonia scompaia." }
        if hunger > 0 { return "Quando ha fame può abbandonare la caccia per nutrirsi di semi." }
        return "Osserva la dieta prima di cacciare. Varia i colpi per limitare le difese ereditarie."
      }
    }
  }

  let entries: [Entry]
  let ripe: Int
  let supply: Int
  let energy: Float

  init(_ world: World) {
    let web = world.ecology?.web ?? FoodWeb(world.animals)
    ripe = world.activeFood.count
    supply = world.food.count
    energy = world.seedEnergy
    let rows = Species.allCases.dropFirst().compactMap { kind -> Entry? in
      let stock = web[kind]
      guard stock.capacity > 0, world.discoveries.contains(kind) || stock.taken > 0
        || stock.pressure.peak > 0 else { return nil }
      var insulated = 0
      var agile = 0
      for a in world.animals where a.kind == kind && a.hp > 0 {
        if a.shockFactor < 1 { insulated += 1 }
        if a.canSidestep { agile += 1 }
      }
      return Entry(kind: kind, stock: stock, insulated: insulated, agile: agile, hunger: web.hunger(of: kind))
    }
    entries = rows.sorted {
      $0.priority == $1.priority ? $0.id.rawValue < $1.id.rawValue : $0.priority > $1.priority
    }
  }
}

extension World {
  var foodWebSurvey: FoodWebSurvey { FoodWebSurvey(self) }

  var foodWebNotice: String? {
    guard let event = ecology?.web?.notice else { return nil }
    switch event {
    case let .missing(kind):
      guard discoveries.contains(kind) || (ecology?.web?[kind].taken ?? 0) > 0 else { return nil }
      return kind.displayName + " · Scomparsa locale"
    case let .returnee(kind):
      guard discoveries.contains(kind) || (ecology?.web?[kind].taken ?? 0) > 0 else { return nil }
      return kind.displayName + " · Nuova colonia"
    case let .insulated(kind):
      return discoveries.contains(kind) ? kind.displayName + " · Resiste alle scariche" : nil
    case let .agile(kind):
      return discoveries.contains(kind) ? kind.displayName + " · Schiva gli affondi" : nil
    case .shortage: return "Meno semi · Controlla l’Atlante"
    }
  }
}
