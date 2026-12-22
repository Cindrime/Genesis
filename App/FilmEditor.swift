import SwiftUI

struct FilmEditor: View {
  @ObservedObject var film: FilmSession
  var haptics: Bool
  var dismiss: () -> Void
  @State private var aiming = false

  var body: some View {
    GeometryReader { geo in
      let compact = geo.size.width < 690
      HStack(spacing: compact ? 7 : 12) {
        VStack(spacing: 5) {
          HStack {
            Button(action: dismiss) { Label("Fotocamera", systemImage: "chevron.backward") }
            Spacer(minLength: 4)
            if film.busy { ProgressView().tint(Color.tissue) }
            Button { film.recipe = FilmRecipe() } label: { Image(systemName: "arrow.counterclockwise") }
              .accessibilityLabel("Ripristina l’originale")
          }
          proof
          Text("Tocca la foto per spostare il fuoco")
            .font(.footnote.weight(.medium)).foregroundStyle(Color.tissue)
            .lineLimit(1).minimumScaleFactor(0.7)
            .padding(.bottom, 8)
        }
        VStack(alignment: .leading, spacing: 10) {
          Text("CAMERA OSCURA").tracking(2.4).font(.caption.bold()).foregroundStyle(Color.tissue)
          ScrollView {
            VStack(alignment: .leading, spacing: 8) {
              toneStrip(compact)
              control("Esposizione", icon: "sun.max", value: $film.recipe.ev, limits: -1.5...1.5,
                      reading: String(format: "%+.1f EV", film.recipe.stops))
              control("Sfocatura", icon: "camera.aperture", value: $film.recipe.softness, limits: 0...1,
                      reading: "\(Int((film.recipe.softness * 100).rounded()))%")
              if let issue = film.issue { Text(issue).font(.footnote) }
              if film.output != nil {
                Label("Copia a piena risoluzione", systemImage: "checkmark.circle.fill")
                  .font(.caption.bold()).foregroundStyle(Color.tissue)
              }
            }
          }
          export
        }
        .padding(13).frame(width: min(327, geo.size.width * 0.40)).lagoonPanel()
      }
      .padding(.vertical, 9)
      .padding(.horizontal, 8)
    }
    .background(Color(red: 0.002, green: 0.026, blue: 0.054).ignoresSafeArea())
    .accessibilityAction(.escape, dismiss)
  }

  @ViewBuilder private var proof: some View {
    if let image = film.image {
      Image(uiImage: image)
        .resizable().scaledToFit()
        .overlay {
          GeometryReader { region in
            let size = region.size
            Color.clear.contentShape(Rectangle())
              .gesture(SpatialTapGesture().onEnded { tap in
                guard size.width > 0, size.height > 0 else { return }
                var choice = film.recipe
                choice.focus(V(Float(tap.location.x / size.width), Float(tap.location.y / size.height)))
                if choice.softness == 0 { choice.softness = 0.52 }
                film.recipe = choice
                aiming.toggle()
              })
            if film.recipe.softness > 0 {
              Circle().stroke(Color.tissue, style: StrokeStyle(lineWidth: 1, dash: [4, 3]))
                .frame(width: 56, height: 56)
                .shadow(color: .black, radius: 3)
                .position(x: size.width * CGFloat(film.recipe.focal.x), y: size.height * CGFloat(film.recipe.focal.y))
                .allowsHitTesting(false)
            }
          }.clipped()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .sensoryFeedback(.selection, trigger: aiming) { _, _ in haptics }
        .accessibilityLabel("Anteprima. \(film.recipe.tone.rawValue).")
        .accessibilityAction(named: Text("Fuoco al centro")) { film.recipe.focus([0.5, 0.5]) }
    } else {
      Color.clear.frame(maxWidth: .infinity, maxHeight: .infinity)
    }
  }

  private func toneStrip(_ compact: Bool) -> some View {
    LazyVGrid(columns: [GridItem(.adaptive(minimum: compact ? 82 : 88), spacing: 5)], spacing: 6) {
      ForEach(FilmTone.allCases, id: \.self) { tone in
        let lit = tone == film.recipe.tone
        Button { film.recipe.tone = tone } label: {
          Text(tone.rawValue).font(.caption.bold()).lineLimit(1).minimumScaleFactor(0.68)
            .frame(maxWidth: .infinity, minHeight: 44)
            .foregroundStyle(lit ? Color.lagoonInk : Color.white)
            .background(lit ? Color.tissue : Color.lagoonInk, in: RoundedRectangle(cornerRadius: 13))
        }.buttonStyle(.plain)
          .accessibilityAddTraits(lit ? .isSelected : [])
      }
    }
  }

  private func control(_ name: String, icon: String, value: Binding<Float>,
                       limits: ClosedRange<Float>, reading: String) -> some View {
    VStack(spacing: 1) {
      HStack {
        Label(name, systemImage: icon)
        Spacer()
        Text(reading).monospacedDigit().foregroundStyle(Color.tissue)
      }.font(.caption.weight(.medium)).lineLimit(1).minimumScaleFactor(0.76)
      Slider(value: value, in: limits)
        .frame(minHeight: 44).accessibilityLabel(name).accessibilityValue(reading)
    }
  }

  @ViewBuilder private var export: some View {
    if let file = film.output {
      ShareLink(item: file) {
        Label("Esporta copia", systemImage: "square.and.arrow.up").frame(maxWidth: .infinity)
      }.buttonStyle(Glass(active: true)).accessibilityIdentifier("proof-share")
    } else if film.issue != nil {
      Button(action: film.retry) { Text("Riprova").frame(maxWidth: .infinity) }
    } else {
      Button(action: film.printImage) {
        Label("Crea copia", systemImage: "wand.and.stars").frame(maxWidth: .infinity)
      }
      .buttonStyle(Glass(active: true)).disabled(film.busy)
      .accessibilityIdentifier("proof-print")
    }
  }
}
