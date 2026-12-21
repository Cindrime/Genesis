import SwiftUI

/// The reference grid lives above ARView so it never appears in an exported frame.
private struct Thirds: View {
  var body: some View {
    Canvas { context, size in
      var grid = Path()
      for n in 1...2 {
        let x = size.width * CGFloat(n) / 3
        let y = size.height * CGFloat(n) / 3
        grid.move(to: CGPoint(x: x, y: 0))
        grid.addLine(to: CGPoint(x: x, y: size.height))
        grid.move(to: CGPoint(x: 0, y: y))
        grid.addLine(to: CGPoint(x: size.width, y: y))
      }
      context.stroke(grid, with: .color(.white.opacity(0.26)), lineWidth: 0.65)
      let center = CGPoint(x: size.width / 2, y: size.height / 2)
      var cross = Path()
      cross.move(to: CGPoint(x: center.x - 5, y: center.y))
      cross.addLine(to: CGPoint(x: center.x + 5, y: center.y))
      cross.move(to: CGPoint(x: center.x, y: center.y - 5))
      cross.addLine(to: CGPoint(x: center.x, y: center.y + 5))
      context.stroke(cross, with: .color(.white.opacity(0.68)), lineWidth: 1)
    }
    .ignoresSafeArea().allowsHitTesting(false).accessibilityHidden(true)
  }
}

struct PhotoConsole: View {
  @ObservedObject var game: Game
  @Environment(\.dynamicTypeSize) private var textSize
  @State private var startAngle: Float?
  @GestureState private var isRotating = false
  @State private var selected: PhotoPose?
  @State private var acknowledged = false

  var body: some View {
    GeometryReader { bounds in
      let compact = bounds.size.width < 668 || textSize >= .xxxLarge
      ZStack {
        orbitPad
        if game.photoGuides { Thirds() }
        VStack(spacing: 0) {
          HStack(spacing: 6) {
            icon("chevron.backward", "Torna alla pausa") { game.screen = .pause }
            Spacer(minLength: 0)
            presets(compact)
            Spacer(minLength: 0)
            icon("grid", "Griglia dei terzi", lit: game.photoGuides) { game.photoGuides.toggle() }
              .accessibilityValue(game.photoGuides ? "Attiva" : "Disattivata")
            icon("arrow.counterclockwise", "Ripristina inquadratura") {
              game.resetPhoto()
              selected = nil
            }
          }
          Spacer(minLength: 0)
          HStack(spacing: 10) {
            if let file = game.exposure {
              ShareLink(item: file) {
                HStack(spacing: 6) {
                  Image(systemName: "square.and.arrow.up")
                  if !compact { Text("Esporta") }
                }.lineLimit(1).font(.subheadline.bold()).padding(.horizontal, compact ? 0 : 13)
                  .frame(minWidth: 44, minHeight: 44)
                  .background(Color.tissue, in: Capsule()).foregroundStyle(Color.lagoonInk)
              }.accessibilityLabel("Esporta ultimo scatto")
            } else if !compact {
              Text("Trascina per ruotare").font(.caption.weight(.medium)).lineLimit(1)
                .padding(.horizontal, 12).padding(.vertical, 7).background(
                  Color.lagoonInk.opacity(0.8), in: Capsule())
            }
            Spacer(minLength: 0)
            zoomBar(compact)
            Spacer(minLength: 0)
            shutter
          }
        }.padding(.horizontal, 8).padding(.vertical, 10)
      }
    }
    .buttonStyle(.plain)
    .onChange(of: game.exposure) { _, file in acknowledged = file != nil }
    .task(id: game.exposure) {
      guard game.exposure != nil else { return }
      do {
        try await Task.sleep(for: .milliseconds(850))
        acknowledged = false
      } catch { return }
    }
  }

