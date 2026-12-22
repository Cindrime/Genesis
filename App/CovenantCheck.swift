#if DEBUG && targetEnvironment(simulator)
  import Foundation
  import RealityKit

  @MainActor enum CovenantCheck: ChapterCheck {
    static let stages = [
      "sporeBond", "fireGills", "hollowFangs", "redDisc", "safeEye", "goldenGift", "fourGrafts",
    ]
    enum Failure: Error { case archive, controller, model, gland, ring, graft, camera }

    /// The starting depth and encounter are isolated fixtures. Once in the
    /// scene, move and attack carry the entire challenge through World.step.
    static func pilot(_ kind: Titan, until opened: Int, delay: Int = 0) throws -> World {
      var w = World(seed: 171)
      w.animals = [w.player]
      w.animals[0].dna.ranks = [1, 2, 1, 2, 0, 1, 1, 1]
      w.food = []
      w.animals[0].pos = [-10, 2]
      let depth: Float = [85, 49, 126, 171][kind.rawValue]
      var sea = Abyss()
      sea.depth = depth
      sea.deepest = depth
      sea.recordEncounter(kind)
      sea.giant = Colossus(kind: kind, center: w.player.pos, yaw: 0.08, age: 0.4)
      w.abyss = sea
      var remaining = delay
      for _ in 0..<1500 {
        guard let g = w.ocean.giant, !w.dead else { break }
        if g.rite.opened == opened {
          if remaining <= 0 { return w }
          remaining -= 1
        }
        let d = (g.target ?? w.player.pos) - w.player.pos
        let hit = kind.hostile && d.length <= w.player.physicalRange(0) && g.rite.remaining == 0
        let course = hit ? d.unit : (d + (g.forecast(0.19) - g.pos)).limited(1)
        _ = w.step(Input(move: course, attack: hit))
      }
      throw Failure.controller
    }

    static func prepare(_ stage: String, _ game: Game) throws {
      var w: World
      switch stage {
      case "sporeBond": w = try pilot(.mother, until: 1, delay: 14)
      case "fireGills": w = try pilot(.leviathan, until: 1, delay: 24)
      case "hollowFangs": w = try pilot(.devourer, until: 1, delay: 31)
      case "redDisc": w = try pilot(.ancient, until: 1, delay: 15)
      case "safeEye": w = try pilot(.ancient, until: 2, delay: 32)
      case "goldenGift": w = try pilot(.ancient, until: 3, delay: 63)
      case "fourGrafts":
        w = try pilot(.ancient, until: 3)
        for kind in Titan.allCases where kind != .ancient {
          let run = try pilot(kind, until: 3)
          guard run.trophies == [kind] else { throw Failure.graft }
          w.abyss?.award(kind)
        }
        for _ in 0..<153 { _ = w.step(Input()) }
      default: throw Failure.controller
      }
      let data = try Archive.pack(w)
      guard let run = Archive.restore(data), try Archive.pack(run) == data else { throw Failure.archive }
      game.world = run
      game.start(fresh: false)
      #if !GENESIS_REFERENCE
        game.sceneForCheck?.lastScreen = nil
      #endif
      game.high = stage != "hollowFangs"
      if stage == "fourGrafts" {
        game.photo()
        game.photoGuides = false
        game.photoVitals = false
        game.magnification = 1.28
        game.orbit = -0.44
      }
    }

    static func verify(_ stage: String, _ game: Game) throws -> String {
      let w = game.world
      guard !w.dead else { throw Failure.model }
      #if GENESIS_REFERENCE
        let scene = game.reference.scene
        guard game.reference.hasBody, !game.reference.land, scene.lastClock == w.clock
        else { throw Failure.model }
        for kind in w.trophies {
          guard !scene.grafts[kind.rawValue].indices.isEmpty else { throw Failure.graft }
        }
      #else
        guard let scene = game.sceneForCheck, let parent = scene.skins[0]?.model
        else { throw Failure.model }
        let rig = scene.regalia
        for kind in w.trophies where !rig.attached(kind, to: parent) { throw Failure.graft }
      #endif
      if stage == "fourGrafts" {
        guard w.trophies.count == 4, w.ocean.giant == nil, game.screen == .photo
        else { throw Failure.camera }
        #if GENESIS_REFERENCE
          guard abs(scene.image.lens.distance - 7.5 / game.magnification) < 0.001
          else { throw Failure.camera }
        #else
          guard scene.displayedTitan == nil, rig.position == nil, rig.marker == nil
          else { throw Failure.camera }
        #endif
        return "grafts=4 photo=true titanRetired=true"
      }
      guard game.screen == .swim, let g = w.ocean.giant else { throw Failure.model }
      #if GENESIS_REFERENCE
        guard !scene.giants[g.kind.rawValue].indices.isEmpty else { throw Failure.model }
        if let q = g.target {
          let p = scene.image.lens.screen(v3(q, -0.03))
          let rim = 0.8 * scene.image.lens.focal * p.z
          guard !scene.nerve.indices.isEmpty, p.z > 0, p.x > rim, p.x + rim < Float(scene.image.w),
            p.y > rim, p.y + rim < Float(scene.image.h) else { throw Failure.gland }
        }
        if let marker = g.rite.response {
          guard scene.image.lens.screen(v3(marker)).z > 0, g.rite.outer > g.rite.inner
          else { throw Failure.ring }
        }
      #else
        guard scene.displayedTitan == g.kind, scene.titans[g.kind]?.isEnabled == true
        else { throw Failure.model }
        if let q = g.target {
          guard let p = rig.position, (p - q).length < 0.001 else { throw Failure.gland }
        } else if rig.position != nil { throw Failure.gland }
        guard rig.marker == g.rite.response else { throw Failure.ring }
      #endif
      if stage == "goldenGift" {
        guard g.released, w.trophies == [.ancient] else { throw Failure.graft }
        #if !GENESIS_REFERENCE
          guard !scene.threat.isEnabled else { throw Failure.graft }
        #endif
      } else if g.kind.hostile {
        guard g.rite.response != nil, (g.rite.inner > 0) == (stage == "safeEye") else { throw Failure.ring }
      }
      return "kind=\(g.kind) opened=\(g.rite.opened) inner=\(g.rite.inner) hp=\(w.player.hp) grafts=\(w.trophies.count) tick=\(w.tick)"
    }
  }
#endif
