import StoreKit
import SwiftUI

/// The shop sits above the paused dive. All three samples can also be grown
/// in either puzzle without loading the Apple product catalog.
struct Nursery: View {
  @ObservedObject var game: Game
  @ObservedObject var store: NurseryStore
  @State private var choice = Culture.amber
  @State private var trial: Incubator?
  @State private var aurora = false
  @State private var colors = false
  @State private var harvest = ""
  @State private var recovered = ""
  @State private var confirm: String?
  @State private var exchange = false
  @Environment(\.accessibilityReduceMotion) private var still
  private let glyphs = ["drop.fill", "moon.fill", "sparkle", "leaf.fill"]
  private var diving: Bool { game.screen == .pause }
  private var owned: Bool { store.cultures.contains(choice) }
  private var hue: Color { [Color.orange, .cyan, .pink][choice.rawValue] }
  private var sku: String { aurora ? NurseryStore.aurora : choice.sku }

  var body: some View {
    VStack(spacing: 8) {
      HStack {
        Button {
          game.nursery = false
        } label: {
          Label("Esci", systemImage: "chevron.left")
        }
        .accessibilityIdentifier("shop-exit")
        Text(diving ? "Biomassa  \(game.world.mass)  ·  \(World.pearlLabel(game.world.pearls))" : "Vivaio")
          .font(.headline).lineLimit(1).minimumScaleFactor(0.65)
        Spacer()
        if store.busy { ProgressView() }
        if NurseryStore.enabled {
          Button("Ripristina") { Task { await store.restore() } }
            .disabled(store.busy).accessibilityIdentifier("restore")
        }
      }
      if let trial {
        puzzle(trial)
      } else {
        HStack(spacing: 18) {
          VStack(alignment: .leading, spacing: 2) {
            ForEach(Culture.allCases, id: \.self) { c in
              Button {
                colors = false
                game.previewDye = nil
                choice = c
                aurora = false
                store.preview = false
                harvest = ""
                recovered = ""
              } label: {
                Label(c.name, systemImage: ["sun.max.fill", "bolt.fill", "heart.fill"][c.rawValue])
                  .frame(width: 118, alignment: .leading)
              }.buttonStyle(Glass(active: !colors && !aurora && c == choice))
                .accessibilityIdentifier("culture-\(c.rawValue)")
            }
            if !diving {
              Button {
                colors = false
                game.previewDye = nil
                aurora = true
                store.preview = true
              } label: {
                Label("Aurora", systemImage: "wand.and.stars").frame(
                  width: 118, alignment: .leading)
              }.buttonStyle(Glass(active: aurora)).accessibilityIdentifier("aurora")
              Button {
                colors = true
                aurora = false
                store.preview = false
                game.previewDye = game.collection.equipped ?? .sunrise
              } label: {
                Label("Trofei", systemImage: "trophy.fill").frame(width: 118, alignment: .leading)
              }.buttonStyle(Glass(active: colors)).accessibilityIdentifier("trophies")
            }
          }
          ScrollView {
            VStack(alignment: .leading, spacing: 8) {
              if colors { TrophyRack(game: game) } else if aurora { mantle } else { crop }
              if !colors && !store.message(for: sku).isEmpty {
                Text(store.message(for: sku)).font(.footnote).foregroundStyle(Color.tissue)
              }
            }.frame(maxWidth: .infinity, alignment: .leading).padding(14)
          }.lagoonPanel().id(colors ? "trophies" : sku)
          if !diving && (aurora || colors) { Spacer().frame(width: 174) }
        }
      }
    }.padding(.horizontal, 15).padding(.vertical, 8)
      .background(
        LinearGradient(
          colors: [.lagoonInk, (aurora || colors) ? .clear : .lagoonInk.opacity(0.82)],
          startPoint: .leading, endPoint: .trailing
        ).ignoresSafeArea()
      )
      .onDisappear {
        store.preview = false
        game.previewDye = nil
      }
      .task { await store.load() }
      .confirmationDialog("Usa 2 perle", isPresented: $exchange, titleVisibility: .visible) {
        Button("Assimila " + choice.name) {
          let recovery = choice.recovery(for: game.world.player)
          if let amount = game.redeem(choice) {
            harvest = "−2 perle · +\(amount) massa"
            recovered = recoveryText(recovery)
          }
        }
        Button("Annulla", role: .cancel) {}
      } message: {
        Text("+\(choice.mass) massa · " + preview + " Saldo dopo lo scambio · \(World.pearlLabel(max(0, game.world.pearls - World.dosePrice))).")
      }
      .confirmationDialog(
        "Acquisto permanente",
        isPresented: Binding(
          get: { confirm != nil }, set: { if !$0 { confirm = nil } }
        ), presenting: confirm
      ) { id in
        if let product = store.products[id] {
          Button("Conferma · " + product.displayPrice) { Task { await store.buy(id) } }
        }
        Button("Annulla", role: .cancel) {}
      } message: { id in
        Text(store.products[id]?.displayName ?? "")
      }
  }

