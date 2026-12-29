import SwiftUI

struct ShoreReadout: View {
  let world: World
  let land: Shore

  private var guide: ShoreGuide? { world.shoreGuide }
  private let amber = Color(red: 1, green: 0.79, blue: 0.42)

  var body: some View {
    ZStack(alignment: .top) {
      VStack(spacing: 4) {
        if let hint = guide {
          HStack(spacing: 8) {
            if let d = hint.direction {
              Image(systemName: "arrow.right.circle.fill")
                .rotationEffect(.radians(Double(atan2(d.y, d.x))))
                .font(.system(size: 19))
                .accessibilityLabel(
                  SeedGuide(point: .zero, bearing: d.unit, distance: d.length).direction)
            }
            Text(hint.message).font(.caption.bold()).lineLimit(1).minimumScaleFactor(0.7)
          }
          .foregroundStyle(hint.danger ? Color.orange : amber)
          .padding(.horizontal, 12).padding(.vertical, 6)
          .background(Color.lagoonInk.opacity(0.94), in: Capsule())
          .accessibilityElement(children: .combine)
        }
        if !land.alphaDefeated && (world.player.pos - Shore.nest).length < 8,
          world.animals.indices.contains(1)
        {
          meter("ALFA", amount: world.animals[1].hp / 100, tint: .pink)
          if land.windup > 0 {
            meter("ONDA", amount: 1 - land.windup / Shore.chargeTime, tint: .orange)
          }
        } else if land.brood.guarding > 0 {
          meter("SCHIUSA", amount: land.brood.guarding / Clutch.guardTime, tint: .mint)
        } else if land.brood.carrying {
          meter("UOVO", amount: land.brood.moisture / Clutch.duration, tint: land.brood.moisture < 6 ? .pink : amber)
        } else if land.roots > 0 && !land.settled {
          meter("NIDO", amount: land.roots / Shore.rootTime, tint: .mint)
        }
      }.frame(maxWidth: 340)
      HStack {
        Spacer()
        chart
      }
    }.allowsHitTesting(false)
  }

  private func meter(_ name: String, amount: Float, tint: Color) -> some View {
    HStack(spacing: 8) {
      Text(name).tracking(1).font(.caption2.bold())
      ProgressView(value: amount).tint(tint).frame(width: 128)
    }.padding(.horizontal, 12).padding(.vertical, 4)
      .background(Color.lagoonInk.opacity(0.84), in: Capsule())
  }

  private var chart: some View {
    Canvas { context, size in
      let scale = size.width / 47
      func point(_ p: V) -> CGPoint {
        CGPoint(
          x: size.width * 0.5 + CGFloat(p.x) * scale, y: size.height * 0.5 + CGFloat(p.y) * scale)
      }
      func dot(_ p: V, _ radius: CGFloat, _ color: Color) {
        let c = point(p)
        let box = CGRect(x: c.x - radius, y: c.y - radius, width: radius * 2, height: radius * 2)
        context.fill(Path(ellipseIn: box), with: .color(color))
      }
      for (i, p) in Shore.pools.enumerated() {
        dot(p, scale * CGFloat(Shore.poolRadius), land.visited.contains(i) ? .mint : .blue)
        if land.brood.pools.contains(i) {
          dot(p, scale * 1.65, .black)
          dot(p, scale, .mint)
        } else if land.brood.carrying && land.brood.accepts(i) {
          dot(p, scale * 1.55, amber)
        }
        if i == 0 { dot(p, 2, .black) }
      }
      for p in Shore.hazards { dot(p, scale * CGFloat(Shore.hazardRadius), .red) }
      let distance = world.player.dna.sight * world.player.sightFactor
      for p in world.food where (world.player.pos - p).length < distance { dot(p, 1.15, amber) }
      for a in world.animals.dropFirst()
      where a.hp > 0 && (world.player.pos - a.pos).length < distance {
        dot(a.pos, a.rank >= 2 ? 2 : 1.35, a.rank >= 2 ? .pink : .green)
      }
      dot(Shore.nest, 4, land.alphaDefeated ? .mint : .orange)
      dot(Shore.nest, 2, land.settled && !land.brood.carrying && land.brood.finish == nil ? amber : .black)
      dot(world.player.pos, 4.2, .black)
      dot(world.player.pos, 2.8, .white)
    }
    .frame(width: 86, height: 86)
    .background(Color.lagoonInk.opacity(0.8), in: Circle())
    .overlay(Circle().stroke(amber.opacity(0.4)))
    .accessibilityLabel("Mappa terrestre, \(land.visited.count) pozze visitate")
  }
}

struct ShoreActions: View {
  @ObservedObject var game: Game
  let land: Shore
  let onAdapt: () -> Void
  let onReturn: () -> Void

  var body: some View {
    VStack(spacing: 6) {
      if land.adaptation < 3 {
        Button(action: onAdapt) {
          Label(land.nextOrgan + " · \(land.cost)", systemImage: "leaf.fill")
            .lineLimit(1).minimumScaleFactor(0.72)
        }.buttonStyle(Glass(active: game.world.canAdapt)).disabled(!game.world.canAdapt)
          .accessibilityIdentifier("land-adapt")
      }
      if game.world.canSubmerge {
        Button(action: onReturn) {
          Label("Torna in mare", systemImage: "water.waves")
        }.buttonStyle(Glass()).accessibilityIdentifier("land-leave")
      }
    }
  }
}

struct ShoreArrival: View {
  let elapsed: Float
  var body: some View {
    // Stay in sync with the emerging camera even if the app is paused
    // or a new set of shoreline materials takes longer to become visible.
    let t = min(1, max(0, Double(elapsed - 0.28) / 0.92))
    let fade = 1 - t * t * (3 - 2 * t)
    LinearGradient(
      colors: [Color(red: 0.99, green: 0.56, blue: 0.32),
               Color(red: 0.98, green: 0.86, blue: 0.62),
               Color(red: 0.13, green: 0.69, blue: 0.76)],
      startPoint: .top, endPoint: .bottom
    )
    .ignoresSafeArea().allowsHitTesting(false).opacity(fade * 0.91)
  }
}
