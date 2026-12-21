import SwiftUI

/// The shared 3D viewport stays behind this view. The gallery only moves its camera
/// and selects an address in the real mutation history.
struct LineageGallery: View {
  @ObservedObject var game: Game
  @State private var gestureOrigin: Float?
  @Environment(\.dynamicTypeSize) private var textSize

  private var last: Int { game.world.history.count }
  private var selection: Binding<Double> {
    Binding(
      get: { Double(game.generation) },
      set: { value in
        let next = Int(value.rounded())
        if (0...last).contains(next), next != game.generation { game.generation = next }
      })
  }

  var body: some View {
    GeometryReader { geo in
      HStack(spacing: 4) {
        viewport
        VStack(alignment: .leading, spacing: 8) {
          if let sample = game.illustration {
            HStack {
              Text("STIRPE").tracking(2)
              Spacer(minLength: 4)
              Text("\(game.generation) / \(last)").monospacedDigit()
                .accessibilityLabel("Mutazione \(game.generation) di \(last)")
            }
            .font(.caption.bold()).foregroundStyle(Color.tissue)
            if last > 0 { milestones }
            ScrollView {
              details(sample)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, 4)
            }.id(game.generation)
            if last > 0 { controls }
          } else {
            ScrollView {
              Text("Cronologia incompleta")
                .font(.headline).foregroundStyle(Color.tissue)
              Text("Questo salvataggio non contiene l’ordine di tutte le mutazioni.")
                .font(.body)
            }
          }
        }
        .padding(14).frame(width: geo.size.width * 0.52, height: geo.size.height)
        .lagoonPanel()
      }
    }.padding(.vertical, 10)
      .accessibilityAction(.escape) { game.screen = .pause }
  }

  private var viewport: some View {
    VStack(alignment: .leading, spacing: 0) {
      Button {
        game.screen = .pause
      } label: {
        Label("Diario", systemImage: "chevron.backward").font(.callout.bold())
      }.accessibilityLabel("Torna al diario")
      Color.clear.contentShape(Rectangle())
        .gesture(
          DragGesture(minimumDistance: 3)
            .onChanged { drag in
              let start = gestureOrigin ?? game.orbit
              gestureOrigin = start
              game.orbit = start + Float(drag.translation.width) * 0.018
            }
            .onEnded { _ in gestureOrigin = nil }
        )
        .onTapGesture(count: 2) { game.orbit = 0 }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Ruota l’organismo")
        .accessibilityAction(named: Text("Ripristina l’inquadratura")) { game.orbit = 0 }
        .accessibilityAdjustableAction { direction in
          switch direction {
          case .increment: game.orbit += .pi / 8
          case .decrement: game.orbit -= .pi / 8
          @unknown default: break
          }
        }
      HStack(spacing: 8) {
        Button {
          game.orbit = 0
        } label: {
          Image(systemName: "arrow.counterclockwise").frame(width: 44, height: 44)
            .background(Color.lagoonInk.opacity(0.88), in: Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Ripristina l’inquadratura")
        Text(textSize.isAccessibilitySize ? "Ruota" : "Trascina per ruotare")
          .font(.caption).padding(.horizontal, 12).padding(.vertical, 7)
          .background(Color.lagoonInk.opacity(0.88), in: Capsule())
          .accessibilityHidden(true)
      }
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
  }

  private var milestones: some View {
    let marks = game.world.lineageMilestones
    let current = marks.last { $0 <= game.generation }
    return HStack(spacing: 4) {
      ForEach(marks, id: \.self) { mark in
        if let sample = game.world.ancestor(mark) {
          let selected = current == mark
          Button {
            game.generation = mark
          } label: {
            Group {
              if sample.imprint != nil {
                Image(systemName: "crown.fill")
              } else {
                Text(["I", "II", "III", "IV"][sample.player.dna.stage])
              }
            }
            .font(.caption.bold())
            .frame(minWidth: 44, maxWidth: .infinity, minHeight: 44)
            .foregroundStyle(selected ? Color.lagoonInk : Color.white)
            .background(selected ? Color.tissue : Color.lagoonInk.opacity(0.66), in: Capsule())
            .contentShape(Rectangle())
          }
          .buttonStyle(.plain)
          .accessibilityLabel(sample.imprint?.crest ?? sample.player.dna.title)
          .accessibilityHint("Mostra la forma all’inizio di questa fase")
          .accessibilityAddTraits(selected ? .isSelected : [])
        }
      }
    }
  }

  private var controls: some View {
    HStack(spacing: 12) {
      Button {
        game.generation = max(0, game.generation - 1)
      } label: {
        Image(systemName: "chevron.backward").frame(width: 44, height: 44)
      }.accessibilityLabel("Mutazione precedente").disabled(game.generation == 0)
      Slider(value: selection, in: 0...Double(last), step: 1)
        .accessibilityIdentifier("lineage.slider")
        .accessibilityLabel("Cronologia della stirpe")
        .accessibilityValue("\(game.generation) di \(last)")
      Button {
        game.generation = min(last, game.generation + 1)
      } label: {
        Image(systemName: "chevron.forward").frame(width: 44, height: 44)
      }.accessibilityLabel("Mutazione successiva").disabled(game.generation == last)
    }.font(.headline).buttonStyle(.plain)
  }

  private func details(_ sample: World) -> some View {
    let dna = sample.player.dna
    let before = game.world.ancestor(game.generation - 1)?.player.dna
    let traits = dna.synergies.filter { !(before?.synergies.contains($0) ?? false) }
    return VStack(alignment: .leading, spacing: 9) {
      Text(dna.title).font(.title2.bold()).accessibilityAddTraits(.isHeader)
      if let gene = sample.history.last {
        Text("\(gene.name) · Grado \(Int(dna[gene]))")
          .font(.headline).foregroundStyle(Color.tissue)
        if gene == .fin, let path = dna.finPath {
          Text(path == .sail ? "Vela · Virate più strette" : "Getto · Scatto più potente")
        }
        Text(gene.effect).font(.callout)
        if let imprint = sample.imprint {
          Label(imprint.crest, systemImage: "crown.fill").foregroundStyle(Color.tissue)
          Text(
            "Primo organo della stirpe · \(imprint.name)"
          )
          .font(.callout)
        }
        ForEach(traits, id: \.self) { trait in
          Label(trait, systemImage: "link").font(.callout.bold()).foregroundStyle(Color.tissue)
        }
      } else {
        Text("La prima forma").font(.headline).foregroundStyle(Color.tissue)
        Text("Il flagello spinge la cellula. Sotto la membrana pulsa il nucleo.")
          .font(.callout)
        if last == 0 { Text("La prima mutazione apparirà qui.").font(.callout) }
      }
    }.fixedSize(horizontal: false, vertical: true)
  }
}