  @ViewBuilder private var offer: some View {
    if store.unlocked.contains(sku) {
      Label("Acquistata", systemImage: "checkmark.seal.fill").foregroundStyle(Color.tissue)
        .accessibilityIdentifier("owned")
    } else if store.awaitingApproval(sku) {
      Button("Aggiorna stato") { Task { await store.load() } }
        .disabled(store.busy).accessibilityIdentifier("check-approval")
    } else if let p = store.products[sku] {
      Button("Acquista · " + p.displayPrice) { confirm = sku }
        .disabled(store.busy).accessibilityIdentifier("buy")
    } else if !NurseryStore.enabled {
      Text("Acquisti disattivati in questa build.").font(.footnote)
    } else if !store.busy {
      Button("Ricarica catalogo") { Task { await store.load() } }
    }
  }

  private var mantle: some View {
    VStack(alignment: .leading, spacing: 9) {
      Text("Aurora").font(.title2.bold())
      Text("Anteprima 3D · Livrea permanente").font(.subheadline)
      Text(
        "Riflessi d’ambra e seta viola seguono le pulsazioni della membrana. Le capacità restano identiche."
      ).font(.footnote)
      offer
      if store.unlocked.contains(sku) {
        Button(store.equipped ? "Rimuovi" : "Indossa") {
          if !store.equipped { game.wear(nil) }
          store.equipped.toggle()
          store.preview = store.equipped
        }
      }
    }
  }

  private var preview: String {
    let r = choice.recovery(for: game.world.player)
    if r.empty { return "Ora otterrai solo massa. Il recupero è già completo." }
    return "Ora recuperi anche " + recoveryText(r)
  }

  private func recoveryText(_ r: Culture.Recovery) -> String {
    func amount(_ value: Float) -> String {
      if value < 0.1 { return "meno di 0,1" }
      return value.formatted(.number.precision(.fractionLength(0...1)))
    }
    var parts: [String] = []
    if r.energy > 0 { parts.append("energia +" + amount(r.energy)) }
    if r.health > 0 { parts.append("salute +" + amount(r.health)) }
    if r.left > 0 { parts.append("arto sinistro +" + amount(100 * r.left) + "%") }
    if r.right > 0 { parts.append("arto destro +" + amount(100 * r.right) + "%") }
    return parts.joined(separator: " · ")
  }

