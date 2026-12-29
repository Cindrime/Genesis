import SwiftUI

struct DiveHUD: View {
  @ObservedObject var game: Game
  @GestureState private var stick = V.zero
  @State private var held = HeldControls()
  private var acceptingGestures: Bool { held.active && game.screen == .swim && !game.world.dead }

  private func change(_ key: HeldControls.Key, _ event: HeldControls.Change) {
    guard acceptingGestures else { return }
    if held.update(key, event) { game.world.cancelCharge() }
    // Preserve the analog stick and the one-shot dash, which have separate lifetimes.
    game.input.dive = held.dive
    game.input.charge = held.charge
    game.input.attack = held.attack
  }

  private func retireControls() {
    held.retire()
    game.input = Input()
    game.world.cancelCharge()
  }

  private var w: World { game.world }
  private var dna: DNA { w.player.dna }
  private var warning: String? {
    if let alert = w.ventAlert, alert.inside { return alert.message }
    if w.combatScale < 1 { return "Schivata perfetta · Contrattacca" }
    if w.predatorGrip != nil {
      return w.canSlip ? "Presa · Scatta per liberarti" : "Presa · Colpisci il predatore"
    }
    if w.springing != nil { return "Agguato · Scatta di lato" }
    if w.incoming != nil { return "Scarica · Schiva di lato" }
    if let alert = w.ventAlert { return alert.message }
    if w.ocean.depth > w.safeDepth { return "Pressione critica · Risali" }
    if w.ocean.temperature > 39 { return "Calore estremo" }
    if w.player.energy < 15 {
      return game.guidance && w.seedGuide != nil ? "Energia critica · Segui la freccia" : "Energia critica · Cerca i semi"
    }
    if (w.player.wounds?.poison ?? 0) > 0 { return "Veleno · Cerca un seme" }
    if w.player.fever > 0 { return "Febbre di marea · Cerca un seme" }
    if w.chargeLevel > 0 {
      if w.player.cooldown > 0 { return "Attendi il recupero" }
      if w.player.energy < w.attackCost(w.chargeLevel) { return "Energia insufficiente" }
      return w.chargeLevel >= 1 ? "Rilascia per colpire" : "Mira con la levetta · \(Int(w.chargeLevel * 100))%"
    }
    if w.counterTarget != nil { return "Spine · Evita i fianchi" }
    if let symptom = w.player.trauma?.ailment {
      return w.player.energy <= 22 ? "Recupero sospeso · Cerca semi" : symptom
    }
    if let finish = w.homecoming, w.tick - finish.tick < 360 {
      return "Ritorno alla Culla · Ora puoi emergere"
    }
    if w.ocean.giant != nil { return nil }
    if let trial = w.trials, let end = trial.completedAt, let gene = trial.last, w.tick - end < 180 {
      return gene.name + " · Prova compiuta · +1 perla"
    }
    if let notice = w.pelagicNotice { return notice }
    if w.player.cloaked { return "Mimetismo attivo" }
    if w.player.silentDrift { return "Deriva silenziosa" }
    if let p = w.player.physiology, max(p.leftLoss, p.rightLoss) > 0.02 {
      if w.player.energy <= 22 { return "Ricrescita sospesa · Cerca cibo" }
      let side = p.leftLoss > p.rightLoss ? "sinistro" : "destro"
      return "Tentacolo " + side + " · Ricrescita " + String(Int(100 * (1 - max(p.leftLoss, p.rightLoss)))) + "%"
    }
    if w.player.injury > 0 { return "Pinna ferita" }
    if w.ocean.temperature < 9 { return "Freddo · Consumo elevato" }
    if let province = w.provinceNotice { return province }
    if let news = w.foodWebNotice { return news }
    if let hint = w.nestHint { return hint }
    if let g = w.trials?.tracked, w.tick % 480 < 240 {
      let percent = 100 * w.mastery.count(g) / g.quota
      return g.name + " · " + String(percent) + "% · " + g.trial
    }
    if dna.total == 0 || w.kills < w.requiredKills || w.tick % 720 < 240 { return w.missionLine }
    return nil
  }
  private var warningTint: Color {
    if w.ventAlert?.inside == true { return .orange }
    if w.combatScale < 1 { return .cyan }
    if w.predatorGrip != nil || w.springing != nil { return .orange }
    if w.player.needsSeed { return .mint }
    if w.incoming != nil { return Color(red: 1, green: 0.67, blue: 1) }
    if w.ocean.depth > w.safeDepth || w.ventAlert != nil || w.counterTarget != nil
      || w.ocean.temperature > 39 || w.player.energy < 15 { return .orange }
    return .white
  }
  private var available: Bool {
    !w.dead
      && (w.hasAffordableTrait || Gene.allCases.contains {
        MutationOffer($0, dna: dna, mass: w.mass, kills: w.kills, goal: w.requiredKills).ready
      })
  }
  var body: some View {
    VStack(spacing: 4) {
      toolbar
      if let land = w.shore {
        ShoreReadout(world: w, land: land)
      } else {
        ZStack(alignment: .top) {
          VStack(spacing: 4) {
            if let giant = w.ocean.giant {
              if !giant.released { TitanReadout(giant: giant, player: w.player.pos) }
              CovenantReadout(world: w, giant: giant)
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
      }
      Spacer(minLength: 0)
      controls
    }.padding(.horizontal, 8).padding(.vertical, 10)
      .overlay {
        if w.combatScale < 1 {
          RoundedRectangle(cornerRadius: 34).stroke(Color.cyan.opacity(0.52), lineWidth: 22)
            .blur(radius: 21).ignoresSafeArea().allowsHitTesting(false)
        } else if w.player.hp < 32 || w.player.action == .hit {
          RoundedRectangle(cornerRadius: 34).stroke(Color.red.opacity(0.52), lineWidth: 16)
            .blur(radius: 17).ignoresSafeArea().allowsHitTesting(false)
        }
      }
      .background { if let shore = w.shore, shore.elapsed < 1.5 { ShoreArrival(elapsed: shore.elapsed) } }
      .onAppear { if !held.active { held = HeldControls() } }
      .onDisappear {
        if game.screen == .swim { retireControls() }
        else { held.retire() }
      }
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
        if let land = w.shore {
          bar(land.oxygen, land.oxygen < 32 ? .orange : .cyan, "lungs.fill", "Ossigeno")
        }
        bar(w.player.energy, w.player.energy < 15 ? .orange : .tissue, "bolt.fill", "Energia")
      }.padding(9).background(Color.lagoonInk.opacity(0.65), in: RoundedRectangle(cornerRadius: 14))
      .overlay {
        if !w.onLand, game.guidance, let seed = w.seedGuide {
          // The badge must always begin below the actual scaled bar stack.
          GeometryReader { bars in
            SeedBearing(guide: seed, energy: w.player.energy)
              .offset(y: bars.size.height + 6)
          }.allowsHitTesting(false)
        }
      }
      Spacer(minLength: 0)
      if let land = w.shore {
        VStack(spacing: 2) {
          Text(land.title).font(.subheadline.bold()).lineLimit(1)
          Text("O₂  \(Int(land.oxygen))%  ·  Frutti  \(land.fruits)  ·  Pozze  \(land.visited.count)/5")
            .font(.caption.monospacedDigit()).foregroundStyle(land.oxygen < 32 ? Color.orange : Color.tissue)
        }.minimumScaleFactor(0.7).lineLimit(1)
          .padding(.horizontal, 12).padding(.vertical, 5)
          .background(Color.lagoonInk.opacity(0.88), in: RoundedRectangle(cornerRadius: 14))
          .accessibilityElement(children: .combine)
      } else {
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
      }
      Spacer(minLength: 0)
      if w.threats {
        Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(.orange)
          .accessibilityLabel("Pericolo")
      }
      Button {
        guard acceptingGestures else { return }
        retireControls()
        game.lab()
      } label: {
        Label("Evolvi · \(w.mass)", systemImage: "sparkles")
      }.buttonStyle(Glass(active: available)).disabled(w.dead)
        .accessibilityIdentifier("swim-lab")
      Button {
        guard held.active && game.screen == .swim else { return }
        retireControls()
        game.pause()
      } label: {
        Image(systemName: "pause.fill")
      }.accessibilityLabel("Pausa").accessibilityIdentifier("swim-pause")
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
        ).onChange(of: stick) { _, dir in
          if acceptingGestures { game.input.move = dir }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(w.onLand ? "Direzione di marcia" : "Direzione di nuoto").accessibilityIdentifier("swim-stick")
      if let land = w.shore {
        ShoreActions(game: game, land: land, onAdapt: {
          guard acceptingGestures else { return }
          game.adapt()
        }, onReturn: {
          guard acceptingGestures else { return }
          held = HeldControls()
          game.submerge()
        })
      } else {
        VStack(spacing: 8) {
          HoldControl(icon: "chevron.up", name: "Risali", size: 46) { change(.rise, $0) }
            .accessibilityIdentifier("swim-rise")
          HoldControl(icon: "chevron.down", name: "Immergiti", size: 46) { change(.dive, $0) }
            .accessibilityIdentifier("swim-dive")
        }
      }
      Spacer(minLength: 0)
      if w.canEmerge {
        Button {
          guard acceptingGestures else { return }
          held = HeldControls()
          game.emerge()
        } label: {
          Label("Emergi", systemImage: "sunrise.fill")
        }.buttonStyle(Glass(active: true)).accessibilityIdentifier("land-enter")
        Spacer(minLength: 0)
      }
      VStack(spacing: 0) {
        HoldControl(icon: "arrow.up.right", name: "Carica", size: 56, level: w.chargeLevel) {
          change(.charge, $0)
        }.accessibilityIdentifier("swim-charge")
        Button {
          if acceptingGestures { game.input.dash = true }
        } label: {
          Image(systemName: w.predatorGrip == nil ? "forward.fill" : "link").font(.title3).frame(width: 56, height: 56).background(
            Color.lagoonInk.opacity(0.65), in: Circle()
          ).overlay(Circle().stroke(.white.opacity(0.3)))
        }.buttonStyle(.plain).padding(.top, 9).opacity(
          w.player.rest > 0 || w.player.energy < dna.dashPrice ? 0.42 : 1
        ).accessibilityLabel(w.predatorGrip == nil ? "Scatto" : "Scatta per liberarti").accessibilityIdentifier("swim-dash")
      }
      HoldControl(
        icon: w.player.voltage > 0 ? "bolt.fill" : "scope",
        name: (w.player.voltage > 0 ? "Scarica" : "Morso")
          + (w.counterTarget == nil ? "" : ", rischio di spine"),
        size: 86
      ) {
        change(.attack, $0)
      }.accessibilityIdentifier("swim-attack").overlay {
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
  let changed: (HeldControls.Change) -> Void
  @GestureState private var pressedAt: Double? = nil
  private var down: Bool { pressedAt != nil }
  var body: some View {
    Image(systemName: icon).font(.system(size: size * 0.39)).frame(width: size, height: size)
      .background(down ? Color.tissue.opacity(0.6) : Color.lagoonInk.opacity(0.6), in: Circle())
      .overlay(Circle().stroke(Color.tissue.opacity(0.6), lineWidth: 1))
      .overlay(
        Circle().trim(from: 0, to: CGFloat(level)).stroke(Color.tissue, lineWidth: 4)
          .rotationEffect(.degrees(-90))
      )
      .contentShape(Circle())
      .gesture(
        DragGesture(minimumDistance: 0)
          .updating($pressedAt) { value, state, _ in
            if state == nil { state = value.time.timeIntervalSinceReferenceDate }
          }
          .onEnded { _ in changed(.released) }
      )
      .onChange(of: pressedAt) { previous, time in
        // A normal onEnded already consumed the release. A cancelled gesture still
        // needs cleanup even if a new touch started within the same render pass.
        if previous != nil { changed(.cancelled) }
        if let time { changed(.pressed(at: time)) }
      }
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
