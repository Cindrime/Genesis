#if DEBUG && targetEnvironment(simulator)
  import Foundation

  @MainActor enum FinCheck {
    static let stages = ["compare", "before", "half", "jet", "jetSwim", "sail", "sailSwim"]

    static func prepare(_ game: Game, path: FinPath, fraction: Float) throws {
      var world = World(seed: 2026)
      world.mass = 36
      guard world.evolve(.fin) else { throw Failure.setup }
      world.animals[0].play(.idle, 0.1)
      game.world = world
      game.start(fresh: false)
      game.lab()
      game.high = path == .jet
      var choice = game.study
      choice.fins = path
      choice.fraction = fraction
      game.study = choice
    }

    static func issue(_ stage: String, _ game: Game) -> String? {
      let w = game.world
      let path: FinPath = stage.hasPrefix("sail") ? .sail : .jet
      if stage.hasSuffix("Swim") {
        guard game.screen == .swim, w.player.dna.finPath == path, w.history == [.fin, .fin],
          w.player.dna[.fin] == 2, game.illustration == nil, game.high == (path == .jet)
        else { return "Specialization did not reach gameplay" }
        let loaded = Game()
        guard loaded.saved, loaded.world.player.dna == w.player.dna,
          !loaded.world.player.transforming, loaded.world.mass == 21
        else { return "Final autosave did not contain the purchased form" }
      } else if stage != "compare" {
        guard game.screen == .genes, w.mass == 32, w.history == [.fin], w.tick == 0,
          w.player.dna.finPath == nil, game.study.gene == .fin
        else { return "Preview spent resources or advanced time" }
        if stage == "before" {
          guard game.illustration == nil else { return "Expected original anatomy" }
        } else {
          guard let shown = game.illustration, shown.player.dna.finPath == path,
            shown.player.transforming == (stage == "half")
          else { return "Missing preview" }
        }
      }
      return nil
    }
    enum Failure: Error { case setup }
  }
#endif
