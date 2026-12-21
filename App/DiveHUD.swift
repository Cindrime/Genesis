import SwiftUI

struct DiveHUD: View {
  @ObservedObject var game: Game
  @GestureState private var stick = V.zero
  private var w: World { game.world }
  private var dna: DNA { w.player.dna }
  private var warning: String? {
    if let alert = w.ventAlert, alert.inside { return alert.message }
    if w.incoming != nil { return "Scarica · Schiva di lato" }
    if let alert = w.ventAlert { return alert.message }
    if w.ocean.depth > w.safeDepth { return "Pressione critica · Risali" }
    if w.ocean.temperature > 39 { return "Calore estremo" }
    if w.player.energy < 15 {
      return game.guidance && w.seedGuide != nil ? "Energia critica · Segui la freccia" : "Energia critica · Cerca i semi"
    }
    if w.chargeLevel > 0 {
      if w.player.cooldown > 0 { return "Attendi il recupero" }
      if w.player.energy < w.attackCost(w.chargeLevel) { return "Energia insufficiente" }
      return w.chargeLevel >= 1 ? "Rilascia per colpire" : "Carica · \(Int(w.chargeLevel * 100))%"
    }
    if w.counterTarget != nil { return "Spine · Evita i fianchi" }
    if let finish = w.homecoming, w.tick - finish.tick < 360 {
      return "Ritorno alla Culla · Ciclo compiuto"
    }
    if w.ocean.giant != nil { return nil }
    if w.player.silentDrift { return "Deriva silenziosa" }
    if w.player.injury > 0 { return "Pinna ferita" }
    if w.ocean.temperature < 9 { return "Freddo · Consumo elevato" }
    if w.kills < w.requiredKills { return "Caccia · \(w.kills) / \(w.requiredKills)" }
    if dna.total == 0 {
      return w.mass < 4 ? "Segui i semi verdi · \(w.mass) / 4" : "Sviluppa il primo organo"
    }
    if dna.stage == 3 && w.homecoming == nil && w.tick % 900 < 210 { return w.objective }
    return nil
  }
  private var warningTint: Color {
    if w.ventAlert?.inside == true { return .orange }
    if w.incoming != nil { return Color(red: 1, green: 0.67, blue: 1) }
    if w.ocean.depth > w.safeDepth || w.ventAlert != nil || w.counterTarget != nil
      || w.ocean.temperature > 39 || w.player.energy < 15 { return .orange }
    return .white
  }
  private var available: Bool {
    !w.dead
      && Gene.allCases.contains {
        MutationOffer($0, dna: dna, mass: w.mass, kills: w.kills, goal: w.requiredKills).ready
      }
  }
  var body: some View {
    VStack(spacing: 4) {
      toolbar
      ZStack(alignment: .top) {
        VStack(spacing: 4) {
          if let giant = w.ocean.giant {
            TitanReadout(giant: giant, player: w.player.pos)
          }
          if let message = warning {
            Text(message).font(.caption.bold()).lineLimit(1).minimumScaleFactor(0.75)
              .foregroundStyle(warningTint)
              .padding(.horizontal, 12).padding(.vertical, 6)
              .background(Color.lagoonInk.opacity(0.90), in: Capsule())
          }
        }
        .frame(maxWidth: 334)
        if dna[.antenna] > 0 {
          HStack {
            Spacer()
            Sonar(world: w)
          }
        }
      }
      Spacer(minLength: 0)
      controls
    }.padding(.horizontal, 8).padding(.vertical, 10)
      .overlay {
        if w.player.hp < 32 || w.player.action == .hit {
          RoundedRectangle(cornerRadius: 34).stroke(Color.red.opacity(0.52), lineWidth: 16)
            .blur(radius: 17).ignoresSafeArea().allowsHitTesting(false)
        }
      }
      .onDisappear { game.input = Input() }
  }
  private func bar(_ value: Float, _ color: Color, _ icon: String, _ label: String) -> some View {
    HStack(spacing: 6) {
      Image(systemName: icon).font(.caption).frame(width: 15)
      Capsule().fill(.white.opacity(0.16)).frame(width: 96, height: 5)
        .overlay(alignment: .leading) {
          Capsule().fill(color).frame(width: CGFloat(max(0, min(100, value))) * 0.96)
        }
    }.foregroundStyle(color).accessibilityElement(children: .ignore).accessibilityLabel(label)
      .accessibilityValue("\(Int(value)) su 100")
  }
  private var toolbar: some View {
    HStack(spacing: 8) {
      VStack(alignment: .leading, spacing: 4) {
        bar(w.player.hp, .pink, "heart.fill", "Salute")
        bar(w.player.energy, w.player.energy < 15 ? .orange : .tissue, "bolt.fill", "Energia")
      }.padding(9).background(Color.lagoonInk.opacity(0.65), in: RoundedRectangle(cornerRadius: 14))
      .overlay {
        if game.guidance, let seed = w.seedGuide {
          // The badge must always begin below the actual scaled bar stack.
          GeometryReader { bars in
            SeedBearing(guide: seed, energy: w.player.energy)
              .offset(y: bars.size.height + 6)
          }.allowsHitTesting(false)
        }
      }
      Spacer(minLength: 0)
      VStack(spacing: 2) {
        Text(w.ocean.biome.name).font(.subheadline.bold()).lineLimit(1)
        Text(
          "\(Int(w.ocean.depth)) m   ·   \(Int(w.ocean.temperature)) °C   ·   \(Int(w.ocean.pressure)) atm"
        )
        .font(.caption.monospacedDigit()).foregroundStyle(Color.tissue)
      }.minimumScaleFactor(0.7)
        .padding(.horizontal, 12).padding(.vertical, 5)
        .background(Color.lagoonInk.opacity(0.84), in: RoundedRectangle(cornerRadius: 14))
        .accessibilityElement(children: .combine)
      Spacer(minLength: 0)
      if w.threats {
        Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(.orange)
          .accessibilityLabel("Pericolo")
      }
      Button {
        game.lab()
      } label: {
        Label("Evolvi · \(w.mass)", systemImage: "sparkles")
      }.buttonStyle(Glass(active: available)).disabled(w.dead)
      Button {
        game.pause()
      } label: {
        Image(systemName: "pause.fill")
      }.accessibilityLabel("Pausa")
    }
  }
  private var controls: some View {
    HStack(alignment: .bottom, spacing: 12) {
      Circle().fill(Color.lagoonInk.opacity(0.45)).overlay(Circle().stroke(.white.opacity(0.24)))
        .frame(width: 124, height: 124)
        .overlay(
          Circle().fill(Color.tissue.opacity(0.6)).frame(width: 47)
            .offset(x: CGFloat(stick.x) * 40, y: CGFloat(stick.y) * 40)
        )
        .contentShape(Circle())
        .gesture(
          DragGesture(minimumDistance: 0, coordinateSpace: .local).updating($stick) { d, state, _ in
            state = SwimStick.movement(V(Float(d.location.x - 62), Float(d.location.y - 62)))
          }
        ).onChange(of: stick) { _, dir in game.input.move = dir }
        .accessibilityLabel("Direzione di nuoto")
      VStack(spacing: 8) {
        HoldControl(icon: "chevron.up", name: "Risali", size: 46) { down in
          if down || game.input.dive < 0 { game.input.dive = down ? -1 : 0 }
        }
        HoldControl(icon: "chevron.down", name: "Immergiti", size: 46) { down in
          if down || game.input.dive > 0 { game.input.dive = down ? 1 : 0 }
        }
      }
      Spacer(minLength: 0)
      VStack(spacing: 0) {
        HoldControl(icon: "arrow.up.right", name: "Carica", size: 56, level: w.chargeLevel) {
          game.input.charge = $0
        }
        Button {
          game.input.dash = true
        } label: {
          Image(systemName: "forward.fill").font(.title3).frame(width: 56, height: 56).background(
            Color.lagoonInk.opacity(0.65), in: Circle()
          ).overlay(Circle().stroke(.white.opacity(0.3)))
        }.buttonStyle(.plain).padding(.top, 9).opacity(
          w.player.rest > 0 || w.player.energy < 14 + 3 * dna[.fin] ? 0.42 : 1
        ).accessibilityLabel("Scatto")
      }
      HoldControl(
        icon: dna[.volt] > 0 ? "bolt.fill" : "scope",
        name: (dna[.volt] > 0 ? "Scarica" : "Morso")
          + (w.counterTarget == nil ? "" : ", rischio di spine"),
        size: 86
      ) {
        game.input.attack = $0
      }.overlay {
        if w.counterTarget != nil {
          Circle().stroke(Color.orange, lineWidth: 3).allowsHitTesting(false)
        }
      }.opacity(w.player.cooldown > 0 || w.player.energy < w.attackCost(0) ? 0.58 : 1)
    }
  }
}

