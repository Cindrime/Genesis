import CoreTransferable
import SwiftUI
import UniformTypeIdentifiers

struct GeneLab: View {
  @ObservedObject var game: Game
  private var chosen: Gene { game.study.gene }
  @State private var lastAngle: Float = 0
  private var w: World { game.world }
  private var dna: DNA { w.player.dna }
  private var special: Bool { chosen == .fin && dna[.fin] == 1 }
  private var offer: MutationOffer {
    MutationOffer(chosen, dna: dna, mass: w.mass, kills: w.kills, goal: w.requiredKills)
  }
  private var newPair: String? {
    guard dna[chosen] < 2 else { return nil }
    var next = dna
    next.ranks[chosen.rawValue] += 1
    return next.synergies.first { !dna.synergies.contains($0) }
  }
  var body: some View {
    GeometryReader { geo in
      HStack(spacing: 4) {
        VStack(alignment: .leading, spacing: 4) {
          HStack(spacing: 10) {
            Button("‹   Ritorna") { game.screen = .swim }.accessibilityIdentifier("lab-return")
            Text((game.illustration ?? w).player.dna.title).font(.headline).lineLimit(1)
              .minimumScaleFactor(0.7)
          }
          Color.clear.contentShape(Rectangle()).gesture(
            DragGesture().onChanged { game.orbit = lastAngle + Float($0.translation.width) * 0.018 }
              .onEnded { _ in lastAngle = game.orbit })
          if game.study.trait.map({ w.offer($0).previewable }) ?? (dna[chosen] < 2) {
            HStack(spacing: 10) {
              Button {
                game.study.fraction = game.study.fraction > 0 ? 0 : 1
              } label: {
                Image(systemName: "arrow.left.arrow.right").frame(width: 44, height: 44)
              }.buttonStyle(.plain)
                .accessibilityLabel(
                  game.study.fraction > 0 ? "Mostra originale" : "Mostra anteprima")
              Slider(value: $game.study.fraction, in: 0...1)
                .accessibilityLabel("Crescita del nuovo organo")
              Text(
                game.study.fraction == 0 ? "Attuale" : "Prova · \(Int(game.study.fraction * 100))%"
              )
              .monospacedDigit().frame(minWidth: 84)
            }
            .font(.caption.bold()).lineLimit(1).minimumScaleFactor(0.7)
            .foregroundStyle(Color.tissue)
            .padding(.trailing, 10).background(Color.lagoonInk.opacity(0.9), in: Capsule())
          } else {
            Label("Trascina per ruotare", systemImage: "rotate.3d")
              .font(.caption).foregroundStyle(Color.tissue)
              .padding(.horizontal, 10).padding(.vertical, 5)
              .background(Color.lagoonInk.opacity(0.87), in: Capsule())
              .allowsHitTesting(false)
          }
        }.padding(.vertical, 8).frame(maxWidth: .infinity, alignment: .leading)
        if let trait = game.study.trait {
          TraitTree(game: game, selected: trait)
            .padding(13).frame(width: geo.size.width * 0.52).lagoonPanel()
        } else {
          ScrollViewReader { reader in
            VStack(alignment: .leading, spacing: 8) {
              HStack {
                Text("BIOMASSA   \(w.mass)").foregroundStyle(Color.tissue)
                Spacer()
                Button {
                  var next = game.study
                  next.trait = w.focusTrait(for: chosen)
                  next.fraction = 1
                  game.study = next
                } label: {
                  Label("Rami", systemImage: "point.3.connected.trianglepath.dotted")
                    .font(.caption.bold()).tracking(0).padding(.horizontal, 10)
                    .frame(minHeight: 38)
                    .background(Color.tissue.opacity(0.13), in: Capsule())
                }.accessibilityIdentifier("gene-tree")
                Spacer()
                Text("PREDE   \(w.kills)")
              }.font(.caption.bold()).tracking(1.2).lineLimit(1).minimumScaleFactor(0.65)
              ScrollView {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 6) {
                  ForEach(Gene.allCases, id: \.self) { g in
                    Button {
                      var next = game.study
                      next.gene = g
                      next.trait = nil
                      next.fraction = 1
                      game.study = next
                    } label: {
                      HStack(spacing: 5) {
                        Text(g.name).minimumScaleFactor(0.7).lineLimit(1)
                        Spacer(minLength: 0)
                        Text("\(dna.ranks[g.rawValue])/2").font(.caption2.monospacedDigit())
                      }
                    }.buttonStyle(Glass(active: chosen == g)).accessibilityIdentifier("gene-\(g.rawValue)").id(g)
                  }
                }.padding(1)
              }
              .onChange(of: chosen) { _, g in
                withAnimation(.easeOut(duration: 0.2)) { reader.scrollTo(g, anchor: .center) }
              }
              Text(chosen.effect).font(.footnote).lineLimit(2).minimumScaleFactor(0.75).fixedSize(horizontal: false, vertical: true)
              Text(w.mastery.earned(chosen) ? "Prova compiuta · 1 perla" : "Prova · " + chosen.trial)
                .font(.caption.weight(.medium)).lineLimit(2).minimumScaleFactor(0.78)
                .foregroundStyle(Color.tissue)
              if let imprint = w.imprint {
                Text("Impronta · " + imprint.crest).font(.caption.bold()).foregroundStyle(
                  Color.tissue)
              } else if dna.total == 0 {
                Text("Impronta finale · " + chosen.crest).font(.caption.bold()).foregroundStyle(
                  Color.tissue)
              }
              if special {
                Picker("Specializzazione", selection: $game.study.fins) {
                  ForEach(FinPath.allCases, id: \.self) { p in
                    Text(p == .jet ? "Getto · Scatto" : "Vela · Virata").tag(p)
                  }
                }.pickerStyle(.segmented)
              } else if let newPair {
                Text("Sinergia · \(newPair)").font(.caption.bold()).foregroundStyle(Color.tissue)
              }
              Button {
                game.evolve(chosen, fins: game.study.fins)
              } label: {
                Text(w.kills < w.requiredKills && dna[chosen] < 2 ? w.missionLine : offer.prompt)
                  .lineLimit(1).minimumScaleFactor(0.7).frame(maxWidth: .infinity)
              }.buttonStyle(Glass(active: offer.ready)).disabled(!offer.ready)
            }.padding(13).frame(width: geo.size.width * 0.52).lagoonPanel()
          }
        }
      }
    }.padding(.vertical, 10)

  }
}

