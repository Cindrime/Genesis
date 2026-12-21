#if DEBUG && targetEnvironment(simulator)
  import Foundation

  /// Isolated rendering fixtures. These seeded poses are not a recorded playthrough.
  @MainActor enum DeepCheck {
    static let stages = [
      "setup", "mother", "leviathan", "warning", "devourer", "ancient",
      "lastMolt", "fin", "tendril", "thorn", "shell", "volt", "veil", "antenna", "repair", "largeText",
    ]
    private static let names = [
      "fin", "tendril", "thorn", "shell", "volt", "veil", "antenna", "repair",
    ]
    static func prepare(_ stage: String, _ game: Game) throws {
      let crown = names.firstIndex(of: stage == "largeText" ? "tendril" : stage).flatMap { Gene(rawValue: $0) }
      let first = crown ?? .fin
      var w = World(seed: 2026)
      w.mass = 2000
      w.kills = 7
      let plan = [first] + Gene.allCases.filter { $0 != first } + Gene.allCases
      let count = crown != nil ? 16 : stage == "lastMolt" ? 15 : 10
      for gene in plan.prefix(count) {
        guard w.evolve(gene) else { throw Failure.setup }
      }
      w.animals[0].play(.idle, 0.1)
      w.mass = 72
      w.clock = 4
      w.tick = 240
      if crown == nil && stage != "lastMolt" {
        let kind: Titan
        let depth: Float
        let age: Float
        let center: V
        switch stage {
        case "mother": (kind, depth, age, center) = (.mother, 44, 7.3, [-3.6, 0])
        case "leviathan": (kind, depth, age, center) = (.leviathan, 85, 6.7, [0, -2.35])
        case "warning": (kind, depth, age, center) = (.devourer, 123, 1.8, [0, -1.3])
        case "devourer": (kind, depth, age, center) = (.devourer, 123, 4.0, [0, -1.3])
        case "ancient": (kind, depth, age, center) = (.ancient, 164, 6.45, [4.6, 0])
        default: throw Failure.setup
        }
        var sea = Abyss()
        sea.descend(1, depth / 12, clock: w.clock)
        sea.wait = 0
        sea.giant = Colossus(kind: kind, center: center, yaw: -1.48, age: age)
        w.abyss = sea
        w.mass = 18
      }
      guard let restored = try Archive.restore(Archive.pack(w)) else { throw Failure.archive }
      game.world = restored
      game.start(fresh: false)
      if let crown {
        guard game.world.imprint == crown else { throw Failure.setup }
        game.lab()
      } else if stage == "lastMolt" {
        game.lab()
        game.evolve(.repair, fins: .jet)
        guard game.world.imprint == first else { throw Failure.setup }
      }
    }
    enum Failure: Error { case setup, archive }
  }
#endif
