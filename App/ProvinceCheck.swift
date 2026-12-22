#if DEBUG && targetEnvironment(simulator)
  import Foundation
  import RealityKit

  @MainActor enum ProvinceCheck: ChapterCheck {
    static let stages = ["amberGarden", "blanched", "lastPulse", "extinctionLedger"]
    enum Failure: Error { case scene, population, attack, archive, journal }

    static func prepare(_ stage: String, _ game: Game) throws {
      if stage == "extinctionLedger" {
        guard let resumed = try Archive.restore(Archive.pack(game.world)) else { throw Failure.archive }
        game.world = resumed
        game.pause()
        game.journalPage = .provinces
        return
      }
      var w = World(seed: 1291)
      w.surveyCoast()
      w.updateEcology(0)
      let zone = Province.amber
      let ids = w.animals.indices.filter { w.animals[$0].province == zone }
      guard ids.count == 2 else { throw Failure.population }
      w.animals[0].pos = zone.center + V(0, 0.79)
      w.animals[0].energy = 56
      w.mass = 10
      guard w.evolve(.volt) else { throw Failure.attack }
      w.animals[0].play(.idle, 0.25)
      // Advance the actual nutrient field independently of animal steering.
      let end = stage == "amberGarden" ? 280 : 493
      for i in 1...end {
        w.tick = i * 6
        w.clock = Float(i) / 10
        w.tendCoast(0.1)
      }
      if stage == "lastPulse" {
        w.animals[ids[0]].pos = zone.center + V(-0.49, 0)
        w.animals[ids[1]].pos = zone.center + V(0.49, 0)
        w.attack(0)
        guard ids.allSatisfy({ w.animals[$0].hp <= 0 }) else { throw Failure.attack }
      }
      guard let run = try Archive.restore(Archive.pack(w)) else { throw Failure.archive }
      game.world = run
      game.start(fresh: false)
      game.high = stage != "blanched"
      #if !GENESIS_REFERENCE
        game.sceneForCheck?.lastScreen = nil
      #endif
    }

    static func verify(_ stage: String, _ game: Game) throws -> String {
      let w = game.world
      guard let ledger = w.regions, ledger.valid(in: w), ledger.inside == .amber else { throw Failure.population }
      let local = ledger[.amber]
      if stage == "extinctionLedger" {
        guard game.screen == .pause, game.journalPage == .provinces,
          local.phase == .extinct, local.losses == 2, local.lastCause == .attack(.genesis)
        else { throw Failure.journal }
      } else {
        #if GENESIS_REFERENCE
          let r = game.reference.scene
          let center = r.image.lens.screen(v3(Province.amber.center, -0.83))
          guard game.reference.hasBody, !game.reference.land, r.lastClock == w.clock,
            center.z > 0, center.x >= 0, center.x < Float(r.image.w),
            center.y >= 0, center.y < Float(r.image.h) else { throw Failure.scene }
        #else
          guard let r = game.sceneForCheck, r.skins[0]?.model.isEnabled == true,
            r.provinceStage.displayed(.amber) == local.phase else { throw Failure.scene }
        #endif
        if stage == "lastPulse" {
          guard local.phase == .extinct, local.residents == 0, w.kills >= 2 else { throw Failure.attack }
        } else {
          guard local.phase == (stage == "amberGarden" ? .bloom : .bleached), local.residents == 2
          else { throw Failure.population }
          for i in w.animals.indices where w.animals[i].province == .amber {
            #if GENESIS_REFERENCE
              guard r.bodies[i]?.vertices.isEmpty == false, r.genes[i] == w.animals[i].dna
              else { throw Failure.scene }
            #else
              guard r.skins[i]?.province == .amber, r.skins[i]?.model.isEnabled == true else { throw Failure.scene }
            #endif
          }
        }
      }
      return "zone=amber phase=\(local.phase) reserve=\(local.reserve) residents=\(local.residents) losses=\(local.losses) kills=\(w.kills) energy=\(w.player.energy)"
    }
  }
#endif
