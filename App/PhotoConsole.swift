import SwiftUI

/// The reference grid lives above ARView so it never appears in an exported frame.
private struct Thirds: View {
  let placement: PhotoRig.Placement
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
      let center = CGPoint(x: size.width * CGFloat(0.5 + placement.horizontal), y: size.height / 2)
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
  @State private var startElevation: Float?
  @GestureState private var isRotating = false
  @State private var adjustedManually = false
  @State private var acknowledged = false

  var body: some View {
    GeometryReader { bounds in
      let layout = PhotoControls(
        width: Double(bounds.size.width), enlargedText: textSize >= .xxxLarge)
      let compact = layout.compact
      ZStack {
        orbitPad
        if game.photoGuides { Thirds(placement: game.photoRig.placement) }
        if game.photoVitals {
          VitalCard(animal: game.world.player, compact: compact)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.leading, 8).allowsHitTesting(false)
        }
        VStack(alignment: .trailing, spacing: 5) {
          HStack(spacing: 6) {
            if game.photoRig != PhotoRig() {
              VStack(alignment: .trailing, spacing: 1) {
                Text(game.photoRig.placement.name)
                Text("\(game.photoRig.degrees)°").monospacedDigit()
              }.font(.caption2.weight(.semibold))
                .padding(7).background(Color.lagoonInk.opacity(0.81), in: RoundedRectangle(cornerRadius: 9))
                .allowsHitTesting(false)
            }
            icon("viewfinder", "Cambia posizione del soggetto", lit: game.photoRig.placement != .center) {
              game.photoRig.shift()
              adjustedManually = true
            }
            .accessibilityValue(game.photoRig.placement.name)
            .accessibilityIdentifier("photo-placement")
          }
          if game.exposure != nil {
            icon("camera.filters", "Apri camera oscura", lit: true) { game.develop() }
              .disabled(game.capturing).accessibilityIdentifier("photo-proof")
          }
        }
        .frame(maxWidth: .infinity, alignment: .trailing)
        .padding(.trailing, 8)
        VStack(spacing: 0) {
          HStack(spacing: 0) {
            HStack(spacing: 6) {
              icon("chevron.backward", "Torna alla pausa") { game.screen = .pause }
              icon("waveform.path.ecg", "Fisiologia", lit: game.photoVitals) {
                game.photoVitals.toggle()
              }.accessibilityValue(game.photoVitals ? "Visibile" : "Nascosta")
            }.frame(width: layout.topGutter, alignment: .leading)
            Spacer(minLength: 8)
            presets(layout)
            Spacer(minLength: 8)
            HStack(spacing: 6) {
              icon("grid", "Griglia dei terzi", lit: game.photoGuides) { game.photoGuides.toggle() }
                .accessibilityValue(game.photoGuides ? "Attiva" : "Disattivata")
              icon("arrow.counterclockwise", "Ripristina inquadratura") {
                game.resetPhoto()
                adjustedManually = false
              }
            }.frame(width: layout.topGutter, alignment: .trailing)
          }
          Spacer(minLength: 0)
          HStack(spacing: 0) {
            ZStack(alignment: .leading) {
              Color.clear.frame(width: 0, height: 0)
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
                Text("Trascina per orientare").font(.caption.weight(.medium)).lineLimit(1)
                  .minimumScaleFactor(0.75)
                  .padding(.horizontal, 12).padding(.vertical, 7).background(
                    Color.lagoonInk.opacity(0.8), in: Capsule())
              }
            }.frame(width: layout.bottomGutter, alignment: .leading)
            Spacer(minLength: 8)
            zoomBar(compact).frame(width: layout.zoomWidth)
            Spacer(minLength: 8)
            shutter.frame(width: layout.bottomGutter, alignment: .trailing)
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

  private func presets(_ layout: PhotoControls) -> some View {
    let compact = layout.compact
    return HStack(spacing: 3) {
      ForEach(PhotoPose.allCases, id: \.self) { mode in
        let lens = mode.lens(heading: game.world.player.yaw)
        let active =
          !adjustedManually && game.magnification == lens.zoom && game.orbit == lens.orbit
        Button {
          game.framePhoto(mode)
          adjustedManually = false
        } label: {
          HStack(spacing: 5) {
            Image(systemName: symbol(mode)).font(.system(size: 17))
            if !compact {
              Text(mode.rawValue).font(.caption.bold()).lineLimit(1).minimumScaleFactor(0.75)
            }
          }
          .padding(.horizontal, compact ? 0 : 6).frame(width: layout.preset, height: 44)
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
            if startElevation == nil { startElevation = game.photoRig.elevation }
            let start = startElevation ?? game.photoRig.elevation
            game.photoRig.raise(to: start - Float(drag.translation.height) * 0.006)
            game.orbit = (startAngle ?? game.orbit) + Float(drag.translation.width) * 0.012
            adjustedManually = true
          }
      )
      .onChange(of: isRotating) { _, active in if !active { startAngle = nil; startElevation = nil } }
      .accessibilityElement(children: .ignore).accessibilityLabel("Rotazione della fotocamera")
      .accessibilityAction(named: Text("Alza la fotocamera")) {
        game.photoRig.raise(to: game.photoRig.elevation + 0.14)
        adjustedManually = true
      }
      .accessibilityAction(named: Text("Abbassa la fotocamera")) {
        game.photoRig.raise(to: game.photoRig.elevation - 0.14)
        adjustedManually = true
      }
      .accessibilityAdjustableAction { direction in
        adjustedManually = true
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
        adjustedManually = true
      })
    return HStack(spacing: 9) {
      Slider(value: zoom, in: 0.6...2).frame(maxWidth: compact ? 110 : 160).accessibilityLabel(
        "Zoom"
      )
      .accessibilityValue(String(format: "%.1f×", game.magnification))
      Text(String(format: "%.1f×", game.magnification)).monospacedDigit().font(.caption.bold())
        .lineLimit(1).minimumScaleFactor(0.75).layoutPriority(1)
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

/// Snapshot of the photographed animal. Like the grid, these annotations
/// stay outside the RealityKit surface used for image export.
private struct VitalCard: View {
  let animal: Animal
  let compact: Bool
  private func strand(_ name: String, _ amount: Float, _ color: Color) -> some View {
    VStack(alignment: .leading, spacing: 3) {
      HStack {
        Text(name)
        Spacer(minLength: 3)
        Text("\(Int((amount * 100).rounded()))%").monospacedDigit()
      }
      ProgressView(value: amount).tint(color)
    }.accessibilityElement(children: .ignore)
      .accessibilityLabel(name).accessibilityValue("\(Int((amount * 100).rounded()))%")
  }
  var body: some View {
    let p = animal.physiology ?? Physiology()
    VStack(alignment: .leading, spacing: compact ? 6 : 10) {
      Text("FISIOLOGIA").tracking(1.7).foregroundStyle(Color.tissue)
      strand("Sforzo", p.effort, .cyan)
      strand("Digestione", p.digestion, .green)
      if animal.dna[.tendril] > 0 {
        strand("Braccio sx", 1 - p.leftLoss, .orange)
        strand("Braccio dx", 1 - p.rightLoss, .orange)
      }
      Text("Cicatrici · \(p.scars.count)")
    }
    .font(.system(size: compact ? 11 : 13, weight: .semibold, design: .rounded))
    .lineLimit(1).minimumScaleFactor(0.75)
    .foregroundStyle(.white).padding(compact ? 9 : 13)
    .frame(width: compact ? 136 : 170)
    .background(Color.lagoonInk.opacity(0.87), in: RoundedRectangle(cornerRadius: 16))
    .accessibilityIdentifier("photo-vitals")
  }
}