enum JournalPage: String, CaseIterable {
  case missions = "Missioni"
  case life = "Stirpe"
  case atlas = "Atlante"
  case provinces = "Zone"
  case controls = "Comandi"
  case settings = "Opzioni"
}

struct DiveJournal: View {
  @ObservedObject var game: Game
  private var w: World { game.world }
  private var dna: DNA { w.player.dna }
  var body: some View {
    HStack(spacing: 14) {
      VStack(alignment: .leading, spacing: 12) {
        Text("PAUSA").tracking(4).font(.caption.bold()).foregroundStyle(Color.tissue)
        Text(dna.title).font(.title3.bold()).lineLimit(1).minimumScaleFactor(0.57)
        Text(w.ocean.biome.name).font(.subheadline).lineLimit(1).minimumScaleFactor(0.55)
        Spacer(minLength: 6)
        action("Riprendi", "play.fill", active: true) { game.start(fresh: false) }
        action("Fotocamera", "camera") { game.photo() }
        action("Menu", "house") { game.screen = .menu }
      }.padding(16).frame(width: 198).lagoonPanel()
      VStack(spacing: 8) {
        Picker("Diario", selection: $game.journalPage) {
          ForEach(JournalPage.allCases, id: \.self) { section in Text(section.rawValue).tag(section)
          }
        }.pickerStyle(.segmented)
        ScrollView {
          VStack(alignment: .leading, spacing: 13) {
            switch game.journalPage {
            case .missions: MissionLog(game: game)
            case .life: lineage
            case .atlas: atlas
            case .provinces: ProvinceMap(world: w)
            case .controls: manual
            case .settings: preferences
            }
          }.padding(4).frame(maxWidth: .infinity, alignment: .leading)
        }
        #if DEBUG && targetEnvironment(simulator)
          .defaultScrollAnchor(
            game.journalPage == .settings && ProcessInfo.processInfo.arguments.contains("--performance")
              ? .bottom : .top)
        #endif
        .id(game.journalPage)
      }.padding(13).frame(maxWidth: 580).lagoonPanel()
    }.padding(12)
  }
  private func action(
    _ label: String, _ icon: String, active: Bool = false, perform: @escaping () -> Void
  ) -> some View {
    Button(action: perform) {
      Label(label, systemImage: icon).frame(maxWidth: .infinity, alignment: .leading)
    }
    .buttonStyle(Glass(active: active))
  }
  private func heading(_ title: String) -> some View {
    Text(title.uppercased()).font(.caption.bold()).tracking(1.5).foregroundStyle(Color.tissue)
  }
  private func row(_ title: String, _ value: String) -> some View {
    VStack(alignment: .leading, spacing: 3) {
      Text(title).font(.subheadline.bold())
      Text(value).font(.footnote).foregroundStyle(.white.opacity(0.84)).fixedSize(
        horizontal: false, vertical: true)
    }
  }
  private var lineage: some View {
    VStack(alignment: .leading, spacing: 10) {
      if w.ancestor(w.history.count) != nil {
        Button {
          game.gallery()
        } label: {
          HStack {
            Label("Stirpe in 3D", systemImage: "rotate.3d")
            Spacer()
            Text("Gradi · \(dna.total)").monospacedDigit()
            Image(systemName: "chevron.forward")
          }
        }.buttonStyle(Glass(active: true))
      }
      Button { game.nursery = true } label: {
        Label("Biomasse · Prove gratuite e shop", systemImage: "circle.hexagongrid.fill")
          .frame(maxWidth: .infinity, alignment: .leading)
      }.accessibilityIdentifier("grow")
      if !dna.specializations.isEmpty {
        heading("Innesti · \(dna.specializations.count) / 24")
        ForEach(Gene.allCases, id: \.self) { family in
          let familyTraits = dna.specializations.filter { $0.family == family }
          if let first = familyTraits.first {
            row(family.name + " · " + first.track, familyTraits.map(\.name).joined(separator: " → "))
          }
        }
        heading("Fusioni · \(dna.syntheses.count) / 5")
        ForEach(Synthesis.allCases, id: \.self) { combination in
          let components = combination.pair.0.name + " + " + combination.pair.1.name
          let active = dna.syntheses.contains(combination)
          row((active ? "✓ " : "") + combination.name, components + " · " + combination.effect)
        }
      }
      Button(action: game.openFamily) {
        HStack {
          Label("Nido", systemImage: "leaf.fill")
          Spacer()
          Text(w.family.map { "Generazione \($0.generation) · \($0.ripeCount) mature" } ?? "Fonda una famiglia")
            .monospacedDigit().lineLimit(1).minimumScaleFactor(0.7)
          Image(systemName: "chevron.forward")
        }
      }.buttonStyle(Glass()).accessibilityIdentifier("journal-nest")
      if let coast = w.shore ?? w.dormantShore {
        heading("Risveglio · " + coast.title)
        row(coast.settled ? "Nido terrestre stabilito" : "Il passo successivo",
          w.onLand ? w.shoreObjective : "Risali nella Culla e premi Emergi per tornare sulla terraferma.")
        row("Spedizione", "\(coast.fruits) frutti · \(coast.visited.count) pozze · \(coast.hunts) prede")
      }
      heading("Il tuo ciclo")
      row("Esodo · " + w.chapter.title, w.missionLine)
      if let finish = w.homecoming {
        Text("Ritorno in \(finish.tick / 60) s · \(finish.kills) prede · \(Int(finish.depth)) m")
          .font(.caption.monospacedDigit()).foregroundStyle(Color.tissue)
      }
      Text("\(w.currentLifeSeconds) s   ·   \(w.kills) prede   ·   \(Int(w.ocean.deepest)) m di profondità")
        .font(.subheadline.monospacedDigit())
      Text("Profondità sicura fino a \(Int(w.safeDepth)) m").font(.footnote)
      if !dna.synergies.isEmpty {
        row("Sinergie attive", dna.synergies.joined(separator: "   ·   "))
      }
      if dna[.fin] == 2 { Text("Pinne · \(dna.finPath?.rawValue ?? "Getto")").font(.footnote) }
      Divider()
      if let imprint = w.imprint {
        row("Impronta · " + imprint.crest, "Primo organo · " + imprint.name)
      } else if let origin = w.history.first, w.history.count == dna.total {
        row("Impronta a 16 gradi", origin.crest + " · " + origin.name)
      }
      heading("Evoluzione · \(dna.total) / 16")
      if w.history.count != dna.total {
        Text("Cronologia parziale del salvataggio precedente.").font(.footnote)
      }
      if dna.total == 0 { Text("Raccogli quattro semi per la prima mutazione.").font(.footnote) }
      if w.history.count == dna.total {
        ForEach(LineageStep.trace(w.history)) { step in
          HStack {
            Text(String(format: "%02d", step.id + 1)).monospacedDigit().foregroundStyle(
              Color.tissue)
            Text("\(step.gene.name)  ·  \(step.rank)")
            Spacer()
            if let arrival = step.arrival { Text(arrival).foregroundStyle(Color.tissue) }
          }.font(.footnote)
        }
      } else {
        ForEach(Gene.allCases.filter { dna[$0] > 0 }, id: \.self) { gene in
          Text("\(gene.name) · \(Int(dna[gene]))").font(.footnote)
        }
      }
    }
  }
  private var atlas: some View {
    VStack(alignment: .leading, spacing: 12) {
      FoodWebPanel(survey: w.foodWebSurvey)
      Divider()
      PopulationPanel(snapshot: Census(w))
      Divider()
      heading("Fauna osservata · \(w.discoveries.count) / \(Species.allCases.count-1)")
      if w.discoveries.isEmpty { Text("Avvicinati ad altre forme di vita.").font(.footnote) }
      ForEach(w.discoveries, id: \.self) { species in
        let local = Census(w, only: species)
        row(
          species.displayName + " · " + String(local.living) + " vivi · " + String(local.families)
            + " stirpi", species.fieldNote)
      }
      Divider()
      row("Tre organi per titano",
          "Segui la freccia e mordi il nucleo turchese. Schiva il disco rosso, poi la fascia rossa. Con la Madre resta nella spora verde. Gli innesti durano una vita.")
      heading("Titani · \(w.ocean.encounters.count) / \(Titan.allCases.count)")
      ForEach(Biome.allCases, id: \.self) { biome in
        if let titan = biome.guardian {
          row(biome.name, w.ocean.encounters.contains(titan) ? titan.name : "Presenza sconosciuta")
          if w.trophies.contains(titan) {
            row("Innesto · " + titan.graft, titan.boon)
          }
        }
      }
    }
  }
  private var manual: some View {
    VStack(alignment: .leading, spacing: 11) {
      row("Risveglio",
        "Completa il ritorno alla Culla ad Apice. Sotto i dieci metri di profondità premi Emergi. Nella pozza centrale puoi tornare in mare. Ritroverai entrambe le comunità al tuo rientro.")
      row("Ossigeno e frutti",
        "Respira nelle pozze azzurre e raccogli i frutti ambrati. Le fratture rosse corrodono la pelle. I polmoni rallentano la perdita di ossigeno, gli arti rendono la corsa più efficiente e l’ultimo adattamento permette di respirare da fermo.")
      row("Il nido terrestre",
        "Visita tre pozze, raccogli dieci frutti e caccia una preda. Sviluppa tutti gli adattamenti, evita l’onda dell’Alfa e, dopo lo scontro, resta nel nido per tre secondi.")
      row(
        "Rami genetici",
        "In Evoluzione seleziona un organo e apri Rami. Il primo innesto rende permanente il ramo. I gradi successivi richiedono 3 e 5 mutazioni di base. Per il terzo serve anche l’organo al livello II. Gli innesti di due famiglie compatibili generano una fusione."
      )
      row(
        "Nuoto e immersione",
        "Usa il disco a sinistra. Tieni premuti i pulsanti ↑ e ↓ per cambiare profondità. Oltre \(Int(w.safeDepth)) m la pressione ti ferisce."
      )
      row(
        "Caccia",
        "Tieni premuto il mirino per mordere. Con gli elettrociti, il fulmine attiva la scarica.")
      row(
        "Affondo",
        "Tieni premuto ↗ per caricare, mira con il disco e rilascia ↗. Il ventaglio mostra la direzione e l’anello il bersaglio."
      )
      row(
        "Schivata perfetta",
        "Attendi la fine dell’avviso arancione o viola e scatta di lato. Il tempo rallenta e puoi contrattaccare subito. Lo scatto libera anche dalla presa."
      )
      row(
        "Organi vulnerabili",
        "Davanti puoi spezzare la mandibola, in diagonale colpire un occhio, di lato aprire il guscio e da dietro interrompere la scarica. Conserva più di 22 di energia per rigenerare gli organi."
      )
      row(
        "Veleno e febbre",
        "Il morso del Guardiano consuma salute. La febbre del Sifone toglie energia e passa a chi si avvicina. Raccogli un seme per curarti."
      )
      row(
        "Assalitore",
        "Esci dal ventaglio viola prima che l’onda tocchi il bordo. Dopo il colpo ci sono 1,4 secondi per reagire."
      )
      row(
        "Spine",
        "Le frecce ambra indicano i fianchi che possono contrattaccare. Mira alla testa o usa una scarica a distanza."
      )
      row(
        "Sorgenti",
        "L’anello rosso indica il limite del calore. La corrente può trascinarti dentro anche se resti fermo."
      )
      row(
        "Nutrimento",
        "Sotto 22 di energia segui la freccia verso il seme con tre petali verdi. Evita predatori e sorgenti. La direzione può cambiare se il seme viene mangiato."
      )
      row(
        "Mutazioni",
        "Apri Evolvi per spendere biomassa. Per Predominio servono cinque gradi e due prede. Per Apice servono nove gradi e cinque prede."
      )
    }
  }
  private var preferences: some View {
    VStack(alignment: .leading, spacing: 12) {
      Toggle("Guida ai semi", isOn: $game.guidance)
      Text("Indica un seme nel raggio sensoriale in caso di poca energia, veleno o febbre. Controlla la corrente e i predatori.").font(.caption)
      Toggle("Dettagli elevati", isOn: $game.high)
      Text(game.effectiveHigh ? "Obiettivo · 60 fotogrammi/s" : "Obiettivo · 30 fotogrammi/s")
        .font(.caption).foregroundStyle(Color.tissue)
      if game.energySaving && game.high {
        Text("Dettagli ridotti per temperatura o risparmio energetico.").font(.caption)
      }
      Toggle("Audio", isOn: $game.audio)
      HStack {
        Text("Musica").font(.subheadline)
        Slider(value: $game.scoreVolume, in: 0...1).accessibilityLabel("Volume musica")
        Text("\(Int(game.scoreVolume * 100))%").font(.footnote.monospacedDigit())
      }.disabled(!game.audio)
      Toggle("Feedback aptico", isOn: $game.haptics)
      Divider()
      heading("Cadenza della sessione")
      CadencePanel(snapshot: game.cadence)
    }
  }
}