  private var crop: some View {
    VStack(alignment: .leading, spacing: 7) {
      HStack(spacing: 12) {
        CultureArt(tint: hue, kind: choice, still: still).frame(width: 60, height: 60)
        VStack(alignment: .leading, spacing: 3) {
          Text("Biomassa " + choice.name).font(.title3.bold()).foregroundStyle(hue)
          Text("Per vittoria · +\(choice.yields(boosted: owned)) massa" + choice.extra).font(.subheadline)
        }
      }
      if !harvest.isEmpty {
        Text(harvest).font(.subheadline.bold()).foregroundStyle(Color.tissue)
        if !recovered.isEmpty {
          Text("Recupero · " + recovered).font(.footnote.bold()).foregroundStyle(Color.tissue)
            .accessibilityIdentifier("recovery-receipt")
        }
      }
      if diving && choice != .amber && !game.world.player.transforming {
        Text(preview).font(.footnote.weight(.medium)).accessibilityIdentifier("recovery-preview")
      }
      if diving {
        if game.world.player.transforming {
          Text("Termina la muta per assimilare.").font(.footnote)
        } else {
          if game.world.incubationWait == 0 {
            HStack {
              Button("Eco · Gratis") { start(.echo) }
                .buttonStyle(Glass(active: true)).accessibilityIdentifier("echo")
              Button("Corrente · Gratis") { start(.current) }
                .buttonStyle(Glass(active: true)).accessibilityIdentifier("current")
            }
          } else {
            Text(
              "Esplora per altri \(game.world.incubationWait) s prima della prossima prova."
            )
            .font(.subheadline)
          }
          if game.world.pearls >= World.dosePrice {
            Button("Scambia 2 perle · +\(choice.mass) massa") { exchange = true }
              .accessibilityIdentifier("exchange-dose")
          } else {
            Text("Una dose da +\(choice.mass) massa costa 2 perle. Guadagnale in Missioni.")
              .font(.caption).foregroundStyle(Color.tissue)
          }
          if owned && game.world.cultures?.starter.contains(choice) != true {
            Button("Assimila la prima dose · +\(choice.mass)") { claim() }
              .accessibilityIdentifier("starter")
          }
        }
      } else {
        Text(
          "Gioca gratis in Pausa › Missioni › Vivaio. Scegli Eco o Corrente e vinci la varietà selezionata."
        )
        .font(.subheadline)
      }
      Divider()
      Text("Coltura permanente · una tantum").font(.headline)
      Text(
        "Prima dose da +\(choice.mass) a ogni nuova partita. Le vittorie con questa varietà rendono +\(choice.yields(boosted: true)) invece di +\(choice.mass) massa. La cura e le dosi in perle restano uguali. Le prove degli organi richiedono gioco attivo."
      ).font(.footnote)
      offer
    }
  }

  private func start(_ mode: Incubator.Mode) {
    harvest = ""
    recovered = ""
    trial = Incubator(mode, choice, seed: UInt64.random(in: .min ... .max))
  }
  private func claim() {
    let recovery = choice.recovery(for: game.world.player)
    var copy = trial
    if let amount = game.harvest(choice, puzzle: &copy) {
      recovered = recoveryText(recovery)
      harvest = "Assimilata · +\(amount) massa"
      trial = nil
    }
  }
  @ViewBuilder private func puzzle(_ p: Incubator) -> some View {
    VStack(spacing: 10) {
      Text(p.mode == .echo ? "Eco" : "Corrente").font(.title2.bold()).foregroundStyle(hue)
      switch p.phase {
      case .study:
        Text("Ricorda i cinque simboli da sinistra a destra.")
        HStack {
          ForEach(p.sequence.indices, id: \.self) { i in
            Image(systemName: glyphs[p.sequence[i]]).font(.title).frame(width: 56, height: 50)
              .foregroundStyle(hue).accessibilityLabel(symbol(p.sequence[i]))
              .accessibilityIdentifier("pattern-\(i)")
          }
        }
        Button("Nascondi e ripeti") { trial?.begin() }.buttonStyle(Glass(active: true))
          .accessibilityIdentifier("begin")
      case .play:
        if p.mode == .echo {
          Text("Ripeti la sequenza · \(p.progress) / 5")
          HStack {
            ForEach(0..<4, id: \.self) { i in
              Button {
                trial?.tap(i)
              } label: {
                Image(systemName: glyphs[i]).font(.title2).frame(width: 45, height: 54)
              }.accessibilityLabel(symbol(i)).accessibilityIdentifier("glyph-\(i)")
            }
          }
        } else {
          Text(
            "Accendi le sei cellule. Un tocco inverte anche quelle adiacenti in orizzontale e verticale."
          )
          .font(.subheadline)
          Text("Tocchi rimasti · \(8-p.progress)").font(.caption.bold())
          ForEach(0..<2, id: \.self) { row in
            HStack {
              ForEach(0..<3, id: \.self) { col in
                let i = row * 3 + col
                let lit = (p.cells & (1 << i)) != 0
                Button {
                  trial?.tap(i)
                } label: {
                  Image(systemName: lit ? "sun.max.fill" : "circle.dotted").font(.title3)
                    .frame(width: 44)
                }.buttonStyle(Glass(active: lit)).accessibilityLabel(lit ? "Accesa" : "Spenta")
                  .accessibilityIdentifier("cell-\(i)")
              }
            }
          }
        }
      case .lost:
        Text("Coltura interrotta. Nessuna risorsa persa.")
        Button("Riprova gratis") { start(p.mode) }.buttonStyle(Glass(active: true))
      case .won, .paid:
        Text("Biomassa " + choice.name + " pronta")
        if choice != .amber { Text(preview).font(.footnote) }
        Button("Assimila · +\(choice.yields(boosted: owned)) massa") { claim() }
          .buttonStyle(Glass(active: true)).accessibilityIdentifier("claim")
      }
      Button("Torna alle colture") { trial = nil }.accessibilityIdentifier("back-to-crops")
    }.frame(maxWidth: .infinity, maxHeight: .infinity).lagoonPanel()
  }
  private func symbol(_ i: Int) -> String { ["Goccia", "Luna", "Luce", "Foglia"][i] }
}

