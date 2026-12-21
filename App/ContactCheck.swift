#if DEBUG && targetEnvironment(simulator)
  import Foundation

  @MainActor enum ContactCheck {
    static let stages = [
      "contactSetup", "forestContact", "deepContact", "struck", "sector", "evaded", "approach", "burn",
      "headOn", "flank",
      "counterLoss",
    ]
    static func prepare(_ stage: String, _ game: Game) {
      switch stage {
      case "contactSetup": PopulationCheck.prepare(game, depth: 48)
      case "forestContact": PopulationCheck.prepare(game, depth: 132)
      case "deepContact", "struck":
        var w = World(seed: 55)
        w.tick = 605
        w.clock = Float(w.tick) / 60
        w.food = []
        w.animals = [w.player, Animal(.frenzy, [0, -2.6])]
        w.animals[1].yaw = .pi
        w.predate(1, dt: 1 / 60)
        game.world = w
        game.start(fresh: false)
      case "evaded", "approach", "burn", "headOn":
        var w = World(seed: 2026)
        w.animals = [w.player]
        w.food = []
        w.tick = 1800
        w.clock = 30
        w.animals[0].dna.ranks = [1, 1, 0, 0, 0, 0, 0, 0]
        w.mutations = [.fin, .tendril]
        w.mass = 4
        if stage == "evaded" || stage == "approach" {
          w.animals[0].pos = World.vents[0] + V(0, stage == "evaded" ? 2.8 : 0.9)
          w.animals[0].vel = [0, -4]
        } else {
          w.animals[0].hp = 14
          w.animals.append(Animal(.warden, [0, -2.05]))
          w.animals[1].yaw = stage == "burn" ? .pi : .pi / 2
        }
        game.world = w
        game.start(fresh: false)
      case "flank": game.input.attack = true
      default: break
      }
    }

    static func valid(_ stage: String, _ game: Game) -> Bool {
      let w = game.world
      switch stage {
      case "forestContact", "deepContact":
        return game.screen == .photo && w.tick == 1800
          && w.ocean.depth == (stage == "forestContact" ? 48 : 132)
      case "struck": return (83...85).contains(w.player.hp) && w.animals[1].cooldown > 0
      case "sector": return w.incoming == 1 && w.player.hp == 100
      case "evaded":
        return w.incoming == nil && w.player.hp == 100 && w.animals[1].cooldown > 0
      case "approach": return w.ventAlert?.inside == false
      case "burn": return w.ventAlert?.inside == true
      case "headOn": return w.counterTarget == nil && w.attackTargets(0, charge: 0).first?.id == 1
      case "flank": return w.counterTarget == 1
      case "counterLoss": return game.screen == .lost && w.defeat == .counter(.warden)
      default: return true
      }
    }
  }
#endif
