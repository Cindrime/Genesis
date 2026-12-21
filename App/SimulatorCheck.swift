#if DEBUG && targetEnvironment(simulator)
  import Foundation

  /// Tool-only control script. Hold each pose until simctl acknowledges the capture.
  @MainActor final class SimulatorCheck {
    private let deep = ProcessInfo.processInfo.arguments.contains("--depth-fixtures")
    private lazy var stages =
      deep ? DeepCheck.stages : ["origin", "swim", "lab", "molt", "fins", "journal"]
    private var phase = 0
    private var elapsed: Float = 0
    private var announced = false

    func waiting(_ game: Game, dt: Float) -> Bool {
      guard phase < stages.count else { return true }
      let stage = stages[phase]
      let folder = URL.documentsDirectory
      func fail(_ message: String) -> Bool {
        try? Data(message.utf8).write(to: folder.appending(path: "failure.txt"))
        return true
      }
      if let error = game.error { return fail(error) }
      elapsed += dt
      let ready: Bool
      switch stage {
      case "lastMolt": ready = game.world.player.progress >= 0.72
      case "swim": ready = game.world.tick >= 120
      case "molt": ready = game.world.player.progress >= 0.6
      case "fins": ready = game.screen == .swim && elapsed >= 1.7
      case "journal": ready = elapsed >= 0.65
      default: ready = elapsed >= (deep ? 0.95 : 1.6)
      }
      guard ready else { return false }
      if !announced {
        if deep && game.screen == .swim && game.world.ocean.giant == nil {
          return fail("Expected a visible titan in " + stage)
        }
        if stage == "swim", game.world.mass < 4 || game.world.player.hp < 100 {
          return fail("The first swim must earn four seeds without a wound.")
        }
        if stage == "molt", game.screen != .molt { return fail("Missing transformation.") }
        if stage == "fins", game.world.player.dna[.fin] != 1 { return fail("Missing fins.") }
        if stage == "journal" {
          let saved = Game()
          guard saved.saved, saved.world.history == [.fin], saved.world.tick == game.world.tick
          else { return fail("The paused game did not restore its lineage.") }
        }
        try? Data(stage.utf8).write(to: folder.appending(path: stage + ".ready"))
        announced = true
      }
      guard FileManager.default.fileExists(atPath: folder.appending(path: stage + ".continue").path)
      else { return true }
      switch stage {
      case "origin":
        game.world = World(seed: 2026)
        game.start(fresh: false)
        game.input.move = [0, -1]
      case "swim": game.lab()
      case "lab": game.evolve(.fin, fins: .jet)
      case "fins": game.pause()
      default: break
      }
      if deep && phase + 1 < stages.count {
        do { try DeepCheck.prepare(stages[phase + 1], game) } catch {
          return fail("Fixture failed after " + stage + " " + String(describing: error))
        }
      }
      phase += 1
      elapsed = 0
      announced = false
      return false
    }
  }
#endif
