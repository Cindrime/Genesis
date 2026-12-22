#if DEBUG && targetEnvironment(simulator)
  import Foundation
  import RealityKit

  @MainActor enum FoodWebCheck: ChapterCheck {
    static let stages = [
      "webHunt", "webCollapse", "webScarcity", "webReturn", "webBloom",
      "webPulse", "webShell", "webLunge", "webSlide", "webBite",
    ]
    private static let inWater = ["webHunt", "webCollapse", "webShell", "webSlide"]
    enum Failure: Error { case archive, colony, diet, supply, selection, defense, scene, atlas }

    /// Set up repeatable encounters. Births, damage, food and all countdowns use
    /// the game code. The comparison shots reframe the parent and the offspring.
    static func sample(_ stage: String) throws -> World {
      var w = World(seed: 518)
      w.animals = [w.player]
      if stage == "webHunt" {
        w.animals += [
          Animal(.stalker, [0, -2.1]), Animal(.grazer, [2.4, -2.1]), Animal(.dart, [-2, -2.1]),
        ]
        w.seen = [.stalker, .grazer, .dart]
        w.updateEcology(6)
        w.think(1)
        for _ in 0..<10 { w.swim(1, 1 / 60, .zero) }
      } else if ["webCollapse", "webScarcity", "webReturn", "webBloom"].contains(stage) {
        let grazing = stage == "webBloom"
        w.animals[0].dna.ranks[Gene.volt.rawValue] = 1
        let colony: Species = grazing ? .grazer : .stalker
        w.animals += [
          Animal(grazing ? .stalker : .grazer, [17, 1]), Animal(colony, [-1.1, -1.65]),
          Animal(colony, [0, -2.35]), Animal(colony, [1.1, -1.65]),
        ]
        w.seen = [.stalker, .grazer]
        w.updateEcology(6)
        w.attack(0, charge: 1)
        guard w.kills == 3 else { throw Failure.colony }
        let frames = stage == "webCollapse" ? 9 : stage == "webReturn" ? 1100 : 330
        for _ in 0..<frames { _ = w.step(Input()) }
      } else {
        let electric = stage == "webPulse" || stage == "webShell"
        let prey: Species = electric ? .dart : .grazer
        if electric { w.animals[0].dna.ranks[Gene.volt.rawValue] = 1 }
        w.seen = [prey]
        for distance: Float in [0.72, 0.88, 1.05, 1.2] {
          w.animals.append(Animal(prey, [0, -distance]))
        }
        w.animals.append(Animal(prey, [15, 2]))
        w.updateEcology(6)
        if electric {
          w.attack(0)
        } else {
          // Repeated strikes on a stationary test school. No hand-coded traits.
          for _ in 0..<4 {
            w.animals[0].cooldown = 0
            w.attack(0, charge: stage == "webBite" ? 0 : 1)
          }
          w.animals[0].vel = .zero
        }
        guard w.kills == 4 else { throw Failure.colony }
        for _ in 0..<550 { _ = w.step(Input()) }
        if stage == "webSlide" || stage == "webShell" {
          for i in [1, 5] {
            w.animals[i].pos = w.player.pos + (i == 1 ? V(0.65, -1.28) : V(-0.65, -1.28))
            w.animals[i].vel = .zero
          }
          if electric {
            w.attack(0)
            for _ in 0..<6 { _ = w.step(Input()) }
          } else {
            w.animals[0].yaw = 0
            w.storedCharge = 0.6
            w.think(1)
            for _ in 0..<10 { w.swim(1, 1 / 60, .zero) }
          }
        }
      }
      guard let saved = try Archive.restore(Archive.pack(w)) else { throw Failure.archive }
      return saved
    }

    static func report(_ stage: String, _ w: World) throws -> String {
      let survey = w.foodWebSurvey
      guard let row = survey.entries.first else { throw Failure.atlas }
      switch stage {
      case "webHunt":
        guard w.animals[1].vel.x > 0 else { throw Failure.diet }
      case "webCollapse", "webScarcity":
        guard row.kind == .stalker, row.stock.absent, row.stock.taken == 3,
          row.stock.nextArrival > 0 else { throw Failure.colony }
        if stage == "webCollapse" {
          guard w.foodWebNotice != nil, w.animals[2].action == .death else { throw Failure.colony }
        } else if survey.ripe != 82 { throw Failure.supply }
      case "webReturn":
        guard row.stock.living == 1, row.stock.recovering, row.stock.arrivals == 1,
          w.animals[2].temperament?.generation == 0, survey.ripe > 82 else { throw Failure.colony }
      case "webBloom":
        guard row.kind == .grazer, row.stock.absent, abs(survey.energy - 22) < 0.01,
          survey.entries.contains(where: { $0.kind == .stalker && $0.hunger == 1 })
        else { throw Failure.supply }
      case "webPulse", "webShell":
        guard row.insulated == 1, row.stock.pressure.dominant == .pulse,
          w.animals[1].shockFactor < w.animals[5].shockFactor else { throw Failure.selection }
        if stage == "webShell" && !(w.animals[1].hp > 0 && w.animals[5].hp == 0) {
          throw Failure.defense
        }
      case "webLunge", "webSlide":
        guard row.agile == 1, row.stock.pressure.dominant == .lunge else { throw Failure.selection }
        if stage == "webSlide" && !(w.animals[1].vel.x > 0 && w.animals[1].action == .escape) {
          throw Failure.defense
        }
      case "webBite":
        guard row.stock.pressure.dominant == .bite, !w.animals[1].canSidestep,
          w.animals[1].dna[.fin] + w.animals[1].dna[.veil] > 0 else { throw Failure.selection }
      default: throw Failure.scene
      }
      return "tick=\(w.tick) species=\(row.kind) living=\(row.stock.living)/\(row.stock.capacity) harvest=\(row.stock.taken) arrivals=\(row.stock.arrivals) wait=\(row.stock.nextArrival) seeds=\(survey.ripe) energy=\(survey.energy) pressure=\(row.stock.pressure) insulated=\(row.insulated) agile=\(row.agile) childHP=\(w.animals[1].hp) vx=\(w.animals[1].vel.x)"
    }

    static func prepare(_ stage: String, _ game: Game) throws {
      game.world = try sample(stage)
      game.start(fresh: false)
      if !inWater.contains(stage) {
        game.pause()
        game.journalPage = .atlas
      }
    }

    static func verify(_ stage: String, _ game: Game) throws -> String {
      if inWater.contains(stage) {
        #if GENESIS_REFERENCE
        guard game.screen == .swim, game.reference.hasBody,
          game.reference.scene.bodies[stage == "webCollapse" ? 2 : 1] != nil
        else { throw Failure.scene }
        #else
        guard game.screen == .swim, game.sceneForCheck?.skins[0]?.model.isEnabled == true,
          game.sceneForCheck?.skins[stage == "webCollapse" ? 2 : 1]?.model.isEnabled == true
        else { throw Failure.scene }
        #endif
      } else {
        guard game.screen == .pause, game.journalPage == .atlas,
          Game().world.foodWebSurvey == game.world.foodWebSurvey else { throw Failure.atlas }
      }
      return try report(stage, game.world)
    }
  }
#endif
