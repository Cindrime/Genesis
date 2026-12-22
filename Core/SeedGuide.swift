import Foundation

/// A direction for the thumbstick, in the same x/z plane as swimming.
/// Pure projection of the current frame. No steering, reward or stored state.
struct SeedGuide: Equatable {
  static let threshold: Float = 22
  let point: V
  let bearing: V
  let distance: Float

  var degrees: Double { Double(atan2(bearing.y, bearing.x)) * 180 / .pi }
  var direction: String {
    let octant = (Int((degrees / 45).rounded()) + 8) % 8
    return [
      "destra", "in basso a destra", "in basso", "in basso a sinistra",
      "sinistra", "in alto a sinistra", "in alto", "in alto a destra",
    ][octant]
  }
}

extension World {
  /// Only test the straight segment at the current instant. Keep a margin
  /// for the swimmer's inertia. An alert takes precedence over foraging.
  var seedGuide: SeedGuide? {
    guard !dead, (player.energy < SeedGuide.threshold || player.needsSeed), incoming == nil, springing == nil, ventAlert == nil else {
      return nil
    }
    let start = player.pos
    let sea = ocean
    let margin = Self.ventRadius + 0.25
    var best = pelagicSight(for: player)
    var candidate: SeedGuide?
    for seed in activeFood {
      let offset = seed - start
      let length = offset.length
      guard length < best, length > 0.001 else { continue }
      if Self.vents.contains(where: { Spine.gapSquared($0, start, seed) < margin * margin }) {
        continue
      }
      if let giant = sea.giant, giant.kind.hostile, giant.signal != .rest {
        let radius = giant.strikeRadius + 0.25
        if Spine.gapSquared(giant.pos, start, seed) < radius * radius { continue }
      }
      // A conservative capsule around any locked attack, including the cone's lip.
      if animals.dropFirst().contains(where: { hunter in
        if let rush = hunter.ambush, hunter.hp > 0 {
          let end = hunter.pos + rush.axis * rush.reach(hunter, player)
          return Spine.touches(start, seed, hunter.pos, end, clearance: 0.75)
        }
        guard let pulse = hunter.discharge, hunter.hp > 0 else { return false }
        let reach = hunter.reachAgainst(player)
        let end = hunter.pos + pulse.axis * reach
        let outer = reach * sqrt(1 - Discharge.cosine * Discharge.cosine) + 0.25
        let side = V(-pulse.axis.y, pulse.axis.x)
        let a = ((start - hunter.pos) * side).sum()
        let b = ((seed - hunter.pos) * side).sum()
        if a * b < 0 {
          let cross = start + offset * (a / (a - b))
          let along = ((cross - hunter.pos) * pulse.axis).sum()
          if (0...reach).contains(along) { return true }
        }
        let gap = min(
          Spine.gapSquared(hunter.pos, start, seed), Spine.gapSquared(end, start, seed),
          Spine.gapSquared(start, hunter.pos, end), Spine.gapSquared(seed, hunter.pos, end))
        return gap < outer * outer
      }) {
        continue
      }
      best = length
      candidate = SeedGuide(point: seed, bearing: offset.unit, distance: length)
    }
    return candidate
  }
}
