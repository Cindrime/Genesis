import SwiftUI

struct CinematicMenu: View {
  @ObservedObject var game: Game
  @Binding var replace: Bool
  @Environment(\.accessibilityReduceMotion) private var quiet
  @State private var entered = false
  @State private var firstOrbit: Float?
  private var world: World { game.world }

  private var resume: String {
    if world.closedNest { return world.succession ? "Scegli un erede" : "Archivio del nido" }
    if world.hatching { return "Riprendi la schiusa" }
    if world.player.transforming { return "Riprendi la muta · \(Int(world.player.progress * 100))%" }
    return "Continua"
  }

  private func begin() {
    if let failure = game.loadFailure, !failure.canStartNewLife {
      game.error = failure.localizedDescription
    } else if game.saved || game.loadFailure != nil {
      replace = true
    } else {
      game.start(fresh: true)
    }
  }

  var body: some View {
    GeometryReader { geo in
      let compact = geo.size.height < 350 || geo.size.width < 690
      let panel = min(390, geo.size.width * 0.50)
      HStack(spacing: 0) {
        ScrollView(.vertical, showsIndicators: false) {
          VStack(alignment: .leading, spacing: compact ? 9 : 15) {
            signature(compact)
            controls(compact)
            Text(game.saved ? world.chapter.title + "   ·   \(world.currentLifeSeconds) s" :
                "Porta la tua stirpe oltre il mare. Fonda due colonie sotto le lune.")
              .font(.footnote.weight(.medium)).foregroundStyle(.white.opacity(0.78))
              .fixedSize(horizontal: false, vertical: true)
          }
          .padding(.horizontal, compact ? 12 : 23)
          .padding(.vertical, 11)
          .frame(maxWidth: .infinity, minHeight: geo.size.height, alignment: .leading)
          .offset(x: entered || quiet ? 0 : -14)
          .opacity(entered || quiet ? 1 : 0.12)
        }
        .frame(width: panel)
        specimen(compact)
      }
    }
    .background(
      LinearGradient(
        stops: [
          .init(color: Color(red: 0.007, green: 0.030, blue: 0.070), location: 0),
          .init(color: Color.lagoonInk.opacity(0.86), location: 0.30),
          .init(color: .clear, location: 0.66),
        ], startPoint: .leading, endPoint: .trailing
      ).ignoresSafeArea()
    )
    .onAppear { withAnimation(quiet ? nil : .easeOut(duration: 0.73)) { entered = true } }
  }

  private func signature(_ compact: Bool) -> some View {
    VStack(alignment: .leading, spacing: compact ? 5 : 10) {
      HStack(spacing: 11) {
        HelixMark(quiet: quiet).frame(width: 56, height: 23)
        Text("ARTIFICIAL EVOLUTION").font(.system(size: compact ? 10 : 11, weight: .semibold))
          .tracking(compact ? 1.4 : 2.8).foregroundStyle(Color.tissue)
          .lineLimit(1).minimumScaleFactor(0.7)
      }
      Text("GENESIS").font(.system(size: compact ? 50 : 64, weight: .light)).tracking(6)
        .lineLimit(1).minimumScaleFactor(0.56)
        .foregroundStyle(
          LinearGradient(colors: [.white, .white, Color.tissue], startPoint: .topLeading, endPoint: .bottomTrailing))
        .shadow(color: Color.tissue.opacity(0.27), radius: 11)
    }.padding(.bottom, compact ? 0 : 6)
  }

  @ViewBuilder private func controls(_ compact: Bool) -> some View {
    switch game.launch {
    case .warming:
      HStack(spacing: 12) {
        ProgressView().tint(Color.tissue)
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
        primary(resume, icon: world.closedNest ? "leaf.fill" : "play.fill") {
          game.start(fresh: false)
        }.accessibilityIdentifier("menu-continue")
      } else {
        primary("Nuova vita", icon: "play.fill", action: begin).accessibilityIdentifier("menu-new")
      }
      HStack(spacing: compact ? 7 : 12) {
        if game.saved {
          Button(action: begin) {
            Label("Nuova vita", systemImage: "plus")
              .lineLimit(1).minimumScaleFactor(0.72)
          }.accessibilityIdentifier("menu-new")
        }
        Button { game.nursery = true } label: {
          Label("Shop", systemImage: "bag").lineLimit(1).minimumScaleFactor(0.75)
        }.accessibilityIdentifier("shop")
      }
    }
  }

