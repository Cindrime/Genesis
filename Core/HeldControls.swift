/// Independent touch lifetimes. A HUD is retired on pause, leaving any delayed events inert.
struct HeldControls {
  enum Key: CaseIterable {
    case rise, dive, attack, charge
  }

  enum Change {
    case pressed(at: Double)
    case released
    case cancelled
  }

  private var starts = [Key: Double]()
  private var preferred: Key?
  private(set) var active = true

  var dive: Float {
    switch preferred {
    case .rise: return -1
    case .dive: return 1
    default: return 0
    }
  }
  var attack: Bool { starts[.attack] != nil }
  var charge: Bool { starts[.charge] != nil }

  /// Return true only if an actual charging gesture was cancelled. A normal lift fires.
  @discardableResult
  mutating func update(_ key: Key, _ change: Change) -> Bool {
    guard active else { return false }
    switch change {
    case .pressed(let time):
      guard time.isFinite, starts[key] == nil else { return false }
      starts[key] = time
      if key == .rise || key == .dive {
        // SwiftUI can deliver two gestures in the same update in view order.
        if let preferred, let previous = starts[preferred], previous > time { return false }
        preferred = key
      }
    case .released, .cancelled:
      guard starts.removeValue(forKey: key) != nil else { return false }
      if preferred == key {
        let other: Key = key == .rise ? .dive : .rise
        preferred = starts[other] == nil ? nil : other
      }
      if case .cancelled = change, key == .charge { return true }
    }
    return false
  }

  mutating func retire() {
    active = false
    starts.removeAll()
    preferred = nil
  }
}
