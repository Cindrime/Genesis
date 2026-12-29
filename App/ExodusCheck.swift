#if DEBUG && targetEnvironment(simulator)
  import Foundation
  import RealityKit

  /// Discrete checkpoints, not a continuous gameplay recording. Replay from
  /// Pilot's sea fixture. Never grant a pearl or assign a destination by hand.
  @MainActor enum ExodusCheck: ChapterCheck {
    static let stages = ["egg21", "log21", "market21", "guard21", "south21", "victory21", "dye21"]
    enum Failure: Error { case travel, journal, market, finish, restore, rendering }

    static func frozen(_ stage: String) -> Bool { stage != "victory21" }
    static func settled(_ stage: String, _ game: Game, _ elapsed: Float) -> Bool {
      elapsed >= 1.1 && (stage != "victory21" || game.screen == .pause || elapsed > 5)
    }

    static func prepare(_ stage: String, _ game: Game) throws {
      switch stage {
      case "egg21":
        var w = try Pilot.sample()
        guard w.emerge() else { throw Failure.travel }
        for _ in 0..<5300 {
          if w.canAdapt { _ = w.adapt() }
          _ = w.step(Pilot.next(w))
          if w.shore?.settled == true || w.dead { break }
        }
        guard w.shore?.brood.carrying == true else { throw Failure.travel }
        game.world = w
        game.start(fresh: false)
      case "log21": game.pause()
      case "market21":
        game.nursery = true
        let pearls = game.world.pearls
        guard game.redeem(.amber) == 6, game.world.pearls == pearls - 2 else {
          throw Failure.market
        }
      case "guard21", "south21", "victory21":
        game.nursery = false
        var w = game.world
        for _ in 0..<2400 {
          guard !w.dead, let brood = w.shore?.brood else { throw Failure.travel }
          if stage == "guard21" && brood.guarding >= 1 { break }
          if stage == "south21" && brood.pools.count == 1 && brood.carrying && w.player.pos.y > -9 {
            break
          }
          if stage == "victory21" && brood.pools.count == 1 && brood.guarding > 2.98 { break }
          let attack = !w.attackTargets(0, charge: 0).isEmpty
          _ = w.step(Input(move: (w.shoreGuide?.direction ?? .zero).limited(1), attack: attack))
        }
        guard w.chapter == .exodus else { throw Failure.travel }
        game.world = w
        game.start(fresh: false)
      case "dye21":
        game.screen = .menu
        game.nursery = true
        game.wear(.sunrise)
        game.nursery = false
      default: throw Failure.travel
      }
    }

    static func verify(_ stage: String, _ game: Game) throws -> String {
      let w = game.world
      guard let land = w.shore, !w.dead, let restored = try Archive.restore(Archive.pack(w)),
        restored.shore?.clutch == land.clutch, restored.pearls == w.pearls
      else { throw Failure.restore }
      let brood = land.brood
      switch stage {
      case "log21":
        guard game.screen == .pause, game.journalPage == .missions else { throw Failure.journal }
      case "market21":
        guard game.nursery, w.trials?.spent == World.dosePrice else { throw Failure.market }
      case "victory21":
        guard w.chapter == .victory, game.screen == .pause,
          game.collection.colors.contains(.sunrise), Game().world.chapter == .victory
        else { throw Failure.finish }
      case "dye21":
        guard game.collection.equipped == .sunrise, game.sceneForCheck?.dye == .sunrise
        else { throw Failure.rendering }
      default:
        guard game.sceneForCheck?.shoreStage.active == true, brood.carrying,
          stage != "guard21" || brood.guarding > 0,
          stage != "south21" || brood.pools.count == 1
        else { throw Failure.rendering }
      }
      return
        "tick=\(w.tick) chapter=\(w.chapter.rawValue) pearls=\(w.pearls) pools=\(brood.pools) moisture=\(brood.moisture) guard=\(brood.guarding)"
    }
  }
#endif
