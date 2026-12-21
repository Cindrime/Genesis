import XCTest

@testable import GenesisCore

final class SoundscapeTests: XCTestCase {
  func testLayerBoundsAndHeadroom() {
    var peakBudget: Float = 0
    for layer in ScoreLayer.allCases {
      let pcm = layer.render()
      let expected =
        layer == .heart ? ScoreLayer.rate * 14 / 100 : layer.beats * ScoreLayer.rate * 3 / 4
      XCTAssertEqual(pcm.count, expected)
      XCTAssertTrue(pcm.allSatisfy { $0.isFinite })
      let peak = pcm.reduce(Float(0)) { max($0, abs($1)) }
      XCTAssertEqual(peak, layer.peak, accuracy: 0.00001)
      XCTAssertGreaterThan(pcm.reduce(Float(0)) { $0 + $1 * $1 } / Float(pcm.count), 0.00005)
      XCTAssertLessThan(abs(pcm.first! - pcm.last!), 0.02, "Loop boundary \(layer)")
      peakBudget += peak * Soundscape.scoreGain
    }
    for cue in Sound.allCases {
      let pcm = cue.render()
      XCTAssertEqual(pcm, cue.render())
      peakBudget += pcm.reduce(Float(0)) { max($0, abs($1)) } * Soundscape.effectGain
    }
    XCTAssertLessThan(peakBudget, 0.98)
    print("Upper bound on simultaneous pre-resampling peaks", peakBudget)
  }

  func testCrossfadesAndMute() {
    var score = Soundscape()
    func mix(
      _ depth: Float = 0, giant: Float = 0, stage: Int = 0, molt: Bool = false, volume: Float = 1
    ) -> SIMD3<Float> {
      var levels = SIMD3<Float>.zero
      for _ in 0..<180 {
        levels =
          score.update(
            dt: 1 / 60, health: 100, danger: false, depth: depth,
            giant: giant, stage: stage, transforming: molt, volume: volume
          ).levels
      }
      return levels
    }
    let calm = mix()
    XCTAssertEqual(calm.z, 0)
    XCTAssertGreaterThan(mix(stage: 3).y, calm.y)
    let deep = mix(200)
    XCTAssertGreaterThan(deep.x, calm.x)
    XCTAssertLessThan(deep.y, calm.y)
    XCTAssertGreaterThan(mix(200, giant: 1).z, 0.9)
    XCTAssertLessThan(mix(200, giant: 1, molt: true).z, 0.001)
    XCTAssertEqual(mix(volume: 0), .zero)
    XCTAssertEqual(mix(volume: -1), .zero)
  }

  func testPulseClockIsIndependentOfFrameRate() {
    func beats(rate: Int, hp: Float, danger: Bool = false, molt: Bool = false) -> [Float] {
      var score = Soundscape()
      var times = [Float]()
      for tick in 0..<(rate * 10) {
        let pulse = score.update(
          dt: 1 / Float(rate), health: hp, danger: danger, depth: 0,
          giant: 0, stage: 0, transforming: molt, volume: 0
        ).pulse
        if pulse > 0 { times.append(Float(tick) / Float(rate)) }
      }
      return times
    }
    XCTAssertTrue(beats(rate: 60, hp: 100).isEmpty)
    XCTAssertTrue(beats(rate: 60, hp: 0).isEmpty)
    XCTAssertTrue(beats(rate: 60, hp: 10, molt: true).isEmpty)
    XCTAssertGreaterThan(beats(rate: 60, hp: 100, danger: true).count, 20)
    let fast = beats(rate: 60, hp: 5)
    let slow = beats(rate: 30, hp: 5)
    XCTAssertGreaterThan(fast.count, 35)
    XCTAssertEqual(fast.count, slow.count)
    for (a, b) in zip(fast, slow) { XCTAssertEqual(a, b, accuracy: 0.05) }
    if fast.count >= 2 { XCTAssertEqual(fast[1] - fast[0], 0.18, accuracy: 0.02) }
  }
}