private struct CultureArt: View {
  let tint: Color
  let kind: Culture
  let still: Bool
  var body: some View {
    TimelineView(.animation(minimumInterval: 1 / 24, paused: still)) { time in
      Canvas { context, bounds in
        let t = still ? 0 : time.date.timeIntervalSinceReferenceDate
        context.translateBy(x: bounds.width / 2, y: bounds.height / 2)
        for layer in 0..<4 {
          var path = Path()
          for i in 0...84 {
            let a = Double(i) * .pi / 42
            let wave = sin(a * Double(3 + kind.rawValue) + t * 1.5 + Double(layer))
            let r = 22 - 4.5 * Double(layer) + 2.8 * wave
            let point = CGPoint(x: cos(a) * r, y: sin(a) * r)
            if i == 0 { path.move(to: point) } else { path.addLine(to: point) }
          }
          path.closeSubpath()
          context.fill(path, with: .color(tint.opacity(0.16)))
          context.stroke(path, with: .color(tint.opacity(0.8)), lineWidth: 1.2)
        }
      }
    }.accessibilityHidden(true)
  }
}

private struct TrophyRack: View {
  @ObservedObject var game: Game
  private var book: CollectionBook { game.collection }

  var body: some View {
    VStack(alignment: .leading, spacing: 10) {
      Text("Trofei della stirpe").font(.title3.bold())
      Text("Tinte gratuite, custodite su questo dispositivo. Tocca una tinta per provarla.")
        .font(.caption).fixedSize(horizontal: false, vertical: true)
      if let best = book.bestTime {
        Label("Esodo · record di vita \(best) s", systemImage: "stopwatch")
          .font(.footnote.bold()).foregroundStyle(Color.tissue)
      }
      ForEach(Dye.allCases, id: \.self) { dye in
        let owned = book.colors.contains(dye)
        let selected = game.previewDye == dye
        let worn = book.equipped == dye
        Button { game.previewDye = dye } label: {
          HStack {
            Circle().fill(Color(red: Double(dye.color.x), green: Double(dye.color.y), blue: Double(dye.color.z)))
              .frame(width: 15, height: 15)
            Text(dye.name)
            Spacer()
            Image(systemName: worn ? "checkmark.seal.fill" : owned ? "eye.fill" : "lock")
          }
        }.buttonStyle(Glass(active: selected)).accessibilityIdentifier("dye-\(dye.rawValue)")
        if selected {
          Text(dye.goal).font(.caption).fixedSize(horizontal: false, vertical: true)
          if owned {
            Button(worn ? "Togli tinta" : "Applica tinta") { game.wear(worn ? nil : dye) }
              .accessibilityIdentifier("wear-dye")
          }
        }
      }
    }
  }
}
