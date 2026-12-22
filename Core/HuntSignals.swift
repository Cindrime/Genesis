import Foundation

struct HuntSignal {
  enum Style: Int { case bite, rush, focus, selected, exposed }
  let style: Style
  let center: V
  let radius: Float
  var axis: V = [1, 0]
  var progress: Float = 0

  /// Separate bands let a single reusable plane draw all five marks.
  var ink: SIMD4<Float> {
    [center.x, center.y, atan2(axis.y, axis.x), Float(style.rawValue * 2) + progress]
  }
}

extension World {
  /// Use the same target and range queries as the hit test, including the
  /// victim's radius, half-grown arms and loss of conduction.
  func huntSignals(into marks: inout [HuntSignal]) {
    marks.removeAll(keepingCapacity: true)
    guard !dead else { return }
    let hero = player
    if chargeLevel > 0 {
      let target = attackTargets(0, charge: chargeLevel).first.map { animals[$0.id] }
      let reach = hero.reachAgainst(target ?? hero, charge: chargeLevel)
      marks.append(HuntSignal(style: .bite, center: hero.pos, radius: reach,
                              axis: biteAxis, progress: chargeLevel))
      if let b = target {
        let risk = b.counters(hero, charge: chargeLevel) && hero.immunity <= 0
        marks.append(HuntSignal(style: risk ? .exposed : .selected, center: b.pos,
                                radius: b.size * 1.16, axis: biteAxis, progress: chargeLevel))
      }
    }
    for hunter in animals.dropFirst() where hunter.hp > 0 {
      guard let strike = hunter.ambush else { continue }
      let r = strike.reach(hunter, hero)
      marks.append(HuntSignal(style: .rush, center: hunter.pos, radius: r,
                              axis: strike.axis, progress: strike.progress))
    }
    if let t = focusLeft {
      marks.append(HuntSignal(style: .focus, center: hero.pos, radius: hero.size * 3.2,
                              progress: 1 - t / Self.focusSpan))
    }
  }
}