  private func icon(
    _ symbol: String, _ label: String, lit: Bool = false, action: @escaping () -> Void
  ) -> some View {
    Button(action: action) {
      Image(systemName: symbol).font(.system(size: 18, weight: .semibold))
        .frame(width: 44, height: 44)
        .foregroundStyle(lit ? Color.lagoonInk : Color.white)
        .background(lit ? Color.tissue : Color.lagoonInk.opacity(0.83), in: Circle())
    }.accessibilityLabel(label)
  }

  private func symbol(_ mode: PhotoPose) -> String {
    switch mode {
    case .habitat: return "water.waves"
    case .profile: return "fish"
    case .detail: return "magnifyingglass"
    }
  }

  private func presets(_ compact: Bool) -> some View {
    HStack(spacing: 3) {
      ForEach(PhotoPose.allCases, id: \.self) { mode in
        let active = mode == selected
        Button {
          game.framePhoto(mode)
          selected = mode
        } label: {
          HStack(spacing: 5) {
            Image(systemName: symbol(mode)).font(.system(size: 17))
            if !compact { Text(mode.rawValue).font(.caption.bold()).lineLimit(1) }
          }
          .padding(.horizontal, compact ? 0 : 11).frame(minWidth: 44, minHeight: 44)
          .foregroundStyle(active ? Color.lagoonInk : Color.white)
          .background(active ? Color.tissue : Color.clear, in: Capsule())
        }.accessibilityLabel(mode.rawValue)
          .accessibilityAddTraits(active ? .isSelected : [])
      }
    }.background(Color.lagoonInk.opacity(0.85), in: Capsule())
  }

  private var orbitPad: some View {
    Color.clear.contentShape(Rectangle())
      .gesture(
        DragGesture().updating($isRotating) { _, value, _ in value = true }
          .onChanged { drag in
            if startAngle == nil { startAngle = game.orbit }
            game.orbit = (startAngle ?? game.orbit) + Float(drag.translation.width) * 0.012
            selected = nil
          }
      )
      .onChange(of: isRotating) { _, active in if !active { startAngle = nil } }
      .accessibilityElement(children: .ignore).accessibilityLabel("Rotazione della fotocamera")
      .accessibilityAdjustableAction { direction in
        selected = nil
        switch direction {
        case .increment: game.orbit += Float.pi / 12
        case .decrement: game.orbit -= Float.pi / 12
        @unknown default: break
        }
      }
  }

  private func zoomBar(_ compact: Bool) -> some View {
    let zoom = Binding<Float>(
      get: { game.magnification },
      set: {
        game.magnification = $0
        selected = nil
      })
    return HStack(spacing: 9) {
      Slider(value: zoom, in: 0.6...2).frame(maxWidth: compact ? 120 : 180).accessibilityLabel(
        "Zoom"
      )
      .accessibilityValue(String(format: "%.1f×", game.magnification))
      Text(String(format: "%.1f×", game.magnification)).monospacedDigit().font(.caption.bold())
        .lineLimit(1).minimumScaleFactor(0.75)
    }.padding(.horizontal, 12).frame(minHeight: 44)
      .background(Color.lagoonInk.opacity(0.85), in: Capsule())
  }

  private var shutter: some View {
    Button {
      if game.capturing { game.cancelCapture() } else { game.capture() }
    } label: {
      ZStack {
        Circle().fill(Color.lagoonInk.opacity(0.85)).overlay(Circle().stroke(.white, lineWidth: 2))
        if game.capturing {
          ProgressView().tint(.white).scaleEffect(1.7)
          Image(systemName: "xmark").font(.system(size: 11, weight: .bold))
        } else {
          Circle().fill(acknowledged ? Color.tissue : Color.white).padding(5)
          if acknowledged {
            Image(systemName: "checkmark").font(.system(size: 22, weight: .bold)).foregroundStyle(
              Color.lagoonInk)
          }
        }
      }.frame(width: 60, height: 60)
    }.accessibilityLabel(game.capturing ? "Annulla scatto" : "Scatta")
  }
}
