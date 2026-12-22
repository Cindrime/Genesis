#if DEBUG && targetEnvironment(simulator)
  import Foundation
  import RealityKit

  /// One continuous lineage. Each shot starts from the result of the previous shot.
  @MainActor enum BroodCheck: ChapterCheck {
    static let stages = [
      "nestSite", "firstClutch", "novelGene", "incubation", "ripeClutch",
      "lastBreath", "succession", "hatching", "newBlood", "familyTree",
    ]
    enum Failure: Error {
      case setup, payment, inheritance, growth, archive, lineage, model, restart, motion
    }

    static func frozen(_ stage: String) -> Bool { stage != "lastBreath" && stage != "newBlood" }

    static func settled(_ stage: String, _ game: Game, _ elapsed: Float) -> Bool {
      if elapsed >= 6 { return true }
      switch stage {
      case "lastBreath": return game.screen == .lost && elapsed > 1.3
      case "hatching": return game.world.player.progress >= 0.53
      case "newBlood":
        guard let birth = game.world.family?.past.last?.endTick else { return true }
        return game.screen == .swim && game.world.tick > birth + 42
      default: return elapsed >= 1.25
      }
    }

    private static func stayNearNest(_ game: Game, ticks: Int) throws {
      guard let nest = game.world.family?.nest else { throw Failure.setup }
      for _ in 0..<ticks {
        let direction = (nest - game.world.player.pos).limited(0.5)
        _ = game.world.step(Input(move: direction))
      }
      guard game.world.atNest && !game.world.dead else { throw Failure.growth }
    }

    static func prepare(_ stage: String, _ game: Game) throws {
      switch stage {
      case "nestSite":
        game.start(fresh: true)
        var w = World(seed: 71)
        w.animals = [w.player]
        w.food = []
        w.mass = 300
        w.kills = 6
        for gene: Gene in [.fin, .fin, .shell, .repair, .volt, .tendril] {
          guard w.evolve(gene, fins: .sail) else { throw Failure.setup }
        }
        guard w.specialize(.foil) else { throw Failure.inheritance }
        w.animals[0].play(.idle, 0.1)
        w.mass = 20
        game.world = w
        game.start(fresh: false)
        game.pause()
        game.openFamily()
      case "firstClutch":
        game.payForBrood()
        game.payForBrood()
      case "novelGene":
        game.payForBrood()
        game.orbit = -0.42
      case "incubation":
        game.dismissFamily()
        game.start(fresh: false)
        game.world.food = [game.world.player.pos]
        try stayNearNest(game, ticks: 203)
        game.world.food = []
      case "ripeClutch":
        try stayNearNest(game, ticks: 570)
        game.pause()
        game.openFamily()
        game.payForBrood()
        game.eggIndex = 0
      case "lastBreath":
        game.dismissFamily()
        game.start(fresh: false)
        game.world.animals[0].hp = 0.01
        game.world.animals[0].energy = 0
      case "succession":
        let boot = Game()
        guard boot.saved, boot.world.succession, boot.world.family == game.world.family else {
          throw Failure.restart
        }
        game.world = boot.world
        game.screen = .menu
        game.start(fresh: false)
        game.eggIndex = 2
        game.hatchSelected()
        guard game.world.dead && game.screen == .family else { throw Failure.growth }
        game.eggIndex = 1
        game.orbit = 0.21
      case "hatching":
        game.hatchSelected()
      case "newBlood":
        game.world.food = [game.world.player.pos]
      case "familyTree":
        game.pause()
        game.openFamily()
        game.selectFamily(1)
        game.high = false
        game.orbit = -0.33
      default: throw Failure.setup
      }
    }

    static func verify(_ stage: String, _ game: Game) throws -> String {
      #if GENESIS_REFERENCE
        let models = game.reference.familyCount
        let waterEggs = String(game.reference.scene.waterEggs)
        let orbit = game.orbit
      #else
        guard let ocean = game.sceneForCheck else { throw Failure.model }
        let tree = ocean.familyStage
        let models = tree.organisms.count
        let waterEggs = String(tree.visibleEggs)
        let orbit = tree.bearing
      #endif
      let w = game.world
      let eggs = w.family?.eggs ?? []
      guard let restored = try Archive.restore(Archive.pack(w)), restored.family == w.family else {
        throw Failure.archive
      }
      if ["nestSite", "firstClutch", "novelGene", "ripeClutch", "succession", "familyTree"]
        .contains(stage)
      {
        guard game.screen == .family, let branch = w.familyBranch(game.familyDepth),
          models == 1 + branch.eggs.count
        else { throw Failure.model }
        #if GENESIS_REFERENCE
          let scene = game.reference.scene
          guard scene.waterEggs == 0, scene.genes[-1] == branch.parent, scene.bodies[-1]?.vertices.isEmpty == false else {
            throw Failure.model
          }
          for (i, egg) in branch.eggs.enumerated() {
            let slot = -2 - i
            guard scene.genes[slot] == egg.dna, scene.bodies[slot]?.vertices.isEmpty == false
            else { throw Failure.model }
          }
        #else
          guard tree.lineage == branch, tree.organisms.first?.dna == branch.parent,
            tree.selection == game.eggIndex, tree.bearing == game.orbit, !ocean.habitat.isEnabled
          else { throw Failure.model }
          for (i, egg) in branch.eggs.enumerated() {
            let model = tree.organisms[i + 1]
            guard model.dna == egg.dna, model.model.isEnabled,
              !model.surface.vertices.isEmpty,
              abs(model.model.position.x - BroodMesh.egg(i).x) < 0.01
            else { throw Failure.model }
          }
        #endif
      }
      switch stage {
      case "nestSite":
        guard w.family == nil, w.broodBlock == nil else { throw Failure.setup }
      case "firstClutch":
        guard eggs.count == 1, w.mass == 13, eggs[0].dna.finPath == .sail,
          eggs[0].dna.specializations == [.foil], Game().world.family == w.family
        else { throw Failure.payment }
      case "novelGene":
        guard eggs.count == 2, w.mass == 10, let extra = eggs[1].novelty,
          w.player.dna[extra] == 0, eggs[1].dna[extra] == 1
        else { throw Failure.inheritance }
      case "incubation":
        guard game.screen == .swim, eggs.count == 2,
          eggs.allSatisfy({ (0.38...0.46).contains($0.progress) })
        else { throw Failure.growth }
        #if GENESIS_REFERENCE
          guard game.reference.scene.waterEggs == 2 else { throw Failure.growth }
        #else
          guard tree.visibleEggs == 2, tree.lineage == nil else { throw Failure.growth }
        #endif
      case "ripeClutch":
        guard eggs.count == 3, w.family?.ripeCount == 2, !eggs[2].ripe else { throw Failure.growth }
      case "lastBreath":
        guard game.screen == .lost, w.dead, w.succession, game.saved else { throw Failure.restart }
      case "succession":
        guard w.dead, w.succession, game.eggIndex == 1, eggs.indices.contains(1),
          eggs[1].novelty != nil
        else {
          throw Failure.restart
        }
      case "hatching":
        let boot = Game()
        guard game.screen == .molt, w.hatching, !w.dead, boot.world.hatching,
          w.family?.generation == 2, w.mass == 0, w.kills == 0,
          w.player.dna == w.family?.past.last?.eggs[1].dna,
          boot.world.family == w.family
        else { throw Failure.lineage }
        #if GENESIS_REFERENCE
          guard game.reference.hasBody, game.reference.scene.genes[0] == w.player.dna else {
            throw Failure.lineage
          }
        #else
          guard ocean.shell.isEnabled else { throw Failure.lineage }
        #endif
      case "newBlood":
        guard game.screen == .swim, w.mass > 0, w.sheltered, w.family?.generation == 2
        else { throw Failure.motion }
        #if GENESIS_REFERENCE
          guard game.reference.hasBody, game.reference.scene.genes[0] == w.player.dna else {
            throw Failure.motion
          }
        #else
          guard tree.waterVisible, tree.visibleEggs == 0, ocean.skins[0]?.dna == w.player.dna
          else { throw Failure.motion }
        #endif
      case "familyTree":
        guard let branch = w.familyBranch(game.familyDepth), branch.chosen == 1,
          game.familyDepth == 1, branch.eggs.indices.contains(1),
          branch.eggs[1].dna == w.player.dna, branch.eggs[1].history == w.history,
          !game.effectiveHigh
        else { throw Failure.lineage }
      default: throw Failure.setup
      }
      return
        "generation=\(w.family?.generation ?? 1) eggs=\(eggs.count) viable=\(w.family?.ripeCount ?? 0) models=\(models) waterEggs=\(waterEggs) orbit=\(orbit) mass=\(w.mass) alive=\(!w.dead) hatching=\(w.hatching) tick=\(w.tick)"
    }
  }
#endif