  private func primary(_ title: String, icon: String, action: @escaping () -> Void) -> some View {
    Button(action: action) {
      HStack(spacing: 12) {
        Image(systemName: icon).font(.system(size: 15))
        Text(title).font(.headline.weight(.semibold)).lineLimit(1).minimumScaleFactor(0.70)
        Spacer(minLength: 3)
        Image(systemName: "arrow.right").font(.system(size: 14, weight: .bold))
      }
      .foregroundStyle(Color.lagoonInk)
      .padding(.horizontal, 22)
      .frame(maxWidth: .infinity, minHeight: 52)
      .background(
        LinearGradient(colors: [Color.tissue, Color(red: 0.39, green: 0.83, blue: 0.97)],
                       startPoint: .leading, endPoint: .trailing), in: Capsule())
      .shadow(color: Color.tissue.opacity(0.20), radius: 13, y: 3)
    }.buttonStyle(.plain)
  }

  private func specimen(_ compact: Bool) -> some View {
    ZStack(alignment: .bottomTrailing) {
      Color.clear.contentShape(Rectangle())
        .gesture(
          DragGesture(minimumDistance: 3).onChanged { value in
            let start = firstOrbit ?? game.orbit
            firstOrbit = start
            game.orbit = start + Float(value.translation.width) * 0.013
          }.onEnded { _ in firstOrbit = nil }
        )
        .onTapGesture(count: 2) { game.orbit = 0 }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Trascina per ruotare l’organismo")
        .accessibilityAdjustableAction { direction in
          switch direction {
          case .increment: game.orbit += .pi / 8
          case .decrement: game.orbit -= .pi / 8
          @unknown default: break
          }
        }
      VStack(alignment: .trailing, spacing: 5) {
        Text(world.player.dna.title.uppercased())
          .tracking(2.4).font(.system(size: 11, weight: .bold))
          .foregroundStyle(Color.tissue)
        HStack(spacing: 7) {
          Image(systemName: "rotate.3d")
          Text("Generazione \(world.family?.generation ?? 1)  ·  \(Int(world.ocean.depth)) m")
        }.font(.caption.monospacedDigit())
      }
      .shadow(radius: 3)
      .padding(.bottom, compact ? 10 : 22).padding(.trailing, 14)
      .allowsHitTesting(false)
    }
  }
}

private struct HelixMark: View {
  let quiet: Bool
  var body: some View {
    TimelineView(.animation(minimumInterval: 1 / 24, paused: quiet)) { timeline in
      let t = quiet ? 0 : timeline.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 6) * .pi / 3
      Canvas { context, size in
        let h = size.height / 2
        for sign: Double in [-1, 1] {
          var strand = Path()
          for step in 0...42 {
            let f = Double(step) / 42
            let phase = f * 2.8 * .pi + t
            let y = h + sign * sin(phase) * h * 0.72
            let dot = CGPoint(x: size.width * f, y: y)
            if step == 0 { strand.move(to: dot) } else { strand.addLine(to: dot) }
            if step % 6 == 3 {
              let r = 1.25 + 0.72 * sign * cos(phase)
              context.fill(Path(ellipseIn: CGRect(x: dot.x-r, y: dot.y-r, width: r*2, height: r*2)),
                           with: .color(Color.tissue))
            }
          }
          context.stroke(strand, with: .color(Color.tissue.opacity(sign > 0 ? 1 : 0.53)), lineWidth: 1.15)
        }
      }
    }
    .accessibilityHidden(true)
  }
}
