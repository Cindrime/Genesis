import SwiftUI

@main
struct GenesisApp: App {
  var body: some Scene { WindowGroup { Console() } }
}

extension Color {
  static let lagoonInk = Color(red: 0.018, green: 0.065, blue: 0.104)
  static let tissue = Color(red: 0.48, green: 1, blue: 0.83)
}
struct Glass: ButtonStyle {
  var active = false
  @Environment(\.isEnabled) private var enabled
  func makeBody(configuration: Configuration) -> some View {
    configuration.label.font(.system(size: 14, weight: .semibold, design: .rounded))
      .padding(.horizontal, 15).frame(minWidth: 44, minHeight: 44)
      .foregroundStyle(active ? Color.lagoonInk : Color.white)
      .background(active ? Color.tissue : Color.lagoonInk.opacity(0.65), in: Capsule())
      .overlay(Capsule().stroke(.white.opacity(0.22)))
      .opacity(enabled ? 1 : 0.6)
      .scaleEffect(configuration.isPressed ? 0.94 : 1)
  }
}
extension View {
  func lagoonPanel() -> some View {
    background(.thinMaterial, in: RoundedRectangle(cornerRadius: 23))
      .overlay(
        RoundedRectangle(cornerRadius: 23).stroke(.white.opacity(0.18)).allowsHitTesting(false))
  }
}

struct Console: View {
  @StateObject private var game = Game()
  @Environment(\.scenePhase) private var lifecycle
  @State private var replace = false
  private var w: World { game.world }
  private var dna: DNA { w.player.dna }
  var body: some View {
    ZStack {
      Color.black.ignoresSafeArea()
      OceanView(game: game).ignoresSafeArea().allowsHitTesting(false)
      if game.nursery {
        Nursery(game: game, store: game.store)
      } else {
        switch game.screen {
        case .menu: menu
        case .swim: DiveHUD(game: game)
        case .pause: DiveJournal(game: game)
        case .family: FamilyGallery(game: game)
        case .lineage: LineageGallery(game: game)
        case .genes: GeneLab(game: game)
        case .photo: PhotoConsole(game: game)
        case .lost: ending
        case .molt:
          VStack(spacing: 4) {
            Spacer()
            Text(dna.title.uppercased()).font(.caption.bold()).tracking(4).foregroundStyle(
              Color.tissue)
            Text(
              w.hatching ? "Schiusa · Generazione \(w.family?.generation ?? 1)" : dna.lastTrait?.name ?? (game.mutation == .fin && dna[.fin] == 2
                ? "Pinne · " + (dna.finPath ?? .jet).rawValue
                : game.mutation?.name ?? "Prima pulsazione")
            ).font(.title2.weight(.light))
          }.shadow(radius: 6).padding(.bottom, 17)
        }
      }
      if let error = game.error {
        HStack {
          Text(error).font(.footnote)
          Button("Chiudi") { game.error = nil }
        }.padding(12).background(.black.opacity(0.9), in: RoundedRectangle(cornerRadius: 16))
      }
    }
    .font(.system(.body, design: .rounded)).foregroundStyle(.white).tint(.tissue)
    .preferredColorScheme(.dark).statusBarHidden()
    .persistentSystemOverlays(.hidden)
    .buttonStyle(Glass())
    .task { await game.store.listen() }
    .onChange(of: lifecycle) { _, phase in
      if phase != .active { game.pause() } else { Task { await game.store.reconcile() } }
    }
    .onReceive(
      NotificationCenter.default.publisher(for: UIApplication.didReceiveMemoryWarningNotification)
    ) { _ in
      game.trimHidden()
    }
    .confirmationDialog("Sostituire la partita salvata?", isPresented: $replace) {
      Button("Nuova vita", role: .destructive) { game.start(fresh: true) }
    }
  }
  var menu: some View {
    HStack {
      VStack(alignment: .leading, spacing: 9) {
        Text("GENESIS").font(.system(size: 54, weight: .thin)).tracking(8)
        Text("ARTIFICIAL EVOLUTION").font(.caption.bold()).tracking(5).foregroundStyle(Color.tissue)
        Spacer().frame(height: 11)
        switch game.launch {
        case .warming:
          HStack(spacing: 12) {
            ProgressView().tint(.tissue)
            Text("La vita prende forma…").font(.subheadline)
          }.frame(minHeight: 44)
        case .delayed:
          Text("La scena tarda a comparire.").font(.subheadline)
          HStack {
            Button("Riprova") { game.retryLight() }.buttonStyle(Glass(active: true))
            Button("Prosegui") { game.proceed() }
          }
        case .ready:
          if game.saved {
            Button(
              w.closedNest ? (w.succession ? "Scegli un erede" : "Archivio del nido") : w.player.transforming
                ? "Riprendi la muta · \(Int(w.player.progress * 100))%"
                : "Continua  ·  " + dna.title
            ) { game.start(fresh: false) }.buttonStyle(
              Glass(active: true)
            ).accessibilityIdentifier("menu-continue")
          }
          HStack {
            Button("Nuova vita") {
              if let failure = game.loadFailure, !failure.canStartNewLife {
                game.error = failure.localizedDescription
              } else if game.saved || game.loadFailure != nil {
                replace = true
              } else {
                game.start(fresh: true)
              }
            }.buttonStyle(Glass(active: !game.saved)).accessibilityIdentifier("menu-new")
            Button {
              game.nursery = true
            } label: {
              Label("Shop", systemImage: "bag")
            }
            .accessibilityIdentifier("shop")
          }
        }
        Text(
          "Assimila i semi verdi. Evita le sorgenti rosse.\nConsulta i comandi dal menu di pausa."
        )
        .font(.footnote).foregroundStyle(.white.opacity(0.76)).padding(.top, 5)
      }
      Spacer()
    }.padding(.horizontal, 24).frame(maxHeight: .infinity)
      .background(
        LinearGradient(
          colors: [.lagoonInk.opacity(0.94), .clear], startPoint: .leading, endPoint: .trailing
        ).ignoresSafeArea())
  }
  var ending: some View {
    VStack(spacing: 15) {
      Text(w.homecoming == nil ? "FINE DEL CICLO" : "CICLO COMPIUTO").font(.caption.bold())
        .tracking(4).foregroundStyle(Color.tissue)
      Text(dna.title).font(.title)
      Text("\(w.kills) prede · \(dna.total) mutazioni · \(w.currentLifeSeconds) s").monospacedDigit()
      Text("\(w.discoveries.count) specie osservate · \(w.ocean.encounters.count) titani").font(
        .footnote)
      if let defeat = w.defeat {
        VStack(spacing: 4) {
          Text(defeat.label).font(.headline).foregroundStyle(.orange)
          Text(defeat.advice).font(.footnote).multilineTextAlignment(.center)
        }.frame(maxWidth: 340)
      }
      if w.closedNest {
        Button(w.succession ? "Scegli un erede" : "Archivio del nido", action: game.openFamily).buttonStyle(Glass(active: true))
      } else {
        Button("Rinasci") { game.start(fresh: true) }.buttonStyle(Glass(active: true))
      }
    }.padding(24).lagoonPanel()
  }
}
