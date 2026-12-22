import XCTest
@testable import GenesisCore

final class HuntTests: XCTestCase {
  func arena(_ kit: [Gene] = []) -> World {
    var w = World(seed: 114)
    w.tick = 605
    w.clock = Float(w.tick) / 60
    w.food = []
    w.mass = 100
    w.animals = [w.player]
    for g in kit { XCTAssertTrue(w.evolve(g)) }
    w.animals[0].play(.idle, 0.1)
    return w
  }

  #if DEBUG
    func testEverySimulatorSceneComesFromPlayableState() throws {
      for trial in HuntTrial.allCases {
        var w = try trial.scene()
        var marks = [HuntSignal]()
        w.huntSignals(into: &marks)
        XCTAssertFalse(w.dead)
        XCTAssertFalse(w.player.transforming)
        var mesh = Anatomy(parts: w.player.dna.anatomy(), detailed: true)
        mesh.trauma = w.player.trauma
        mesh.finSide = w.player.wounds?.finSide ?? -1
        mesh.injury = w.player.injury
        mesh.poisoned = (w.player.wounds?.poison ?? 0) > 0
        mesh.physiology = w.player.physiology ?? Physiology()
        mesh.pose(1, .idle, 0, 0)
        let loss = mesh.vertices.filter { $0.light.y <= -4 && $0.light.y >= -5 }.count
        switch trial {
        case .huntAim:
          XCTAssertEqual(marks.map(\.style), [.bite, .selected])
          XCTAssertEqual(w.biteAxis, [1, 0])
          XCTAssertEqual(marks.last?.center, w.animals[1].pos)
        case .huntRelease:
          XCTAssertEqual(w.kills, 1)
          XCTAssertEqual(w.animals[1].hp, 0)
          XCTAssertGreaterThan(w.animals[2].hp, 0)
          XCTAssertTrue(marks.isEmpty)
        case .huntClasp:
          XCTAssertEqual(w.grasp(by: 0, at: w.clock)?.index, 1)
        case .huntCoil:
          XCTAssertEqual(w.springing, 1)
          XCTAssertEqual(marks.first?.style, .rush)
        case .huntCaught:
          XCTAssertEqual(w.predatorGrip?.index, 1)
          XCTAssertEqual(w.grasp(by: 1, at: w.clock)?.index, 0)
        case .huntSlip:
          XCTAssertNil(w.predatorGrip)
          XCTAssertGreaterThan(w.player.boost, 0)
          XCTAssertEqual(w.player.wounds?.tether, 0)
        case .huntPerfect:
          _ = w.step(HuntTrial.dodge)
          for _ in 0..<4 { _ = w.step(Input(move: [1, 0])) }
          w.huntSignals(into: &marks)
          XCTAssertEqual(w.tick, 636)
          XCTAssertEqual(marks.map(\.style), [.focus])
          XCTAssertEqual(w.combatScale, 0.4)
          XCTAssertEqual(w.player.hp, 100)
        case .huntRebuilt:
          XCTAssertEqual(loss, 0)
          XCTAssertNil(w.player.trauma)
          XCTAssertEqual(w.player.physiology?.scars.count, 1)
        case .huntVenom:
          XCTAssertTrue(mesh.vertices.contains { $0.light.y <= -8 })
          XCTAssertNotNil(w.seedGuide)
        case .huntFever:
          XCTAssertEqual(w.player.fever, 5)
          XCTAssertEqual(w.animals[2].fever, 2.5)
          XCTAssertTrue(mesh.vertices.contains { $0.light.y <= -6 })
        case .huntCure:
          XCTAssertFalse(w.player.needsSeed)
          XCTAssertNil(w.seedGuide)
          XCTAssertEqual(w.player.trauma?.respite, 8)
        default:
          XCTAssertGreaterThan(loss, 0, trial.rawValue)
          if trial == .huntFin {
            XCTAssertEqual(mesh.finSide, 1)
            XCTAssertEqual(mesh.injury, 1)
          }
        }
      }
    }
  #endif
}

