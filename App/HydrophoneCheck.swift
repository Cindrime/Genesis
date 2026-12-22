#if DEBUG && targetEnvironment(simulator)
  import Foundation

  /// The simulator can check synthesis, direction and gain scheduling.
  /// Hearing the speakers, headphones and route changes is a device check.
  @MainActor enum HydrophoneCheck: ChapterCheck {
    static let stages = ["choirLeft", "pursuerEast", "pursuerWest", "deepHush"]
    enum Failure: Error { case scene, bank, direction, fade }

    static func prepare(_ stage: String, _ game: Game) throws {
      var w = World(seed: 1291)
      w.animals = [w.player]
      w.food = []
      w.clock = stage == "choirLeft" ? 19 : 1
      w.tick = Int(w.clock * 60)
      var sea = Abyss()
      switch stage {
      case "pursuerEast", "pursuerWest":
        let east = stage == "pursuerEast"
        w.animals.append(Animal(.stalker, east ? [2,0] : [-2,0]))
        w.threats = true
        sea.depth = east ? 45 : 85
      case "deepHush": sea.depth = 129
      default: sea.depth = 3
      }
      sea.deepest = sea.depth
      sea.descend(0, 0, clock: w.clock)
      w.abyss = sea
      game.world = w
      game.start(fresh: false)
      game.sceneForCheck?.lastScreen = nil
    }

    static func verify(_ stage: String, _ game: Game) throws -> String {
      let (mix, count, playing) = game.hydrophoneForCheck
      guard game.screen == .swim else { throw Failure.scene }
      guard count == WaterVoice.allCases.count else { throw Failure.bank }
      let biome = game.world.ocean.biome.rawValue
      let index = stage == "choirLeft" ? WaterVoice.choir.rawValue : WaterVoice.current.rawValue
      guard mix.gains[biome] > 0.79 else { throw Failure.fade }
      if stage == "deepHush" {
        guard mix.gains[index] < 0.29 else { throw Failure.fade }
      } else {
        let side: Float = stage == "pursuerEast" ? 1 : -1
        guard mix.gains[index] > 0.5, mix.bearing[index] * side > 0.53 else { throw Failure.direction }
      }
      return "layers=\(count) biome=\(biome) bed=\(mix.gains[biome]) accent=\(mix.gains[index]) pan=\(mix.bearing[index]) engineVoices=\(playing)"
    }
  }
#endif
