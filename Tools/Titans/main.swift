import Foundation

// Read the actual encoded shader input in 0.7. Build with -D LEGACY_RING for 0.6.
// Each sample follows the titan's centre. This is potential danger, not a voyage.
print("kind,ticks,redTicks,activeTicks,redWhileInactive,longestInactiveRed,firstAtOrigin,intervals")
for kind in Titan.allCases {
  var giant = Colossus(kind: kind, center: .zero, yaw: 0)
  var red = 0, active = 0, quiet = 0, streak = 0, longest = 0
  var first = -1, intervals = 0, samples = 0
  var previous = false
  let dt: Float = 1 / 60
  for tick in 1...Int(kind.duration * 60) {
    giant.age += dt
    guard giant.progress < 1 else { break }
    samples += 1
    #if LEGACY_RING
      let visibleRed = kind.hostile && !giant.windingUp
    #else
      let visibleRed = (0...1).contains(giant.fieldColor.w)
    #endif
    let dangerous = giant.canStrike(at: giant.pos)
    if giant.canStrike(at: .zero) && first < 0 { first = tick }
    if visibleRed { red += 1 }
    if dangerous {
      active += 1
      if !previous { intervals += 1 }
    }
    previous = dangerous
    if visibleRed && !dangerous {
      quiet += 1
      streak += 1
      longest = max(longest, streak)
    } else {
      streak = 0
    }
  }
  print("\(kind),\(samples),\(red),\(active),\(quiet),\(longest),\(first),\(intervals)")
}