/// Explicit, user-initiated export. Construct UTF-8 data only when the system requests it.
private struct CadenceText: Transferable {
  let text: String
  static var transferRepresentation: some TransferRepresentation {
    DataRepresentation(exportedContentType: .plainText) { (report: CadenceText) in
      Data(report.text.utf8)
    }
    .suggestedFileName("Genesis-cadenza.txt")
  }
}

private struct CadencePanel: View {
  let snapshot: Cadence

  var body: some View {
    VStack(alignment: .leading, spacing: 10) {
      Text(Cadence.scope).font(.caption).foregroundStyle(.white.opacity(0.85))
      reading(snapshot.fast, rate: 60)
      reading(snapshot.eco, rate: 30)
      Text(Cadence.guide).font(.caption)
      ShareLink(
        item: CadenceText(text: snapshot.report),
        preview: SharePreview("Genesis · Cadenza della sessione")
      ) {
        Label("Esporta rapporto", systemImage: "square.and.arrow.up")
      }
      .buttonStyle(Glass(active: snapshot.hasSamples))
      .disabled(!snapshot.hasSamples)
      .accessibilityIdentifier("cadence-export")
      .accessibilityHint("Scegli dove salvare o condividere il testo con le sole misure aggregate.")
      Text(snapshot.hasSamples
        ? "Solo misure aggregate. Scegli tu se salvare o condividere il testo."
        : "Nuota per raccogliere i primi intervalli.")
        .font(.caption2).foregroundStyle(.white.opacity(0.78))
    }
    .fixedSize(horizontal: false, vertical: true)
  }

  private func reading(_ values: Cadence.Distribution, rate: Int) -> some View {
    Text(values.line(rate))
      .font(.caption.monospacedDigit())
      .lineSpacing(3)
      .frame(maxWidth: .infinity, alignment: .leading)
      .padding(10)
      .background(Color.lagoonInk.opacity(0.74), in: RoundedRectangle(cornerRadius: 12))
      .overlay(alignment: .leading) {
        Capsule()
          .fill(values.count == 0 ? Color.gray : values.shortSession ? Color.orange : Color.tissue)
          .frame(width: 3).padding(.vertical, 9)
      }
  }
}
