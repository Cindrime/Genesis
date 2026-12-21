import XCTest
@testable import GenesisCore

final class TitanCycleTests: XCTestCase {
  func testCompletePulsesAlwaysHaveNoticeAndRecovery() throws {
    var g = Colossus(kind: .ancient, center: .zero, yaw: 0)
    var last = g.signal
    var turns = [TitanSignal]()
    var notice = 0
    var previous: Float = 0
    for _ in 0..<1320 {
      g.age += 1 / 60
      if g.signal != last {
        turns.append(g.signal)
        if g.signal == .strike {
          XCTAssertEqual(last, .warning)
          XCTAssertEqual(notice, 132)
          notice = 0
          previous = 0
        }
      }
      if g.signal == .warning {
        let p = try XCTUnwrap(g.warningProgress)
        XCTAssertGreaterThanOrEqual(p, previous)
        previous = p
        notice += 1
      } else {
        XCTAssertNil(g.warningProgress)
      }
      XCTAssertEqual(g.signal == .strike, g.pulse > 0)
      XCTAssertEqual(g.canStrike(at: g.pos), g.signal == .strike)
      XCTAssertFalse(g.canStrike(at: g.pos + V(g.strikeRadius + 0.001, 0)))
      last = g.signal
    }
    XCTAssertEqual(turns, Array(repeating: [TitanSignal.warning, .strike, .rest], count: 5).flatMap { $0 })
  }

  func testPulseForceAndDamageFollowCue() {
    var w = World(seed: 55)
    var layer = Abyss()
    layer.descend(1, 164 / 12, clock: 0)
    layer.giant = Colossus(kind: .ancient, center: .zero, yaw: 0)
    w.abyss = layer
    w.animals = [w.player, Animal(.grazer, .zero)]
    var events = [Sound]()
    var samples = 0
    for _ in 0..<1320 {
      w.animals[1].hp = 100
      w.animals[1].vel = .zero
      w.animals[0].hp = 100
      w.updateAbyss(0, 1 / 60, &events)
      guard let g = w.ocean.giant else { break }
      if g.signal == .strike {
        samples += 1
        XCTAssertEqual(w.animals[1].hp, 100 - 32 * g.pulse / 60, accuracy: 0.00002)
      } else {
        XCTAssertEqual(w.animals[1].hp, 100)
        XCTAssertEqual(w.animals[1].vel, .zero)
      }
    }
    XCTAssertGreaterThan(samples, 350)
    XCTAssertEqual(events.filter { $0 == .ancientWarning }.count, 5)
  }

  func testFirstContactAfterARealWarning() {
    var g = Colossus(kind: .ancient, center: .zero, yaw: 0)
    XCTAssertEqual(g.signal, .rest)
    g.age = 1.28
    XCTAssertEqual(g.signal, .warning)
    g.age = 3.09
    XCTAssertFalse(g.canStrike(at: .zero))
    g.age = 3.10
    XCTAssertTrue(g.canStrike(at: .zero))
    g.age = 4.45
    XCTAssertEqual(g.signal, .rest)
    g.age = 4.65
    XCTAssertEqual(g.signal, .warning)
    g.age = 21.8
    XCTAssertEqual(g.signal, .rest)
  }

  func testDevourerWarningSurvivesEarlyAndLateResume() throws {
    for age: Float in [0.1, 2.31, 2.6, 3.51] {
      var w = World(seed: 35)
      var layer = Abyss()
      layer.descend(1, 123 / 12, clock: 0)
      layer.giant = Colossus(kind: .devourer, center: [2, 1], yaw: 0.2, age: age)
      w.abyss = layer
      var copy = try XCTUnwrap(Archive.restore(Archive.pack(w)))
      var count = 0
      for _ in 0..<220 {
        let events = w.step(Input())
        if events.contains(.lungeWarning) { count += 1 }
        XCTAssertEqual(events, copy.step(Input()))
        XCTAssertEqual(w.ocean.giant?.signal, copy.ocean.giant?.signal)
        XCTAssertEqual(w.ocean.giant?.warningProgress, copy.ocean.giant?.warningProgress)
      }
      XCTAssertEqual(count, age < 2.32 ? 1 : 0)
      XCTAssertEqual(try Archive.pack(w), try Archive.pack(copy))
    }
  }
}

extension TitanCycleTests {
  func testBoundaryMaterialAndCountdownMatchHarm() throws {
    for kind in Titan.allCases {
      var giant = Colossus(kind: kind, center: .zero, yaw: .pi / 4)
      let radius = giant.fieldRadius
      XCTAssertEqual(radius, kind == .mother ? giant.radius * 2.6 : giant.strikeRadius)
      while giant.age < kind.duration {
        let w = giant.fieldColor.w
        XCTAssertEqual((0...1).contains(w), giant.canStrike(at: giant.pos))
        if let t = giant.warningTime {
          let p = try XCTUnwrap(giant.warningProgress)
          XCTAssertEqual(-w - 1, p, accuracy: 1e-6)
          var projected = giant
          projected.age += t + 0.0001
          XCTAssertEqual(projected.signal, .strike)
          XCTAssertEqual(giant.forecast(t + 0.0001), projected.pos)
        }
        giant.age += 1 / 60
      }
    }
  }
}
