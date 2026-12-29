import SwiftUI

struct MissionLog: View {
  @ObservedObject var game: Game
  @State private var roadmap = false
  private var w: World { game.world }
  private var chapter: Chapter { w.chapter }
  private var ledger: Mastery { w.mastery }
  private var gold: Color { Color(red: 1, green: 0.81, blue: 0.46) }
  private var complete: Bool { chapter == .victory }

  var body: some View {
    VStack(alignment: .leading, spacing: 12) {
      HStack {
        Text(
          complete
            ? "ESODO COMPIUTO"
            : "ESODO   /   \(chapter.rawValue + 1) DI \(Chapter.victory.rawValue)"
        )
        .font(.caption.bold()).tracking(1.6).foregroundStyle(complete ? gold : Color.tissue)
        Spacer()
        Label(World.pearlLabel(w.pearls), systemImage: "circle.hexagongrid.fill")
          .font(.caption.bold().monospacedDigit()).foregroundStyle(gold)
      }
      HStack(spacing: 4) {
        ForEach(0..<Chapter.victory.rawValue, id: \.self) { i in
          Capsule().fill(
            i < chapter.rawValue
              ? Color.tissue : i == chapter.rawValue ? gold : Color.white.opacity(0.18)
          )
          .frame(height: 4)
        }
      }.accessibilityHidden(true)
      Text(chapter.title).font(.title2.bold()).accessibilityIdentifier("mission-title")
      Text(chapter.goal).font(.subheadline).fixedSize(horizontal: false, vertical: true)
      if complete, let land = w.shore ?? w.dormantShore, let finish = land.brood.finish {
        let start = w.family?.past.last?.endTick ?? 0
        Label(
          "Colonie fondate in \(max(0, finish - start) / 60) s   ·   \(w.trophies.count) patti",
          systemImage: "laurel.leading"
        )
        .foregroundStyle(gold).font(.subheadline.bold())
        Text("Hai guadagnato la tinta Alba. Indossala da Menu › Shop › Trofei.")
          .font(.footnote).foregroundStyle(Color.tissue)
      } else {
        Label(w.missionLine, systemImage: "location.north.circle.fill")
          .font(.footnote.weight(.medium)).foregroundStyle(Color.tissue)
          .fixedSize(horizontal: false, vertical: true)
      }
      Button {
        game.nursery = true
      } label: {
        HStack {
          Label("Vivaio", systemImage: "leaf.fill")
          Spacer()
          Text("2 perle per dose").font(.caption.bold())
          Image(systemName: "chevron.forward")
        }
      }.accessibilityIdentifier("grow")
      Text("Ogni tappa e ogni prova valgono una perla. Il saldo dura per questa vita.")
        .font(.caption).foregroundStyle(.secondary)
      DisclosureGroup("Percorso della stirpe", isExpanded: $roadmap) {
        VStack(alignment: .leading, spacing: 12) {
          ForEach(Chapter.allCases, id: \.rawValue) { step in
            HStack(alignment: .top, spacing: 10) {
              Image(
                systemName: step.rawValue < chapter.rawValue || complete
                  ? "checkmark.circle.fill" : step == chapter ? "circle.inset.filled" : "circle"
              )
              .foregroundStyle(step == chapter ? gold : Color.tissue)
              VStack(alignment: .leading, spacing: 3) {
                Text(step.title).font(.subheadline.bold())
                Text(step.goal).font(.caption).fixedSize(horizontal: false, vertical: true)
              }
            }
          }
        }.padding(.top, 8)
      }.font(.subheadline.bold())
      Divider()
      Text("PROVE DEGLI ORGANI   ·   \(ledger.total)/8")
        .font(.caption.bold()).tracking(1.1).foregroundStyle(Color.tissue)
      Text(
        "Puoi avanzare senza cacciare in mare. Le prove attive progrediscono insieme. Scegline una da seguire durante il nuoto."
      )
      .font(.footnote).fixedSize(horizontal: false, vertical: true)
      ForEach(Gene.allCases, id: \.self) { gene in
        trial(gene)
      }
    }
  }

  private func trial(_ gene: Gene) -> some View {
    let owned = w.player.dna[gene] > 0
    let done = ledger.earned(gene)
    let pinned = ledger.tracked == gene
    return HStack(spacing: 10) {
      VStack(alignment: .leading, spacing: 4) {
        Text(gene.name).font(.subheadline.bold()).foregroundStyle(done ? gold : .white)
        Text(gene.trial).font(.caption).fixedSize(horizontal: false, vertical: true)
        if owned && !done {
          ProgressView(value: Float(ledger.count(gene)) / Float(gene.quota)).tint(Color.tissue)
        }
      }
      Spacer(minLength: 0)
      if done {
        Label("+1", systemImage: "checkmark.seal.fill").foregroundStyle(gold)
      } else if owned {
        Button(pinned ? "Rimuovi" : "Segui") { game.follow(pinned ? nil : gene) }
          .buttonStyle(Glass(active: pinned)).accessibilityIdentifier("follow-\(gene.rawValue)")
      } else {
        Image(systemName: "lock").foregroundStyle(.secondary).accessibilityLabel(
          "Sviluppa l’organo")
      }
    }.padding(10).background(Color.lagoonInk.opacity(0.62), in: RoundedRectangle(cornerRadius: 13))
  }
}