extension HuntTests {
  func testAimRemainsLockedAfterStickReleaseAndCancelsCleanly() throws {
    var w = arena([.fin])
    for _ in 0..<54 { _ = w.step(Input(move: [1, 0], charge: true)) }
    _ = w.step(Input(charge: true))
    XCTAssertEqual(w.biteAxis, [1, 0])
    let p = w.player.pos
    // A closer target on the lip of the cone should not steal a deliberate shot.
    w.animals += [Animal(.dart, p + V(2.1, 0)), Animal(.grazer, p + V(1.20, 0.86))]
    XCTAssertEqual(w.attackTargets(0, charge: 1).first?.id, 1)
    XCTAssertEqual(w.attackTargets(0, charge: 0).first?.id, 2)
    w.animals[0].yaw = .pi
    var replay = try XCTUnwrap(Archive.restore(Archive.pack(w)))
    _ = w.step(Input())
    _ = replay.step(Input())
    XCTAssertEqual(w.animals[1].hp, 0)
    XCTAssertGreaterThan(w.animals[2].hp, 0)
    XCTAssertNil(w.lockedAim)
    XCTAssertEqual(try Archive.pack(w), try Archive.pack(replay))
    _ = w.step(Input(move: [0, -1], charge: true))
    w.cancelCharge()
    XCTAssertNil(w.lockedAim)
    XCTAssertEqual(w.chargeLevel, 0)
  }

  func testReversibleSideSpecificArmorBreachRespectsYaw() {
    var w = arena([.shell, .shell])
    w.animals[0].yaw = .pi / 2
    w.hurt(0, 27, [0, -1])
    XCTAssertEqual(w.player.trauma?.shell.left, 1)
    XCTAssertEqual(w.player.trauma?.shell.right, 0)
    w.animals[0].immunity = 0
    var other = w
    let hp = w.player.hp
    w.hurt(0, 12, [0, -1])
    other.hurt(0, 12, [0, 1])
    XCTAssertEqual(w.player.hp, hp - 12, accuracy: 0.0001)
    XCTAssertEqual(other.player.hp, hp - 12 * w.player.dna.armor, accuracy: 0.0001)
    w.animals[0].energy = 22
    w.recover(0, 5)
    XCTAssertEqual(w.player.trauma?.shell.left, 1)
    w.animals[0].energy = 40
    w.recover(0, 13)
    XCTAssertNil(w.player.trauma)
    XCTAssertEqual(w.player.physiology?.scars.count, 1)
  }

  func testJawEyeAndGeneratorsAlterAttackSightAndPower() {
    var w = arena([.volt])
    let initial = w.player
    w.hurt(0, 15, [0, 1])
    XCTAssertEqual(w.player.biteForce, 0.65, accuracy: 0.001)
    w.animals[0].immunity = 0
    w.hurt(0, 15, [0.8, 0.6])
    XCTAssertEqual(w.player.sightFactor, 0.73, accuracy: 0.001)
    w.food = [[5.3, 0]]
    w.animals[0].energy = 18
    XCTAssertNil(w.seedGuide)
    for x: Float in [-1, 1] {
      w.animals[0].immunity = 0
      w.hurt(0, 15, [x, -1])
    }
    XCTAssertEqual(w.player.voltage, 0)
    XCTAssertEqual(w.attackCost(0), 3)
    let target = Animal(.stalker, [0, -1.12])
    XCTAssertEqual(initial.reachAgainst(target) - w.player.reachAgainst(target), 0.81, accuracy: 0.001)
    w.animals.append(target)
    w.attack(0)
    XCTAssertEqual(w.animals[1].hp, target.hp - initial.dna.power * 0.65, accuracy: 0.001)
  }

