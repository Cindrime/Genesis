#if DEBUG && targetEnvironment(simulator)
  import Foundation

  /// Driver for Tools/simulator.sh, isolated from normal app launches.
  @MainActor final class SimulatorCheck {
    private var phase = 0
    private var elapsed: Float = 0
    private var announced = false

    func advance(_ game: Game, dt: Float) {
      guard phase < 3 else { return }
      let stage = ["origin", "swim", "lab"][phase]
      let folder = URL.documentsDirectory
      if let error = game.error {
        try? Data(error.utf8).write(to: folder.appending(path: "failure.txt"))
        return
      }
      elapsed += dt
      guard elapsed >= 2 else { return }
      if !announced {
        try? Data(stage.utf8).write(to: folder.appending(path: stage + ".ready"))
        announced = true
      }
      guard FileManager.default.fileExists(atPath: folder.appending(path: stage + ".continue").path)
      else { return }
      if phase == 0 {
        game.world = World(seed: 2026)
        game.start(fresh: false)
        game.input.move = [0, -1]
      } else if phase == 1 {
        game.lab()
      }
      phase += 1
      elapsed = 0
      announced = false
    }
  }
#endif
