/// Geometry lifetime for a population slot. Keep the LOD decision even after
/// discarding the mesh, so an identical approach chooses the same silhouette.
struct SkinWindow {
  enum Decision: Equatable {
    case absent
    case hide
    case release
    case display(detailed: Bool, refresh: Bool)
  }

  private var resident = false
  private var detailed = false
  private(set) var hidden = false
  private var seconds: Float = 0

  mutating func discardIfHidden() -> Bool {
    guard hidden, resident else { return false }
    resident = false
    return true
  }

  mutating func advance(
    player: Bool, visible: Bool, distance: Float, high: Bool, dt: Float,
    lifetime: Float = 1
  ) -> Decision {
    if !player && !visible {
      guard resident else { return .absent }
      let entering = !hidden
      hidden = true
      seconds += max(0, dt)
      if seconds >= lifetime {
        resident = false
        return .release
      }
      return entering ? .hide : .absent
    }
    let next = player || (high && distance < (detailed ? 4.65 : 3.65))
    let refresh = !resident || hidden || detailed != next
    detailed = next
    hidden = false
    seconds = 0
    resident = true
    return .display(detailed: detailed, refresh: refresh)
  }

  static func scheduled(index: Int, frame: Int, high: Bool, detailed: Bool) -> Bool {
    let stride = detailed ? 2 : high ? 3 : 2
    return index == 0 || (frame + index) % stride == 0
  }
}