  func testFinBendsTowardIntactSideAndLesionsDoNotBreakNormals() {
    for x: Float in [-1, 1] {
      var w = arena([.fin, .shell, .volt, .repair])
      w.hurt(0, 35, [-x, 0])
      w.animals[0].vel = .zero
      w.animals[0].intent = [0, -1]
      w.swim(0, 1 / 60, .zero)
      XCTAssertLessThan(x * w.player.vel.x, 0)
      for detail in [false, true] {
        let tissues = w.player.dna.anatomy()
        for part in tissues where part.organ == .shell {
          var mesh = Anatomy(parts: [part], detailed: detail)
          mesh.trauma = w.player.trauma
          mesh.pose(1, .idle, 0.5, 0.4)
          let broken = part.origin.x * x > 0
          XCTAssertEqual(mesh.vertices.allSatisfy { $0.light.y <= -4 }, broken)
          XCTAssertTrue(mesh.vertices.allSatisfy { abs(($0.n * $0.n).sum() - 1) < 0.002 })
        }
      }
    }
  }

  func testHoldsExchangeMomentumAndBreakOnDashStunDistanceAndDeath() throws {
    var w = arena()
    w.animals.append(Animal(.stalker, [2, 0]))
    w.attack(1)
    w.animals[0].vel = .zero
    XCTAssertEqual(w.predatorGrip?.index, 1)
    let previous = try XCTUnwrap(Archive.restore(Archive.pack(w)))
    w.huntTimers(1 / 60)
    XCTAssertGreaterThan(w.player.vel.x, 0)
    let p = w.player.vel * w.player.size * w.player.size
    let q = w.animals[1].vel * w.animals[1].size * w.animals[1].size
    XCTAssertLessThan((p + q).length, 0.0001)
    for test in 0...3 {
      w = previous
      switch test {
      case 0: _ = w.step(Input(move: [0, 1], dash: true))
      case 1: w.animals[1].wounds = Wounds(stun: 0.2)
      case 2: w.animals[1].pos = [6, 0]
      default: w.hurt(1, 100, .zero)
      }
      w.huntTimers(1 / 60)
      XCTAssertNil(w.predatorGrip)
      XCTAssertEqual(w.player.wounds?.tether, 0)
      XCTAssertNil(w.grasp(by: 1, at: 1))
    }
    w = previous
    w.animals[0].energy = 0
    _ = w.step(Input(dash: true))
    XCTAssertNotNil(w.predatorGrip)
    for _ in 0..<50 { _ = w.step(Input()) }
    XCTAssertNil(w.predatorGrip)
  }

  func testContactStatusesRespectImmunityAndNursery() {
    for kind: Species in [.siphon, .warden, .stalker] {
      var w = arena()
      w.animals.append(Animal(kind, [1, 0]))
      w.animals[0].immunity = 0.2
      w.attack(1)
      XCTAssertEqual(w.player.hp, 100)
      XCTAssertNil(w.predatorGrip)
      XCTAssertFalse(w.player.needsSeed)
      w.tick = 5
      w.animals[0].immunity = 0
      w.animals[1].cooldown = 0
      w.animals[1].catchFever(5)
      w.shareFever()
      _ = w.step(Input())
      XCTAssertEqual(w.player.fever, 0)
      XCTAssertEqual(w.player.hp, 100)
    }
  }

  func testFeverDoesNotCascadeAndNutritionTreatsBothStatuses() {
    var w = arena()
    w.animals += [
      Animal(.siphon, [-1.4, 0]), Animal(.grazer, [0.95, 0]), Animal(.grazer, [1.75, 0]),
    ]
    w.attack(1)
    for _ in 0..<3 { w.shareFever() }
    XCTAssertEqual(w.player.fever, 5)
    XCTAssertEqual(w.animals[2].fever, 2.5)
    XCTAssertEqual(w.animals[3].fever, 0)
    w.recover(0, 1)
    XCTAssertEqual(w.player.energy, 97.6, accuracy: 0.001)
    w.animals[0].wounds = Wounds(poison: 2)
    let hp = w.player.hp
    w.recover(0, 0.5)
    XCTAssertEqual(w.player.hp, hp - 1.5, accuracy: 0.001)
    w.food = [w.player.pos]
    _ = w.step(Input())
    XCTAssertFalse(w.player.needsSeed)
    w.animals[0].catchFever(5)
    XCTAssertEqual(w.player.fever, 0)
    w.recover(0, 8)
    w.animals[0].catchFever(5)
    XCTAssertEqual(w.player.fever, 5)
    w.recover(0, 9)
    XCTAssertEqual(w.player.fever, 0)
    XCTAssertEqual(w.player.trauma?.respite, 8)
  }

