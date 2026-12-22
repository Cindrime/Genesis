#if DEBUG && targetEnvironment(simulator)
  import Foundation
  import RealityKit

  @MainActor enum GeneTreeCheck: ChapterCheck {
    static let stages = [
      "geneBranches", "geneBloom", "geneWhip", "geneGuard", "genePhantom", "geneCloak",
      "geneForager", "geneTurbine",
    ]
    enum Failure: Error {
      case setup, catalogue(Int), projection, molt, synthesis, effect, archive, geometry, stealth
    }

    /// Checks both exclusive routes using fresh organisms, including all 48 transactions.
    static func catalogue() throws -> Int {
      var tested = Set<Trait>()
      for branch in [0, 1] {
        var world = World(seed: 130)
        world.animals = [world.player]
        world.food = []
        world.kills = 5
        world.mass = 3000
        for gene in Gene.allCases + Gene.allCases {
          guard world.evolve(gene) else { throw Failure.setup }
        }
        let history = world.history
        for trait in Trait.allCases where trait.branch == branch {
          let mass = world.mass
          let dna = world.player.dna
          let count = dna.anatomy().count
          let extra = 2 * (1 + dna.unlocks(trait).count)
          guard let projection = world.traitProjection(trait, fraction: 0.62),
            world.specialize(trait), !world.specialize(trait),
            projection.player.dna == world.player.dna,
            world.mass == mass - trait.cost, world.history == history,
            world.player.dna.phenotype != dna.phenotype,
            world.player.dna.anatomy().count == count + extra
          else { throw Failure.catalogue(trait.id) }
          tested.insert(trait)
        }
        guard let restored = try Archive.restore(Archive.pack(world)),
          restored.player.dna == world.player.dna,
          restored.player.dna.syntheses == Synthesis.allCases
        else { throw Failure.archive }
      }
      guard tested.count == 48 else { throw Failure.setup }
      return tested.count
    }

    static func settled(_ stage: String, _ game: Game, _ elapsed: Float) -> Bool {
      if stage == "geneBloom" { return game.world.player.progress >= 0.58 || elapsed > 1.5 }
      return elapsed >= 1.4
    }

    static func sample(_ stage: String) throws -> World {
      var w = World(seed: 130)
      w.animals = [w.player]
      w.food = []
      w.mass = 120
      func install(_ traits: [Trait]) throws {
        for trait in traits {
          guard w.evolve(trait.family), w.specialize(trait) else { throw Failure.setup }
        }
        w.animals[0].play(.idle, 1)
      }
      switch stage {
      case "geneBranches":
        try install([.sucker])
        guard w.evolve(.volt) else { throw Failure.setup }
        w.animals[0].play(.idle, 1)
        w.mass = 32
      case "geneWhip":
        try install([.sucker, .capacitor])
        var prey = Animal(.dart, [0.64, -1.72])
        prey.hp = 80
        w.animals.append(prey)
        w.attack(0)
        w.recover(1, 0.11)
        w.animals[0].remaining = 0.17
        guard (w.animals[1].wounds?.stun ?? 0) > 0.25, w.grasp(at: 0.8) != nil
        else { throw Failure.effect }
      case "geneGuard":
        try install([.quill, .plating])
        w.animals.append(Animal(.stalker, [-1.47, 0]))
        w.attack(1)
        guard w.player.action == .hit, w.animals[1].hp < 23 else { throw Failure.effect }
        w.animals[0].remaining = 0.15
      case "genePhantom", "geneCloak":
        try install([.diffuser, .lens])
        w.animals[0].cooldown = -1
        w.animals[0].intent = [0.3, -0.3]
        w.animals[0].play(.swim, 1)
        let predator = Animal(.stalker, [2.4, -1])
        guard w.player.concealed(from: predator) else { throw Failure.stealth }
        if stage == "geneCloak" { w.animals.append(predator) }
      case "geneForager":
        try install([.lash, .pouch])
        w.food = [[1.12, -1.32], [-1.95, 1.14]]
        w.drawFood(0.16)
        guard w.gatheringTarget != nil, w.food[0].length < 1.6 else { throw Failure.effect }
      case "geneTurbine":
        try install([.foil, .coil])
        guard w.step(Input(move: [0, -1], dash: true)).contains(.dash),
          w.player.dna.phenotype.dashSpeed > 3, w.player.boost > 0
        else { throw Failure.effect }
        w.animals[0].remaining = 0.18
      default: throw Failure.setup
      }
      guard let restored = try Archive.restore(Archive.pack(w)) else { throw Failure.archive }
      return restored
    }

    static func prepare(_ stage: String, _ game: Game) throws {
      if stage == "geneBloom" {
        game.specialize(.capacitor)
        guard game.screen == .molt, game.world.mass == 32 - Trait.capacitor.cost,
          game.world.player.dna.lastTrait == .capacitor
        else { throw Failure.molt }
        return
      }
      game.world = try sample(stage)
      game.start(fresh: false)
      game.high = stage != "geneCloak"
      game.sceneForCheck?.lastScreen = nil
      if stage == "geneBranches" {
        game.lab()
        var study = game.study
        study.gene = .volt
        study.trait = .capacitor
        study.fraction = 1
        game.study = study
        game.orbit = -0.74
      } else if stage != "geneCloak" {
        game.photo()
        game.photoGuides = false
        game.photoVitals = false
        game.magnification = stage == "geneGuard" ? 1.45 : 1.16
        game.orbit = stage == "geneTurbine" ? 1.26 : -0.91
        #if GENESIS_REFERENCE
          game.reference.poseTime = stage == "geneWhip" ? 0.8 : 2.36
        #else
          game.sceneForCheck?.time = stage == "geneWhip" ? 0.8 : 2.36
        #endif
      }
    }

    static func verify(_ stage: String, _ game: Game) throws -> String {
      #if GENESIS_REFERENCE
        guard let surface = game.reference.scene.bodies[0], let dna = game.reference.scene.genes[0]
        else { throw Failure.geometry }
      #else
        guard let skin = game.sceneForCheck?.skins[0], skin.model.isEnabled else { throw Failure.geometry }
        let surface = skin.surface, dna = skin.dna
      #endif
      guard dna == (game.illustration ?? game.world).player.dna
      else { throw Failure.geometry }
      let expected: Synthesis
      var count = 0
      switch stage {
      case "geneBranches":
        expected = .whip
        guard game.screen == .genes, game.study.trait == .capacitor,
          game.world.player.dna.syntheses.isEmpty, game.world.mass == 32,
          game.world.offer(.capacitor).ready
        else { throw Failure.projection }
        count = try catalogue()
      case "geneBloom":
        expected = .whip
        guard game.screen == .molt, game.world.player.transforming,
          surface.budding.count == 4
        else { throw Failure.molt }
      case "geneWhip":
        expected = .whip
        guard surface.grasp != nil else { throw Failure.effect }
      case "geneGuard": expected = .guardPlate
      case "genePhantom", "geneCloak":
        expected = .phantom
        if stage == "geneCloak" {
          guard surface.vertices.allSatisfy({ $0.light.x == -2 }) else {
            throw Failure.stealth
          }
        }
      case "geneForager":
        expected = .forager
        guard surface.gatheringTarget != nil else { throw Failure.effect }
      case "geneTurbine": expected = .turbine
      default: throw Failure.setup
      }
      guard dna.syntheses == [expected],
        surface.parts.filter({ $0.synthesis == expected }).count == 2
      else { throw Failure.synthesis }
      let pigment = Float(expected.rawValue + 8)
      let vertices = surface.vertices.filter { abs($0.uv.x - pigment) < 0.5 }
      guard !vertices.isEmpty,
        vertices.allSatisfy({
          $0.p.x.isFinite && $0.p.y.isFinite && $0.p.z.isFinite
        })
      else { throw Failure.geometry }
      let tested = count == 0 ? "" : "catalogue=\(count) "
      return tested
        + "synthesis=\(expected) organs=2 vertices=\(vertices.count) high=\(game.effectiveHigh)"
    }
  }
#endif
