import SwiftUI

struct TraitTree: View {
  @ObservedObject var game: Game
  let selected: Trait

  private var world: World { game.world }
  private var dna: DNA { world.player.dna }
  private var offer: TraitOffer { world.offer(selected) }
  private var advice: String {
    if dna.genome?.has(selected) == true { return "Innesto permanente · " + selected.track }
    let gains = dna.unlocks(selected)
    if !gains.isEmpty && offer.previewable {
      return "Fusione · " + gains.map(\.name).joined(separator: " + ")
    }
    if selected.tier == 1 {
      let pairs = Synthesis.allCases.filter {
        $0.pair.0 == selected.family || $0.pair.1 == selected.family
      }
      let others = pairs.map { $0.pair.0 == selected.family ? $0.pair.1.name : $0.pair.0.name }
      if !others.isEmpty { return "Fusione con innesti · " + others.joined(separator: " o ") }
    }
    return "Grado \(selected.tier) · \(selected.track)"
  }

  var body: some View {
    VStack(spacing: 5) {
      HStack {
        Button {
          var next = game.study
          next.trait = nil
          next.fraction = 1
          game.study = next
        } label: {
          Label(selected.family.name, systemImage: "chevron.backward")
        }
        .buttonStyle(Glass())
        .accessibilityLabel("Torna agli organi")
        .accessibilityIdentifier("trait-return")
        Spacer()
        Text("BIOMASSA  \(world.mass)").tracking(1).font(.caption.bold())
          .foregroundStyle(Color.tissue)
      }.lineLimit(1).minimumScaleFactor(0.65)
      ScrollView {
        VStack(spacing: 7) {
          HStack(alignment: .top, spacing: 8) {
            branch(0)
            branch(1)
          }
          Text(advice).font(.caption.bold()).foregroundStyle(Color.tissue)
            .fixedSize(horizontal: false, vertical: true)
        }.padding(1)
      }.scrollBounceBehavior(.basedOnSize)
      Text(selected.effect).font(.footnote.weight(.medium)).lineLimit(2)
        .minimumScaleFactor(0.75).fixedSize(horizontal: false, vertical: true)
      if selected.tier == 1 && offer.previewable {
        Text("L’innesto esclude l’altro ramo per questo ciclo.")
          .font(.caption).lineLimit(1).minimumScaleFactor(0.75).foregroundStyle(.orange)
      }
      Button {
        game.specialize(selected)
      } label: {
        Text(offer.prompt).frame(maxWidth: .infinity).lineLimit(1).minimumScaleFactor(0.7)
      }.buttonStyle(Glass(active: offer.ready)).disabled(!offer.ready)
        .accessibilityIdentifier("trait-buy")
    }
  }

  private func branch(_ index: Int) -> some View {
    let track = Trait.tree(for: selected.family).filter { $0.branch == index }
    return VStack(spacing: 6) {
      Text(track[0].track.uppercased()).tracking(1.5).font(.caption2.bold())
        .foregroundStyle(Color.tissue)
      ForEach(track) { trait in
        let owned = dna.genome?.has(trait) == true
        let available = world.offer(trait).previewable
        Button {
          var next = game.study
          next.trait = trait
          next.fraction = 1
          game.study = next
        } label: {
          HStack(spacing: 5) {
            Image(systemName: owned ? "checkmark.circle.fill" : available ? "plus.circle" : "lock")
              .font(.caption)
            Text(trait.name).lineLimit(1).minimumScaleFactor(0.65)
            Spacer(minLength: 0)
            if !owned { Text("\(trait.cost)").font(.caption2.monospacedDigit()) }
          }.frame(maxWidth: .infinity)
        }.buttonStyle(Glass(active: selected == trait))
          .accessibilityLabel(trait.name + " · " + world.offer(trait).prompt)
          .accessibilityAddTraits(selected == trait ? .isSelected : [])
          .accessibilityIdentifier("trait-\(trait.id)")
      }
    }.frame(maxWidth: .infinity).background {
      Rectangle().fill(Color.tissue.opacity(0.36)).frame(width: 1.5)
        .padding(.top, 24).padding(.bottom, 16)
    }
  }
}
