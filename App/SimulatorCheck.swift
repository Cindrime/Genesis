#if DEBUG && targetEnvironment(simulator)
  import Foundation

  /// Tool-only control script. Hold each pose until simctl acknowledges the capture.
  @MainActor final class SimulatorCheck {
    private let chapter = Chapters.selected()
    private let deep = ProcessInfo.processInfo.arguments.contains("--depth-fixtures")
    private let guideOnly = ProcessInfo.processInfo.arguments.contains("--guide-only")
    private let presentation = ProcessInfo.processInfo.arguments.contains("--presentation-check")
    private lazy var stages: [String] = {
      if let chapter { return ["warmup"] + chapter.stages }
      let args = ProcessInfo.processInfo.arguments
      if args.contains("--performance") { return PerformanceCheck.stages }
      if guideOnly { return ["guideSetup", "compass", "replenish"] }
      if presentation {
        return args.contains("--after-restart") ? PresentationCheck.revisit : PresentationCheck.open
      }
      if args.contains("--titan-check") { return TitanCheck.stages }
      if args.contains("--contact-check") { return ContactCheck.stages }
      if args.contains("--fin-check") { return FinCheck.stages + ["bud"] }
      if args.contains("--before-restart") { return ["setup", "bud"] }
      if args.contains("--after-damage") { return ["recovered", "growing", "lastMolt", "mature"] }
      if args.contains("--after-restart") { return ["restored", "growing", "lastMolt", "mature"] }
      return deep
        ? DeepCheck.stages
        : [
          "origin", "swim", "lab", "molt", "fins", "journal", "forestScene", "forestCensus",
          "deepScene", "deepCensus",
        ]
    }()
    private var phase = 0
    var staticSwim: Bool {
      if let chapter, phase < stages.count { return chapter.frozen(stages[phase]) }
      if phase < stages.count && PerformanceCheck.frozen.contains(stages[phase]) { return true }
      return phase < stages.count
        && ["sector", "approach", "burn", "headOn", "flank",
            "spores", "vortex", "lungeAim", "lungeHit", "twinWarnings",
            "stillWater", "waveAim", "waveRetry", "compass"].contains(stages[phase])
    }
    // Press dash 300 ms into the 550 ms warning, independent of display refresh.
    func steer(_ game: Game) {
      if phase < stages.count, chapter == AwakeningCheck.self {
        AwakeningCheck.steer(stages[phase], game)
      }
      guard chapter == nil else { return }
      if phase < stages.count, ["replenish", "perfRise"].contains(stages[phase]) {
        game.input.dive = -1
        game.input.move = game.world.tick >= 6592 ? (game.world.seedGuide?.bearing ?? .zero) : .zero
      }
      if phase < stages.count, stages[phase] == "waveClear" {
        game.input.move = (623..<699).contains(game.world.tick) ? [1, 0] : .zero
      }
      if phase < stages.count, stages[phase] == "evaded", game.world.tick == 623 {
        game.input.move = [1, 0]
        game.input.dash = true
      }
    }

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
      if chapter == nil && stage == "recovered" {
        guard game.error == "Partita recuperata dalla copia di sicurezza." else {
          return fail("Missing recovery notice")
        }
      } else if let error = game.error { return fail(error) }
      elapsed += dt
      let ready: Bool
      switch stage {
      case "warmup": ready = game.launch == .ready || game.launch == .delayed
      case _ where chapter != nil: ready = chapter!.settled(stage, game, elapsed)
      case "replenish", "perfRise": ready = game.world.tick >= 6754
      case "exported": ready = game.exposure != nil && elapsed >= 1
      case "jetSwim", "sailSwim":
        ready = game.screen == .swim && game.world.tick >= 60
      case "bud": ready = game.world.player.progress >= 0.24
      case "growing": ready = game.world.player.progress >= 0.48
      case "waveHit", "waveClear": ready = game.world.tick >= 771
      case "struck", "evaded": ready = game.world.tick >= 650
      case "counterLoss": ready = game.screen == .lost && elapsed > 1.6
      case "mature": ready = game.screen == .swim && elapsed >= 0.75
      case "lastMolt": ready = game.world.player.progress >= 0.72
      case "swim": ready = game.world.tick >= 120
      case "molt": ready = game.world.player.progress >= 0.6
      case "fins": ready = game.screen == .swim && elapsed >= 1.7
      case "journal": ready = elapsed >= 0.65
      default: ready = elapsed >= (deep ? 0.95 : 1.6)
      }
      guard ready else { return false }
      if !announced {
        if let chapter {
          do {
            if stage == "warmup" {
              guard game.launch == .ready else { return fail("First light timed out") }
              try (stages.joined(separator: "\n") + "\n").write(
                to: folder.appending(path: "chapter.txt"), atomically: true, encoding: .utf8)
            } else {
              #if GENESIS_REFERENCE
                let report = "renderer=SwiftCPU " + (try chapter.verify(stage, game))
              #else
                let report = try chapter.verify(stage, game)
              #endif
              try report.write(to: folder.appending(path: stage + ".report"),
                               atomically: true, encoding: .utf8)
            }
          } catch { return fail("Verification in \(stage): \(error)") }
        } else {
          // Legacy tours own their own stage names. In particular, "vortex"
          // also names a storm in the ocean chapter, with no titan present.
          if PerformanceCheck.stages.contains(stage) {
            do { try PerformanceCheck.verify(stage, game) }
            catch { return fail("Performance check failed at \(stage): \(error)") }
          }
          if presentation || guideOnly {
            do { try PresentationCheck.verify(stage, game) }
            catch { return fail("Presentation verification failed at \(stage): \(error)") }
          }
          if TitanCheck.stages.contains(stage) && !TitanCheck.valid(stage, game) {
            return fail("Titan check failed in " + stage + " at tick " + String(game.world.tick))
          }
          if ContactCheck.stages.contains(stage) && !ContactCheck.valid(stage, game) {
            return fail("Contact check failed in " + stage)
          }
          if FinCheck.stages.contains(stage), let message = FinCheck.issue(stage, game) {
            return fail(message)
          }
          if ["bud", "growing", "lastMolt"].contains(stage) {
            guard game.screen == .molt, game.world.imprint == .fin,
              game.world.player.action == .molt, game.world.history.last == .repair
            else { return fail("Expected a visible final molt in " + stage) }
          }
          if stage == "bud" {
            game.save()
            if let error = game.error { return fail(error) }
          }
          if stage == "restored" || stage == "recovered" {
            guard game.saved, game.screen == .menu, game.world.imprint == .fin,
              game.world.tick == 240, game.mutation == .repair,
              (0.24...0.30).contains(game.world.player.progress)
            else { return fail("Missing saved transformation after relaunch") }
          }
          if stage == "mature" && game.world.imprint != .fin {
            return fail("Lost the first organ on leaving the chrysalis")
          }
          if deep && game.screen == .swim && game.world.ocean.giant == nil {
            return fail("Expected a visible titan in " + stage)
          }
          if stage == "swim", game.world.mass < 4 || game.world.player.hp < 100 {
            return fail("The first swim must earn four seeds without a wound.")
          }
          if stage == "molt", game.screen != .molt { return fail("Missing transformation.") }
          if stage == "fins", game.world.player.dna[.fin] != 1 { return fail("Missing fins.") }
          if stage == "forestCensus" || stage == "deepCensus" {
            guard PopulationCheck.check(game, depth: stage == "forestCensus" ? 48 : 132) else {
              return fail("Population or restored atlas did not match in " + stage)
            }
          }
          if stage == "journal" {
            let saved = Game()
            guard saved.saved, saved.world.history == [.fin], saved.world.tick == game.world.tick
            else { return fail("The paused game did not restore its lineage.") }
          }
        }
        try? Data(stage.utf8).write(to: folder.appending(path: stage + ".ready"))
        announced = true
      }
      guard FileManager.default.fileExists(atPath: folder.appending(path: stage + ".continue").path)
      else { return true }
      if let chapter {
        if phase + 1 < stages.count {
          do { try chapter.prepare(stages[phase + 1], game) }
          catch { return fail("Preparation of \(stages[phase + 1]): \(error)") }
        }
      } else {
        if PerformanceCheck.stages.contains(stage) {
          do { try PerformanceCheck.advance(stage, game) }
          catch { return fail("Performance check failed after \(stage): \(error)") }
        }
        if presentation || guideOnly {
          do { try PresentationCheck.advance(stage, game) }
          catch { return fail("Presentation transition failed at \(stage): \(error)") }
        }
        if TitanCheck.stages.contains(stage) {
          do { try TitanCheck.prepare(stage, game) }
          catch { return fail("Titan pose failed after " + stage + " " + String(describing: error)) }
        }
        if ContactCheck.stages.contains(stage) { ContactCheck.prepare(stage, game) }
        switch stage {
        case "compare", "jetSwim":
          do {
            try FinCheck.prepare(
              game, path: stage == "compare" ? .jet : .sail,
              fraction: stage == "compare" ? 0 : 1)
          } catch { return fail("Could not prepare the fin preview") }
        case "before": game.study.fraction = 0.5
        case "half": game.study.fraction = 1
        case "jet", "sail": game.evolve(.fin, fins: game.study.fins)
        case "setup" where !deep, "sailSwim":
          do { try DeepCheck.prepare("lastMolt", game) } catch {
            return fail("Could not prepare the final molt")
          }
        case "restored", "recovered":
          game.error = nil
          game.start(fresh: false)
        case "origin":
          game.world = World(seed: 2026)
          game.start(fresh: false)
          game.input.move = [0, -1]
        case "swim": game.lab()
        case "lab": game.evolve(.fin, fins: .jet)
        case "fins": game.pause()
        case "forestScene", "deepScene": PopulationCheck.showAtlas(game)
        case "journal": PopulationCheck.prepare(game, depth: 48)
        case "forestCensus": PopulationCheck.prepare(game, depth: 132)
        default: break
        }
        if deep && phase + 1 < stages.count {
          do { try DeepCheck.prepare(stages[phase + 1], game) } catch {
            return fail("Fixture failed after " + stage + " " + String(describing: error))
          }
        }
      }
      phase += 1
      elapsed = 0
      announced = false
      return false
    }
  }
#endif
