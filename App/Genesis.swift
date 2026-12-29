import SwiftUI

@main
struct GenesisApp: App {
  #if DEBUG && targetEnvironment(simulator)
    init() { LaunchTrace.probe() }
  #endif
  var body: some Scene {
    WindowGroup {
      #if DEBUG && targetEnvironment(simulator)
        if let control = NativeControl.selected {
          NativeControl(mode: control).ignoresSafeArea()
        } else {
          Console()
        }
      #else
        Console()
      #endif
    }
  }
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
  @State private var mountOcean = false
  // Local purchase tests exercise the real paused shop in isolation.
  // Full game startup, 3D preview and joystick are tested separately.
  private var storeTest: Bool {
    #if targetEnvironment(simulator)
      let arguments = ProcessInfo.processInfo.arguments
      return arguments.contains("--local-cultures") && !arguments.contains("--with-ocean")
    #else
      false
    #endif
  }
  #if targetEnvironment(simulator) && (DEBUG || GENESIS_COMPACT)
    private var reducedViewport: Bool {
      #if GENESIS_COMPACT
        return true
      #else
        return ProcessInfo.processInfo.arguments.contains("--compact-scene")
      #endif
    }
  #endif
  private var w: World { game.world }
  private var dna: DNA { w.player.dna }
  var body: some View {
    ZStack {
      Color.black.ignoresSafeArea()
      if mountOcean {
        #if GENESIS_REFERENCE && targetEnvironment(simulator)
          ReferenceView(game: game).ignoresSafeArea().allowsHitTesting(false)
        #elseif targetEnvironment(simulator) && (DEBUG || GENESIS_COMPACT)
          if reducedViewport {
            // Reduce fill cost on software-backed simulators. The aspect,
            // shader library, scene detail and native SwiftUI overlay stay intact.
            GeometryReader { pane in
              OceanView(game: game)
                .frame(width: pane.size.width / 3, height: pane.size.height / 3)
                .scaleEffect(3, anchor: .topLeading)
            }.ignoresSafeArea().allowsHitTesting(false)
          } else {
            OceanView(game: game).ignoresSafeArea().allowsHitTesting(false)
          }
        #else
          OceanView(game: game).ignoresSafeArea().allowsHitTesting(false)
        #endif
      }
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
        case .photo:
          if let plate = game.plate {
            FilmEditor(film: plate, haptics: game.haptics, dismiss: game.closePlate)
          } else {
            PhotoConsole(game: game)
          }
        case .lost: ending
        case .molt:
          VStack(spacing: 4) {
            Spacer()
            Text(w.shore?.molting == true ? "RISVEGLIO" : dna.title.uppercased()).font(.caption.bold()).tracking(4).foregroundStyle(
              Color.tissue)
            Text(
              w.hatching ? "Schiusa · Generazione \(w.family?.generation ?? 1)" : (w.shore?.molting == true ? w.shore?.title : nil) ?? dna.lastTrait?.name ?? (game.mutation == .fin && dna[.fin] == 2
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
    .task {
      if storeTest {
        #if targetEnvironment(simulator)
          // First launch only. A relaunch must read the actual saved treatment.
          if ProcessInfo.processInfo.arguments.contains("--recovery-fixture"),
            !game.saved, game.loadFailure == nil
          {
            var patient = World(seed: 71)
            patient.mass = 100
            _ = patient.evolve(.tendril)
            patient.mass = 0
            patient.animals[0].play(.idle, 0.1)
            patient.animals[0].energy = 68
            patient.animals[0].hp = 87
            patient.animals[0].physiology = Physiology(leftLoss: 0.5, rightLoss: 0.125)
            game.world = patient
          }
        #endif
        game.screen = .pause
        game.nursery = true
      } else {
        // Commit the first SwiftUI frame before asking ARView to initialize Metal.
        do { try await Task.sleep(for: .milliseconds(120)) } catch { return }
        mountOcean = true
      }
    }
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
  var menu: some View { CinematicMenu(game: game, replace: $replace) }
  var ending: some View {
    VStack(spacing: 15) {
      Text(w.chapter == .victory ? "ESODO COMPIUTO" : "FINE DEL CICLO").font(.caption.bold())
        .tracking(4).foregroundStyle(Color.tissue)
      Text(dna.title).font(.title)
      Text(w.chapter.title + " · \(w.mastery.total)/8 prove").font(.footnote.bold()).foregroundStyle(Color.tissue)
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
