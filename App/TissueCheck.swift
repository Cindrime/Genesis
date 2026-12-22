#if DEBUG && targetEnvironment(simulator)
  import Foundation
  import RealityKit

  @MainActor enum TissueCheck: ChapterCheck {
    static let stages = [
      "inspiration", "expiration", "swallow", "digest", "touch", "cut", "budLeft", "healed", "drift",
    ]
    enum Failure: Error { case seed, archive, geometry, digestion, impact, scar, collision, repair }
    static func prepare(_ stage: String, _ game: Game) throws {
      var w = World(seed: 71)
      w.animals = [w.player]
      w.food = []
      var poseTime: Float = 0
      switch stage {
      case "inspiration": poseTime = Float.pi / 12
      case "expiration": poseTime = Float.pi / 2
      case "swallow", "digest":
        w.food = [w.player.pos]
        guard w.step(Input()).contains(.feed) else { throw Failure.seed }
        w.food = []
        for _ in 0..<(stage == "swallow" ? 22 : 68) { _ = w.step(Input()) }
        poseTime = w.clock
      default:
        w.mass = 100
        for gene: Gene in [.tendril, .tendril] {
          guard w.evolve(gene) else { throw Failure.seed }
        }
        if stage == "touch" {
          w.animals.append(Animal(.grazer, V(0.76, -1.32) * w.player.size))
        } else {
          guard w.evolve(.repair), w.evolve(.repair) else { throw Failure.seed }
          w.hurt(0, 40, [2, 0])
          guard w.player.physiology?.leftLoss == 1 else { throw Failure.impact }
          let count = stage == "cut" ? 0 : stage == "budLeft" ? 100 : 220
          for _ in 0..<count { w.recover(0, 1 / 60) }
        }
        w.animals[0].play(.idle, 0.1)
      }
      guard let run = try Archive.restore(Archive.pack(w)) else { throw Failure.archive }
      game.world = run
      game.start(fresh: false)
      game.high = stage != "drift"
      game.photo()
      game.photoGuides = false
      game.photoVitals = stage != "touch"
      game.magnification = w.player.dna.total == 0 ? 1.88 : 1.25
      game.orbit = w.player.dna.total > 0 ? -0.54 : 0
      // Each image captures a new paused world. Rebuild the pose once and
      // allow the normal photo camera time to converge.
      game.sceneForCheck?.lastScreen = nil
      game.sceneForCheck?.time = poseTime
      #if GENESIS_REFERENCE
        game.reference.poseTime = poseTime
      #endif
    }

    static func verify(_ stage: String, _ game: Game) throws -> String {
      #if GENESIS_REFERENCE
        guard let surface = game.reference.scene.bodies[0] else { throw Failure.geometry }
      #else
        guard let skin = game.sceneForCheck?.skins[0], skin.model.isEnabled else { throw Failure.geometry }
        let surface = skin.surface
      #endif
      guard game.screen == .photo, let body = surface.physiology,
        body == (game.world.player.physiology ?? Physiology())
      else { throw Failure.geometry }
      let vertices = surface.vertices
      let width = vertices.filter { $0.uv.x < 0.5 }.map { abs($0.p.x) }.max() ?? 0
      let beat = vertices.first { (0.5...1.5).contains($0.uv.x) }?.light.y ?? 0
      let meal = vertices.filter { $0.uv.x >= 6.5 }.min { $0.light.y < $1.light.y }
      let marks = vertices.filter { $0.light.y < -1.01 }.count
      switch stage {
      case "inspiration":
        guard beat < -0.8 else { throw Failure.geometry }
      case "expiration":
        guard beat > -0.6 else { throw Failure.geometry }
      case "swallow", "digest":
        guard let meal, meal.light.y < -0.80, abs(meal.uv.y - body.digestion) < 0.05,
          game.world.mass == 1 else { throw Failure.digestion }
      case "touch":
        guard surface.armContact.mantleHits > 0 else { throw Failure.collision }
      default:
        guard marks > 0, body.scars.count == 1 else { throw Failure.scar }
        guard body.rightLoss == 0 else { throw Failure.impact }
        if stage == "cut" && body.leftLoss != 1 { throw Failure.impact }
        if stage == "budLeft" && !(0.51...0.56).contains(body.leftLoss) { throw Failure.repair }
        if (stage == "healed" || stage == "drift") && body.leftLoss != 0 { throw Failure.repair }
      }
      return "width=\(width) heart=\(beat) digestion=\(body.digestion) leftLoss=\(body.leftLoss) scarVertices=\(marks) contacts=\(surface.armContact.mantleHits) interArm=\(surface.armContact.armHits) high=\(game.effectiveHigh)"
    }
  }
#endif