private struct SeedBearing: View {
  let guide: SeedGuide
  let energy: Float
  var body: some View {
    HStack(spacing: 6) {
      Image(systemName: "arrow.right.circle.fill")
        .font(.system(size: 24))
        .rotationEffect(.degrees(guide.degrees))
      Text("Seme").font(.caption.bold()).lineLimit(1)
      Image(systemName: "bolt.fill").font(.system(size: 10))
      Text("\(Int(energy))").monospacedDigit().font(.caption.bold()).lineLimit(1)
    }
    .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    .foregroundStyle(Color(red: 0.74, green: 1, blue: 0.34))
    .padding(.horizontal, 9).padding(.vertical, 4)
    .background(Color.lagoonInk.opacity(0.94), in: Capsule())
    .overlay(Capsule().stroke(Color.green.opacity(0.65)))
    .fixedSize()
    .accessibilityElement(children: .ignore)
    .accessibilityLabel("Seme, \(guide.direction). Energia \(Int(energy)) su 100")
  }
}

/// GestureState resets on cancellation as well as on normal touch-up.
private struct HoldControl: View {
  let icon: String
  let name: String
  let size: CGFloat
  var level: Float = 0
  let changed: (Bool) -> Void
  @GestureState private var down = false
  var body: some View {
    Image(systemName: icon).font(.system(size: size * 0.39)).frame(width: size, height: size)
      .background(down ? Color.tissue.opacity(0.6) : Color.lagoonInk.opacity(0.6), in: Circle())
      .overlay(Circle().stroke(Color.tissue.opacity(0.6), lineWidth: 1))
      .overlay(
        Circle().trim(from: 0, to: CGFloat(level)).stroke(Color.tissue, lineWidth: 4)
          .rotationEffect(.degrees(-90))
      )
      .contentShape(Circle())
      .gesture(DragGesture(minimumDistance: 0).updating($down) { _, state, _ in state = true })
      .onChange(of: down) { _, new in changed(new) }
      .accessibilityLabel(name).accessibilityHint("Tieni premuto")
  }
}

private struct TitanReadout: View {
  let giant: Colossus
  let player: V
  private var icon: String {
    switch giant.signal {
    case .rest: return "moon"
    case .nurture: return "leaf.fill"
    case .strike: return "exclamationmark.triangle.fill"
    case .warning: return "timer"
    }
  }

  var body: some View {
    HStack(spacing: 6) {
      Image(systemName: icon)
      Text(giant.instruction(for: player))
        .lineLimit(1).minimumScaleFactor(0.65)
      if let time = giant.warningTime {
        let tenths = max(1, Int((time * 10).rounded(.up)))
        Text("\(tenths / 10),\(tenths % 10) s").monospacedDigit().fixedSize()
      }
    }
    .font(.caption.bold()).lineLimit(1)
    .foregroundStyle(giant.signal.tint)
    .padding(.horizontal, 12).padding(.vertical, 6)
    .background(Color.lagoonInk.opacity(0.90), in: Capsule())
    .accessibilityElement(children: .combine)
  }
}

extension TitanSignal {
  var tint: Color {
    switch self {
    case .rest: return .cyan
    case .nurture: return .tissue
    case .strike: return Color(red: 1, green: 0.46, blue: 0.39)
    case .warning: return .yellow
    }
  }
}
