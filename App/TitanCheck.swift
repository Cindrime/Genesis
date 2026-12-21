#if DEBUG && targetEnvironment(simulator)
  import Foundation

  @MainActor enum TitanCheck {
    static let stages = [
      "titanSetup", "spores", "vortex", "lungeAim", "lungeHit", "twinWarnings",
      "stillWater", "waveAim", "waveHit", "waveRetry", "waveClear",
    ]

    static func prepare(_ stage: String, _ game: Game) throws {
      guard let index = stages.firstIndex(of: stage), index + 1 < stages.count else { return }
      let next = stages[index + 1]
      // Leave both attempts to the actual display link, with only the stick scripted.
      if next == "waveHit" || next == "waveClear" { return }
      let pose: String
      switch next {
      case "spores": pose = "mother"
      case "vortex": pose = "leviathan"
      case "lungeAim": pose = "warning"
      case "lungeHit": pose = "devourer"
      default: pose = "ancient"
      }
      try DeepCheck.prepare(pose, game)
      var w = game.world
      w.tick = 605
      w.clock = Float(w.tick) / 60
      w.food = []
      w.animals = [w.player]
      w.animals[0].energy = 96
      if pose == "ancient" {
        let age: Float = next == "stillWater" ? 0.63 : next == "twinWarnings" ? 2.45 : 1
        w.abyss?.giant = Colossus(kind: .ancient, center: [-1.2, 0], yaw: 0, age: age)
      }
      if next == "twinWarnings" {
        w.animals.append(Animal(.frenzy, [2.6, 0]))
        w.animals[1].yaw = .pi / 2
        w.predate(1, dt: 1 / 60)
      }
      let data = try Archive.pack(w)
      guard let copy = Archive.restore(data), try Archive.pack(copy) == data else {
        throw DeepCheck.Failure.archive
      }
      game.world = copy
      game.start(fresh: false)
    }

    static func valid(_ stage: String, _ game: Game) -> Bool {
      if stage == "titanSetup" { return true }
      let w = game.world
      guard game.screen == .swim, let g = w.ocean.giant else { return false }
      switch stage {
      case "spores": return g.signal == .nurture
      case "vortex": return g.kind == .leviathan && g.signal == .strike
      case "lungeAim": return g.kind == .devourer && g.signal == .warning
      case "lungeHit": return g.kind == .devourer && g.signal == .strike
      case "twinWarnings": return g.signal == .warning && w.incoming == 1
      case "stillWater": return g.signal == .rest && !g.canStrike(at: w.player.pos)
      case "waveAim", "waveRetry": return g.signal == .warning && w.player.hp == 100
      case "waveHit": return w.player.hp < 99 && g.signal == .strike
      case "waveClear":
        return w.player.hp == 100 && g.signal == .strike && !g.canStrike(at: w.player.pos)
      default: return false
      }
    }
  }
#endif
