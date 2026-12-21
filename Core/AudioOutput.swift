/// An explicit play gesture authorizes output. Changing hardware or ending a call does not.
/// Deliberately independent of the haptic setting and the player's saved audio preference.
struct AudioOutput {
  enum Event: Sendable {
    case play, interruptionBegan, interruptionEnded, deviceLost, activationDenied
  }
  private(set) var awaitingGesture = true

  /// Returns true once when a playing game should pause.
  @discardableResult
  mutating func receive(_ event: Event) -> Bool {
    switch event {
    case .play:
      awaitingGesture = false
    case .deviceLost, .interruptionBegan, .activationDenied:
      let active = !awaitingGesture
      awaitingGesture = true
      return active
    case .interruptionEnded:
      // iOS may omit this event. Only an explicit play action can retry activation.
      break
    }
    return false
  }

  func allowsPlayback(enabled: Bool) -> Bool { enabled && !awaitingGesture }

  /// Ignore an input-only change. Fail closed if iOS reports a removal without a route.
  static func lostOutput(previous: [String]?, current: [String], removal: Bool) -> Bool {
    guard let previous, !previous.isEmpty else { return removal }
    return previous.contains { !current.contains($0) }
  }
}
