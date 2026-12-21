import SwiftUI

struct PopulationPanel: View {
  let snapshot: Census
  @Environment(\.dynamicTypeSize) private var textSize

  private var columns: [GridItem] {
    Array(
      repeating: GridItem(.flexible(), spacing: 18), count: textSize.isAccessibilitySize ? 1 : 2)
  }

  var body: some View {
    VStack(alignment: .leading, spacing: 12) {
      HStack {
        Text("POPOLAZIONE").font(.caption.bold()).tracking(1.5).foregroundStyle(Color.tissue)
        Spacer()
        Text("Generazione " + String(snapshot.oldestGeneration)).font(.caption.monospacedDigit())
      }
      HStack(spacing: 10) {
        counter("Vivi", snapshot.living)
        counter("Stirpi", snapshot.families)
        counter("Nuovi arrivi", snapshot.entries)
      }
      Text("Portatori di organi acquisiti").font(.subheadline.bold())
      LazyVGrid(columns: columns, spacing: 10) {
        ForEach(Census.traits, id: \.self) { gene in
          meter(gene, count: snapshot.carriers[gene] ?? 0)
        }
      }
      Text(snapshot.fieldAdvice)
        .font(.footnote).foregroundStyle(.white.opacity(0.9)).fixedSize(
          horizontal: false, vertical: true)
      if snapshot.insulated > 0 {
        Label(
          "Isolamento elettrico · " + String(snapshot.insulated) + " su " + String(snapshot.living),
          systemImage: "bolt.slash.fill"
        )
        .font(.footnote.bold()).foregroundStyle(.orange)
      }
      Text(
        (snapshot.favored == nil ? "" : "La freccia indica il tratto favorito. ")
          + "Gli arrivi comprendono nascite e immigrazioni dall’inizio della partita."
      )
      .font(.caption).foregroundStyle(.white.opacity(0.74)).fixedSize(
        horizontal: false, vertical: true)
    }
  }

  private func counter(_ name: String, _ count: Int) -> some View {
    VStack(alignment: .leading, spacing: 1) {
      Text(String(count)).font(.system(.title2, design: .rounded, weight: .semibold))
        .monospacedDigit()
      Text(name).font(.caption)
    }.padding(.horizontal, 12).padding(.vertical, 7)
      .frame(maxWidth: .infinity, alignment: .leading)
      .background(Color.lagoonInk.opacity(0.55), in: RoundedRectangle(cornerRadius: 12))
      .accessibilityElement(children: .ignore).accessibilityLabel(name).accessibilityValue(
        String(count))
  }

  private func meter(_ gene: Gene, count: Int) -> some View {
    let favored = snapshot.favored == gene
    let tint = favored ? Color.tissue : Color(red: 0.53, green: 0.79, blue: 1)
    return VStack(spacing: 4) {
      HStack(spacing: 4) {
        Text(gene.name)
        if favored { Image(systemName: "arrow.up.right").font(.caption2.bold()) }
        Spacer()
        Text(String(count)).monospacedDigit()
      }.font(.footnote.weight(.medium)).foregroundStyle(favored ? Color.tissue : Color.white)
      ProgressView(value: Double(count), total: Double(max(1, snapshot.living))).tint(tint)
    }.accessibilityElement(children: .ignore)
      .accessibilityLabel(gene.name + (favored ? ", favorito in questo ambiente" : ""))
      .accessibilityValue(String(count) + " su " + String(snapshot.living))
  }
}
