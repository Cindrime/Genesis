import SwiftUI

struct CovenantReadout: View {
  let world: World
  let giant: Colossus
  private var state: Covenant { giant.rite }
  private var tint: Color {
    if giant.released { return .yellow }
    if state.response != nil { return .orange }
    return giant.kind.hostile ? .cyan : .green
  }
  private var message: String {
    if giant.released { return giant.kind.graft + " · " + giant.kind.boon }
    if state.response != nil {
      let tenths = max(1, Int((state.remaining * 10).rounded(.up)))
      let heading = state.inner > 0 ? "Anello · Evita la fascia" : "Esci dal disco rosso"
      return heading + " · \(tenths / 10),\(tenths % 10) s"
    }
    if !giant.kind.hostile {
      if state.contact > 0 { return "Sintonia · \(Int(100 * state.contact / Covenant.attune))%" }
      return state.remaining > 0 ? "Segui la prossima spora" : "Resta nella spora verde"
    }
    let charge = world.chargeLevel
    let aim = charge > 0 ? world.biteAxis : world.player.attackAxis
    if giant.accepts(world.player, charge: charge, aim: aim) {
      if world.player.cooldown > 0 { return "Organo in mira · Recupera" }
      if world.player.energy < world.attackCost(charge) { return "Serve energia" }
      return charge > 0 ? "Rilascia sul nucleo" : "In mira · Mordi"
    }
    return "Punta il nucleo turchese"
  }

  var body: some View {
    HStack(spacing: 5) {
      if let target = giant.target {
        let d = target - world.player.pos
        Image(systemName: "arrow.right")
          .rotationEffect(.radians(Double(atan2(d.y, d.x))))
          .accessibilityHidden(true)
      } else {
        Image(systemName: "sparkles")
      }
      Text(message).lineLimit(1).minimumScaleFactor(0.65)
      HStack(spacing: 3) {
        ForEach(0..<3, id: \.self) { i in
          Image(systemName: i < state.opened ? "diamond.fill" : "diamond")
            .font(.system(size: 9))
        }
      }
      .accessibilityElement(children: .ignore)
      .accessibilityLabel("Organi attivati · \(state.opened) su 3")
    }
    .font(.caption.bold().monospacedDigit())
    .foregroundStyle(tint)
    .padding(.horizontal, 10).padding(.vertical, 4)
    .background(Color.lagoonInk.opacity(0.92), in: Capsule())
    .accessibilityElement(children: .combine)
    .allowsHitTesting(false)
  }
}
