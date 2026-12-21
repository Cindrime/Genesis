import XCTest

@testable import GenesisCore

final class TitanCueTests: XCTestCase {
  func testTransitionOnlyEvenAfterRestore() throws {
    for rate in [30, 60, 120] {
      let dt = 1 / Float(rate)
      for kind in Titan.allCases {
        var giant = Colossus(kind: kind, center: .zero, yaw: 0)
        var cues = [Sound]()
        while giant.age < kind.duration {
          giant.age += dt
          if let cue = giant.warningCue(previousAge: giant.age - dt) {
            cues.append(cue)
            XCTAssertGreaterThan(try XCTUnwrap(giant.warningTime), 1)
            giant = try JSONDecoder().decode(Colossus.self, from: JSONEncoder().encode(giant))
            XCTAssertNil(giant.warningCue(previousAge: giant.age))
          }
        }
        switch kind {
        case .ancient: XCTAssertEqual(cues, Array(repeating: Sound.ancientWarning, count: 5))
        case .devourer: XCTAssertEqual(cues, [.lungeWarning])
        default: XCTAssertTrue(cues.isEmpty)
        }
      }
    }
  }

  func testAlarmsHaveDifferentPulsePatterns() {
    for cue in [Sound.ancientWarning, .lungeWarning] {
      guard let alarm = cue.titanAlarm else { return XCTFail("Missing warning") }
      let pcm = cue.render()
      let expected = cue == .ancientWarning ? 2 : 3
      for rate in [30, 60] {
        var sequence = AlarmSequence(alarm)
        var taps = [Float]()
        for tick in 0..<(rate * 2) {
          if sequence.advance(1 / Float(rate)) != nil { taps.append(Float(tick) / Float(rate)) }
        }
        XCTAssertEqual(taps.count, expected)
        XCTAssertTrue(sequence.finished)
        for (i, t) in taps.enumerated() {
          XCTAssertEqual(t, Float(i) * alarm.spacing, accuracy: 1 / Float(rate))
          let pos = Int(t * 44100)
          XCTAssertGreaterThan(pcm[pos..<(pos + 900)].map(abs).max()!, 0.03)
        }
      }
    }
  }
}