  func testFrenzyPerfectDodgeRejectsEarlyOffAxisAndUnpaidDashes() throws {
    for scenario in 0...4 {
      var w = arena()
      w.animals.append(Animal(.frenzy, [0, -2.6]))
      w.predate(1, dt: 1 / 60)
      for _ in 0..<(scenario == 0 ? 14 : 27) { _ = w.step(Input()) }
      w.animals[0].cooldown = 0.6
      if scenario == 1 { w.animals[0].rest = 1 }
      let direction: V = scenario == 2 ? [0, 1] : scenario == 3 ? [1, 0] : [-1, 0]
      _ = w.step(Input(move: direction, dash: true))
      XCTAssertEqual(w.combatScale, scenario < 3 ? 1 : 0.4)
      if scenario < 3 { continue }
      XCTAssertLessThanOrEqual(w.player.cooldown, 0)
      var replay = try XCTUnwrap(Archive.restore(Archive.pack(w)))
      for _ in 0..<13 {
        _ = w.step(Input())
        _ = replay.step(Input())
      }
      XCTAssertEqual(w.player.hp, 100)
      XCTAssertEqual(w.combatScale, 1)
      XCTAssertEqual(try Archive.pack(w), try Archive.pack(replay))
    }
  }

  func testAmbushTelegraphsAndAllowsCounterplay() throws {
    var w = arena()
    w.animals.append(Animal(.stalker, [-4, 0]))
    w.think(1)
    w.predate(1, dt: 1 / 60)
    let axis = try XCTUnwrap(w.animals[1].ambush?.axis)
    XCTAssertEqual(w.springing, 1)
    for _ in 0..<38 { _ = w.step(Input()) }
    XCTAssertEqual(w.animals[1].ambush?.axis, axis)
    XCTAssertEqual(w.player.hp, 100)
    var wait = try XCTUnwrap(Archive.restore(Archive.pack(w)))
    _ = w.step(Input(move: [0, 1], dash: true))
    XCTAssertLessThan(w.combatScale, 1)
    for _ in 0..<15 {
      _ = w.step(Input(move: [0, 1]))
      _ = wait.step(Input())
    }
    XCTAssertEqual(w.player.hp, 100)
    XCTAssertNil(w.predatorGrip)
    XCTAssertNotNil(wait.predatorGrip)
    XCTAssertNil(wait.animals[1].ambush)
    XCTAssertGreaterThan(wait.animals[1].cooldown, 1)
  }

  func testArchiveRejectsImpossibleAimStatusLinksAndInjury() throws {
    for option in 0...7 {
      var w = arena()
      w.animals.append(Animal(.stalker, [-4, 0]))
      switch option {
      case 0: w.lockedAim = [1, 0]
      case 1: w.storedCharge = 0.2; w.lockedAim = [4, 0]
      case 2: w.predatorGrip = GripLock(index: 70, behind: false)
      case 3: w.animals[0].ambush = Ambush(axis: [1, 0])
      case 4: w.animals[1].ambush = Ambush(axis: .zero)
      case 5: w.animals[0].trauma = Trauma(fever: 1, respite: 1)
      case 6: w.animals[0].trauma = Trauma(eye: Lesion(left: 2))
      default: w.focusLeft = 0.9
      }
      XCTAssertNil(try Archive.restore(Archive.pack(w)), String(option))
    }
  }
}
