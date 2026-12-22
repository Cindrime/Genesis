#if DEBUG && targetEnvironment(simulator)
  import Foundation
  import RealityKit

  /// Controlled replay. All progression after the two fixture changes is driven
  /// by actual game input, including attacks, molts and the terrestrial voyage.
  @MainActor enum AwakeningCheck: ChapterCheck {
    static let stages = [
      "spawn20", "forage20", "lab20", "fin20", "strike20", "passage20",
      "land20", "fruit20", "lungs20", "legs20", "bone20", "roots20",
    ]
    enum Failure: Error { case spawn, seed, fin, bite, gate, life, land, goal, save }
    static var start = 0

    static func frozen(_ stage: String) -> Bool {
      ["spawn20", "passage20"].contains(stage)
    }
    static func steer(_ stage: String, _ game: Game) {
      switch stage {
      case "forage20":
        game.input.move = [0, -1]
      case "strike20":
        let target = game.world.animals.dropFirst().first { $0.hp > 0 }
        game.input = Input(
          move: target.map { ($0.pos - game.world.player.pos).unit } ?? [1, 0],
          attack: true)
      case "fruit20", "lungs20", "legs20", "bone20", "roots20":
        game.input = Pilot.next(game.world)
      default: break
      }
    }
    static func settled(_ stage: String, _ game: Game, _ elapsed: Float) -> Bool {
      let w = game.world
      if w.dead || elapsed > 58 { return true }
      switch stage {
      case "forage20": return w.mass >= 4
      case "fin20": return game.screen == .swim && w.tick > start + 40
      case "strike20": return w.tick > start + 110
      case "land20": return (w.shore?.elapsed ?? 0) >= 1.05
      case "fruit20", "lungs20", "legs20": return w.canAdapt && game.screen == .swim
      case "bone20": return game.screen == .swim && w.tick > start + 46
      case "roots20": return w.shore?.settled == true
      default: return elapsed >= 1.55
      }
    }
    static func prepare(_ stage: String, _ game: Game) throws {
      switch stage {
      case "spawn20":
        game.world = World(seed: 2026)
        game.start(fresh: false)
      case "lab20":
        game.input = Input()
        game.lab()
        game.study.gene = .fin
      case "fin20":
        game.evolve(.fin, fins: .jet)
      case "strike20":
        game.world = try HuntTrial.huntAim.scene()
        game.start(fresh: false)
      case "passage20":
        game.world = try Pilot.sample()
        game.start(fresh: false)
      case "land20":
        game.emerge()
      case "lungs20", "legs20", "bone20": game.adapt()
      default: break
      }
      start = game.world.tick
    }
    static func verify(_ stage: String, _ game: Game) throws -> String {
      let w = game.world
      #if GENESIS_REFERENCE
        guard !w.dead, game.reference.hasBody else { throw Failure.life }
        let visibleShore = game.reference.land
        let backend = "SwiftCPU"
      #else
      guard !w.dead, let renderer = game.sceneForCheck, renderer.skins[0]?.model.isEnabled == true
      else { throw Failure.life }
        let visibleShore = renderer.shoreStage.active
        let backend = "RealityKit"
      #endif
      switch stage {
      case "spawn20": guard w.tick == 0 else { throw Failure.spawn }
      case "forage20", "lab20": guard w.mass >= 4 else { throw Failure.seed }
      case "fin20": guard w.player.dna[.fin] == 1 else { throw Failure.fin }
      case "strike20": guard w.tick > start + 100 else { throw Failure.bite }
      case "passage20": guard w.canEmerge else { throw Failure.gate }
      default:
        guard let s = w.shore, w.onLand, visibleShore else { throw Failure.land }
        let required = [
          "land20": 0, "fruit20": 0, "lungs20": 1, "legs20": 2, "bone20": 3, "roots20": 3,
        ]
        guard required[stage] == s.adaptation else { throw Failure.land }
        if stage == "roots20" && (!s.alphaDefeated || !s.settled) { throw Failure.goal }
        guard let restored = try Archive.restore(Archive.pack(w)),
          restored.shore?.adaptation == s.adaptation, restored.player.pos == w.player.pos
        else { throw Failure.save }
      }
      return
        "renderer=\(backend) tick=\(w.tick) stage=\(w.player.dna.stage) mass=\(w.mass) kills=\(w.kills) hp=\(w.player.hp) adaptation=\(w.shore?.adaptation ?? -1) fruit=\(w.shore?.fruits ?? 0) alpha=\(w.shore?.alphaDefeated ?? false)"
    }
  }
#endif
