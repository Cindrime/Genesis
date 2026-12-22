#if DEBUG && targetEnvironment(simulator)
  import Foundation
  import RealityKit

  @MainActor enum HuntCheck: ChapterCheck {
    static let stages = HuntTrial.allCases.map(\.rawValue)
    enum Failure: Error { case scene, projection, aim, bite, hold, coil, escape, scale, injury, status }

    static func frozen(_ stage: String) -> Bool { stage != "huntPerfect" }

    static func settled(_ stage: String, _ game: Game, _ elapsed: Float) -> Bool {
      if stage == "huntPerfect" { return game.world.tick >= 636 || elapsed >= 0.4 }
      return elapsed >= 1.3
    }

    static func prepare(_ stage: String, _ game: Game) throws {
      guard let trial = HuntTrial(rawValue: stage) else { throw Failure.scene }
      game.world = try trial.scene()
      game.start(fresh: false)
      game.high = trial != .huntFin
      game.guidance = true
      if trial.portrait {
        game.photo()
        game.photoGuides = false
        game.photoVitals = false
        game.magnification = trial == .huntClasp ? 0.94 : 1.55
        game.orbit = trial == .huntJaw || trial == .huntFin ? 0.58 : -0.58
      } else if trial == .huntPerfect {
        game.input = HuntTrial.dodge
      }
      game.sceneForCheck?.lastScreen = nil
      game.sceneForCheck?.time = game.world.clock
    }

    static func verify(_ stage: String, _ game: Game) throws -> String {
      #if GENESIS_REFERENCE
      let r = game.reference.scene
      guard let trial = HuntTrial(rawValue: stage), let surface = r.bodies[0],
        game.screen == (trial.portrait ? .photo : .swim) else { throw Failure.scene }
      let predator = r.bodies[1], neighbour = r.bodies[2]
      let on = r.huntMarks
      #else
      guard let trial = HuntTrial(rawValue: stage), let r = game.sceneForCheck,
        let skin = r.skins[0], skin.model.isEnabled,
        game.screen == (trial.portrait ? .photo : .swim) else { throw Failure.scene }
      let surface = skin.surface, predator = r.skins[1]?.surface, neighbour = r.skins[2]?.surface
      let on = r.huntPlanes.filter { $0.isEnabled }
      guard on.count == r.huntMarks.count else { throw Failure.projection }
      for (node, mark) in zip(on, r.huntMarks) {
        guard let material = node.model?.materials.first as? CustomMaterial,
          material.custom.value == mark.ink, abs(node.scale.x - mark.radius) < 0.0001
        else { throw Failure.projection }
      }
      #endif
      let w = game.world, a = w.player
      let wounds = surface.vertices.filter { $0.light.y <= -4 && $0.light.y >= -5 }.count
      switch trial {
      case .huntAim:
        guard w.biteAxis == [1, 0], on.count == 2, r.huntMarks[1].center == w.animals[1].pos,
          r.huntMarks[1].style == .selected else { throw Failure.aim }
      case .huntRelease:
        guard w.animals[1].hp == 0, w.animals[2].hp > 0, on.isEmpty, w.kills == 1 else { throw Failure.bite }
      case .huntClasp:
        guard surface.grasp?.index == 1, w.heldPrey?.index == 1 else { throw Failure.hold }
      case .huntCoil:
        guard w.springing == 1, r.huntMarks.first?.style == .rush else { throw Failure.coil }
      case .huntCaught:
        guard w.predatorGrip?.index == 1, predator?.grasp?.index == 0 else { throw Failure.hold }
      case .huntSlip:
        guard w.predatorGrip == nil, (a.wounds?.tether ?? 0) == 0,
          predator?.grasp == nil, a.boost > 0 else { throw Failure.escape }
      case .huntPerfect:
        guard w.combatScale < 1, a.hp == 100, r.huntMarks.contains(where: { $0.style == .focus })
        else { throw Failure.scale }
      case .huntRebuilt:
        guard wounds == 0, a.trauma == nil, a.physiology?.scars.count == 1 else { throw Failure.injury }
      case .huntShell, .huntEye, .huntJaw, .huntBank, .huntFin:
        guard wounds > 0, surface.trauma == a.trauma, let t = a.trauma else { throw Failure.injury }
        switch trial {
        case .huntShell: guard t.shell.left == 1 else { throw Failure.injury }
        case .huntEye: guard a.sightFactor < 1 else { throw Failure.injury }
        case .huntJaw: guard a.biteForce < 1 else { throw Failure.injury }
        case .huntBank: guard a.voltage < 1 else { throw Failure.injury }
        default: guard surface.finSide == 1, surface.injury > 0.99 else { throw Failure.injury }
        }
      case .huntVenom:
        guard w.seedGuide != nil, surface.vertices.contains(where: { $0.light.y <= -8 })
        else { throw Failure.status }
      case .huntFever:
        guard a.fever == 5, w.animals[2].fever == 2.5,
          neighbour?.vertices.contains(where: { $0.light.y <= -6 }) == true
        else { throw Failure.status }
      case .huntCure:
        guard !a.needsSeed, (a.trauma?.respite ?? 0) > 0, w.seedGuide == nil else { throw Failure.status }
      }
      return "tick=\(w.tick) hp=\(a.hp) marks=\(on.count) scale=\(w.combatScale) woundVertices=\(wounds) bite=\(a.biteForce) eyes=\(a.sightFactor) voltage=\(a.voltage) fever=\(a.fever) predator=\(w.predatorGrip?.index ?? -1)"
    }
  }
#endif
