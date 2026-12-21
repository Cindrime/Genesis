#if DEBUG && targetEnvironment(simulator)
  import Foundation

  @MainActor enum PopulationCheck {
    // Match the first 30 s of the Population tool. Report the native counts separately:
    // different floating-point implementations can diverge after many collisions.
    static func prepare(_ game: Game, depth: Float) {
      var world = World(seed: 2026)
      var layer = Abyss()
      layer.depth = depth
      layer.descend(0, 0, clock: 0)
      world.abyss = layer
      world.updateEcology(0)
      for _ in 0..<1800 {
        world.animals[0].hp = 100
        world.animals[0].energy = 100
        _ = world.step(Input())
      }
      game.world = world
      // Render the actual habitat without advancing simulation time before pausing.
      game.photo()
    }

    static func showAtlas(_ game: Game) {
      game.start(fresh: false)
      game.pause()
      game.journalPage = .atlas
    }

    static func check(_ game: Game, depth: Float) -> Bool {
      let loaded = Game()
      let s = Census(game.world)
      guard game.screen == .pause, game.journalPage == .atlas, loaded.saved,
        game.world.tick == 1800, loaded.world.tick == 1800, game.world.ocean.depth == depth,
        s.favored == Biome(depth: depth).favoredTrait, s.living > 0, s.entries > 0,
        s.families > 0, s.families <= s.living, s.oldestGeneration > 0, s == Census(loaded.world)
      else { return false }
      let counts = Census.traits.map { String(s.carriers[$0] ?? 0) }.joined(separator: ",")
      let row = "\(s.living),\(s.families),\(s.entries),\(s.oldestGeneration),\(counts)"
      let file = URL.documentsDirectory.appending(path: "census-\(Int(depth)).csv")
      do {
        try Data(("alive,lines,arrivals,generation,fin,veil,antenna,shell\n" + row + "\n").utf8)
          .write(to: file)
        return true
      } catch { return false }
    }
  }
#endif
