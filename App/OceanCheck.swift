#if DEBUG && targetEnvironment(simulator)
  import Foundation
  import RealityKit

  @MainActor enum OceanCheck: ChapterCheck {
    static let stages = [
      "pilgrim", "grotto", "crossing", "vault", "lanterns", "vortex",
      "shelterEye", "cove", "litCove", "midnightSea",
    ]
    enum Failure: Error { case scene, flight, light, energy, cave, gear }
    static func frozen(_ stage: String) -> Bool { stage != "crossing" }
    static func settled(_ stage: String, _ game: Game, _ elapsed: Float) -> Bool {
      if stage == "crossing" {
        return game.world.player.pos.y < Trench.gates[0].y - 2.5 || elapsed > 6
      }
      return elapsed >= 1.65
    }
    static func prepare(_ stage: String, _ game: Game) throws {
      if stage == "crossing" {
        game.input.move = [0, -1]
        return
      }
      var w = World(seed: 71)
      w.animals = [w.player]
      w.food = []
      w.mass = 100
      if ["pilgrim", "litCove", "midnightSea"].contains(stage) {
        guard w.evolve(.antenna), w.evolve(.antenna) else { throw Failure.gear }
        w.animals[0].play(.idle, 0.1)
      }
      w.clock = 1
      switch stage {
      case "pilgrim": w.clock = 0
      case "grotto": w.animals[0].pos = Trench.gates[0] + V(0, 3.8)
      case "vault": w.animals[0].pos = Trench.gates[1]
      case "lanterns": w.clock = 20
      case "vortex", "shelterEye":
        w.clock = 52
        if stage == "vortex" { w.animals[0].pos = [3, 0] }
      case "cove", "litCove": w.animals[0].pos = [9, -5]
      default: break
      }
      w.tick = Int(w.clock * 60)
      var sea = Abyss()
      sea.descend(1, (stage == "midnightSea" ? 124 : 4) / 12, clock: w.clock)
      w.abyss = sea
      w.animals[0].energy = 55
      game.world = w
      game.start(fresh: false)
      game.high = !["vault", "shelterEye"].contains(stage)
      if stage == "vault" {
        game.photo()
        game.orbit = -1.3
        game.magnification = 0.6
        game.photoGuides = false
      }
      #if !GENESIS_REFERENCE
        game.sceneForCheck?.lastScreen = nil
      #endif
    }
    static func verify(_ stage: String, _ game: Game) throws -> String {
      let w = game.world
      let p = w.player.pos
      let field = w.pelagic
      #if GENESIS_REFERENCE
        let r = game.reference.scene
        let cut = Trench.portal(hero: p, camera: r.image.lens.eye)
        guard game.reference.hasBody, !game.reference.land, r.lastClock == w.clock,
          !r.caves.indices.isEmpty, !r.shelf.indices.isEmpty, cut.z.isFinite, cut.w.isFinite
        else { throw Failure.scene }
      #else
        guard let r = game.sceneForCheck, r.reef.resident, r.reef.highDetail == game.effectiveHigh,
          r.skins[0]?.model.isEnabled == true, let cut = r.reef.openingRay,
          (V(cut.x, cut.y) - p).length < 0.32
        else { throw Failure.scene }
      #endif
      let energy = field.energyRate(at: p, shell: 0)
      switch stage {
      case "pilgrim":
        #if GENESIS_REFERENCE
          guard !r.wing.indices.isEmpty, Trench.ray(at: r.lastClock).position == Trench.ray(at: 0).position
          else { throw Failure.flight }
        #else
          guard r.reef.pilgrimPosition == Trench.ray(at: 0).position else { throw Failure.flight }
        #endif
      case "crossing":
        guard p.y < Trench.gates[0].y - 2.4, !w.dead else { throw Failure.cave }
      case "lanterns": guard energy > 4 else { throw Failure.energy }
      case "vortex": guard energy < -2 else { throw Failure.energy }
      case "shelterEye": guard energy == 0 else { throw Failure.energy }
      case "midnightSea", "cove", "litCove":
        guard field.umbra(at: p) > 0.9 else { throw Failure.light }
      default: break
      }
      return
        "pos=\(p) portal=\(cut) high=\(game.effectiveHigh) lightLoss=\(field.umbra(at:p)) energy=\(energy) vision=\(w.pelagicSight(for:w.player))"
    }
  }
#endif
