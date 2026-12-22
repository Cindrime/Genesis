import SwiftUI

struct ProvinceMap: View {
  let world: World
  @State private var marked: Province?
  @Environment(\.dynamicTypeSize) private var textSize

  private var choice: Province {
    marked ?? world.regions?.inside ?? Province.allCases.min {
      ($0.center - world.player.pos).length < ($1.center - world.player.pos).length
    } ?? .amber
  }

  private func tint(_ zone: Province) -> Color {
    guard let local = world.regions?[zone] else { return .secondary }
    if local.phase == .bleached { return .orange }
    if local.phase == .extinct { return .secondary }
    let dye = zone.pigment
    return Color(red: Double(dye.x), green: Double(dye.y), blue: Double(dye.z))
  }

  private var chart: some View {
    Canvas { context, size in
      let axis = min(size.width, size.height) / 2
      let unit = axis / 24
      func point(_ p: V) -> CGPoint {
        CGPoint(x: size.width / 2 + CGFloat(p.x) * unit, y: size.height / 2 + CGFloat(p.y) * unit)
      }
      func ring(_ p: V, _ r: CGFloat) -> Path {
        let c = point(p)
        return Path(ellipseIn: CGRect(x: c.x-r, y: c.y-r, width: r*2, height: r*2))
      }
      for r: CGFloat in [7, 14, 22] {
        let circle = ring(.zero, unit * r)
        context.stroke(circle, with: .color(.white.opacity(r == 22 ? 0.44 : 0.12)), lineWidth: 0.8)
      }
      for p in World.vents {
        context.fill(ring(p, 2), with: .color(.orange.opacity(0.9)))
      }
      for zone in Province.allCases {
        let target = ring(zone.center, unit * CGFloat(Province.radius))
        let color = tint(zone)
        context.fill(target, with: .color(color.opacity(zone == choice ? 0.48 : 0.18)))
        context.stroke(target, with: .color(color), lineWidth: zone == choice ? 2 : 1)
        let count = world.regions?[zone].residents ?? 0
        let label = Text(count == 0 ? "×" : String(count)).font(.caption.bold()).foregroundColor(.white)
        context.draw(label, at: point(zone.center))
      }
      var track = Path()
      track.move(to: point(world.player.pos))
      track.addLine(to: point(choice.center))
      context.stroke(track, with: .color(.white.opacity(0.68)), style: StrokeStyle(lineWidth: 1, dash: [2,3]))
      context.fill(ring(world.player.pos, 6), with: .color(.black.opacity(0.7)))
      context.fill(ring(world.player.pos, 3.8), with: .color(.white))
    }.frame(width: 149, height: 149).accessibilityHidden(true)
  }

  private func detail(_ zone: Province, _ entry: ProvinceLedger.Entry) -> some View {
    VStack(alignment: .leading, spacing: 5) {
      Text(zone.name.uppercased()).font(.caption.bold()).tracking(1.7).foregroundStyle(tint(zone))
      Text(zone.form).font(.headline)
      Text(entry.phase.name + " · " + entry.phase.effect).font(.footnote.weight(.medium))
      ProgressView(value: Double(entry.reserve)).tint(tint(zone))
        .accessibilityLabel("Riserva biologica")
      Text("Visite \(entry.visits)   Nascite \(entry.births)   Perdite \(entry.losses)")
        .font(.caption.monospacedDigit()).foregroundStyle(.white.opacity(0.82))
      if entry.phase == .extinct {
        let event = entry.lastCause?.label ?? "Ultimo esemplare perduto"
        Text("Archivio · \(entry.changed / 60) s · " + event).font(.footnote.bold()).foregroundStyle(.orange)
      } else {
        Text(zone.species.displayName + " · " + zone.adaptation.name)
          .font(.footnote).foregroundStyle(.white.opacity(0.84))
      }
    }.fixedSize(horizontal: false, vertical: true)
      .frame(maxWidth: .infinity, alignment: .leading)
  }

  private func key(_ zone: Province, _ entry: ProvinceLedger.Entry) -> some View {
    Button { marked = zone } label: {
      HStack(spacing: 5) {
        Image(systemName: entry.residents == 0 ? "xmark.circle" : zone == choice ? "circle.inset.filled" : "circle")
          .foregroundStyle(tint(zone))
        Text(zone.name).lineLimit(1).minimumScaleFactor(0.75)
        Spacer(minLength: 3)
        Text(String(entry.residents) + "/2").monospacedDigit()
      }.font(.footnote.bold()).padding(.horizontal, 10).frame(minHeight: 44)
        .background(tint(zone).opacity(zone == choice ? 0.22 : 0.075), in: RoundedRectangle(cornerRadius: 12))
    }.buttonStyle(.plain)
      .accessibilityLabel(zone.name + ", " + entry.phase.name)
      .accessibilityValue("\(entry.residents) esemplari, distanza \(Int((zone.center - world.player.pos).length))")
      .accessibilityAddTraits(zone == choice ? .isSelected : [])
  }

  var body: some View {
    if let atlas = world.regions {
      let layout = textSize.isAccessibilitySize ? AnyLayout(VStackLayout()) : AnyLayout(HStackLayout(spacing: 14))
      layout {
        chart
        detail(choice, atlas[choice])
      }
      LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: textSize.isAccessibilitySize ? 1 : 2)) {
        ForEach(Province.allCases, id: \.self) { zone in key(zone, atlas[zone]) }
      }
      Text("Il punto bianco indica dove sei. I punti arancio indicano le sorgenti. Se resta un solo esemplare, allontanati di almeno sette unità dal nido per permettere una nuova nascita.")
        .font(.footnote).foregroundStyle(.white.opacity(0.8))
      Text("Le lanterne alimentano le colonie. Le tempeste e la caccia ne consumano le riserve. Dopo l’ultima morte la specie può tornare, ma la sua varietà locale si estingue per questa partita.")
        .font(.footnote).foregroundStyle(.white.opacity(0.8))
    } else {
      Text("Nuota per iniziare il censimento delle quattro colonie.").font(.footnote)
    }
  }
}
