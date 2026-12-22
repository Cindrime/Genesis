import XCTest
@testable import GenesisCore

final class HydrophoneTests: XCTestCase {
  func testVoiceContinuityHeadroomAndMemory() {
    var floats = 0
    var ceiling: Float = 0
    for voice in WaterVoice.allCases {
      let pcm = voice.render()
      XCTAssertEqual(pcm.count, ScoreLayer.rate * voice.beats * 3 / 4)
      XCTAssertEqual(pcm, voice.render())
      floats += pcm.count
      XCTAssertTrue(pcm.allSatisfy(\.isFinite))
      XCTAssertEqual(pcm.reduce(Float.zero) { max($0, abs($1)) }, voice.crest, accuracy: 0.00001)
      XCTAssertGreaterThan(pcm.reduce(Float.zero) { $0 + $1 * $1 } / Float(pcm.count), 0.000008)
      XCTAssertLessThan(abs(pcm.first! - pcm.last!), 0.004)
      if voice == .current || voice == .choir || voice == .shore { ceiling += voice.crest }
    }
    XCTAssertLessThan(floats * MemoryLayout<Float>.stride, 3_800_000)
    for cue in Sound.allCases {
      ceiling += cue.render().reduce(Float.zero) { max($0, abs($1)) } * Soundscape.effectGain
    }
    for layer in ScoreLayer.allCases { ceiling += layer.peak * Soundscape.scoreGain }
    XCTAssertLessThan(ceiling, 0.98)
  }

  func testBearingAndActualThreatPriority() {
    var w = World(seed: 821)
    w.animals = [w.player, Animal(.stalker, [-2,0]), Animal(.frenzy, [4,0])]
    let left = Hydrophone(w)
    XCTAssertLessThan(left.pan(for: .danger), -0.65)
    XCTAssertEqual(left.pan(for: .feed), 0)
    w.animals[1].hp = 0
    let right = Hydrophone(w)
    XCTAssertGreaterThan(right.pan(for: .danger), 0.65)
    XCTAssertGreaterThan(left.alarm, right.alarm)
    w.animals[2].pos = [10,0]
    XCTAssertEqual(Hydrophone(w).alarm, 0)
    XCTAssertEqual(Hydrophone.bearing(.zero), 0)
    w.clock = 19
    let shoal = Hydrophone(w)
    XCTAssertGreaterThan(shoal.lanterns, 0.6)
    XCTAssertLessThan(shoal.lanternPan, -0.5)
    w.clock = 21
    XCTAssertGreaterThan(Hydrophone(w).lanternPan, 0.5)
    w.clock = 52
    w.animals[0].pos = [3,0]
    XCTAssertGreaterThan(Hydrophone(w).alarm, 0.75)
    XCTAssertLessThan(Hydrophone(w).hazardPan, -0.65)
    w.animals[0].pos = .zero
    XCTAssertEqual(Hydrophone(w).alarm, 0)
  }

  func testCrossfadeAtBothRefreshRatesMuteAndDucking() {
    func run(_ rate: Int) -> AcousticMix {
      var scene = Hydrophone()
      var mix = AcousticMix()
      for second in 0..<12 {
        scene.biome = Biome.allCases[second % 5]
        scene.onLand = second == 10
        scene.alarm = second == 7 ? 1 : 0
        scene.hazardPan = -0.75
        scene.calling = second == 5
        var last = mix
        for _ in 0..<rate {
          mix.advance(scene, dt: 1 / Float(rate))
          var total: Float = 0
          for v in WaterVoice.allCases {
            let gain = mix.level(v, volume: 1)
            XCTAssertTrue((0...1).contains(gain))
            XCTAssertEqual(mix.level(v, volume: 0), 0)
            XCTAssertEqual(mix.level(v, volume: -1), 0)
            XCTAssertEqual(mix.level(v, volume: 7), gain)
            if v != .current && v != .choir {
              total += gain
              let index = v.rawValue
              XCTAssertLessThan(abs(mix.gains[index] - last.gains[index]), 0.082)
            }
          }
          XCTAssertLessThanOrEqual(total, 1.00001)
          last = mix
        }
        if second == 5 { XCTAssertLessThan(mix.duck, 0.35) }
        if second == 7 {
          XCTAssertGreaterThan(mix.level(.current, volume: 1), 0.9)
          XCTAssertLessThan(mix.huntPan, -0.65)
        }
        if second == 10 { XCTAssertGreaterThan(mix.level(.shore, volume: 1), 0.9) }
      }
      return mix
    }
    let a = run(30), b = run(60)
    for i in 0..<8 {
      XCTAssertEqual(a.gains[i], b.gains[i], accuracy: 0.00001)
      XCTAssertEqual(a.bearing[i], b.bearing[i], accuracy: 0.00001)
    }
  }

  func testContinuityAndSceneReadDoNotChangeSaveOrGenerator() throws {
    var w = World(seed: 700)
    for _ in 0..<144 { _ = w.step(Input()) }
    let before = try Archive.pack(w)
    var mix = AcousticMix()
    for _ in 0..<1200 { mix.advance(Hydrophone(w), dt: 1/60) }
    XCTAssertEqual(before, try Archive.pack(w))
    let copy = mix
    mix.advance(Hydrophone(), dt: -0.2)
    XCTAssertEqual(mix.gains, copy.gains)
    XCTAssertEqual(mix.bearing, copy.bearing)
  }
}

extension HydrophoneTests {
  func testActualLandfallSupersedesOceanCuesAndReturns() {
    var w = World(seed: 1291)
    w.mass = 1500
    w.kills = 10
    for g: Gene in [.fin, .fin, .shell, .repair, .volt, .tendril, .antenna, .veil, .thorn] {
      XCTAssertTrue(w.evolve(g))
    }
    w.animals[0].play(.idle, 0.2)
    w.homecoming = Homecoming(tick: 0, dna: w.player.dna, depth: 159, kills: 10)
    w.clock = 20
    XCTAssertEqual(Hydrophone(w).lanterns, 1)
    XCTAssertTrue(w.emerge())
    XCTAssertTrue(Hydrophone(w).onLand)
    XCTAssertEqual(Hydrophone(w).lanterns, 0)
    w.shore?.oxygen = 15
    XCTAssertGreaterThan(Hydrophone(w).alarm, 0.75)
    w.animals[0].pos = Shore.nest + V(2,0)
    w.shore?.windup = 0.8
    let danger = Hydrophone(w)
    XCTAssertTrue(danger.calling)
    XCTAssertLessThan(danger.hazardPan, -0.5)
    w.shore?.windup = 0
    w.animals[0].pos = .zero
    w.animals[0].play(.idle, 0.2)
    XCTAssertTrue(w.submerge())
    XCTAssertFalse(Hydrophone(w).onLand)
  }
}
