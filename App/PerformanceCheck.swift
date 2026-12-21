#if DEBUG && targetEnvironment(simulator)
  import Foundation
  import RealityKit

  /// Inspect actual RealityKit entities while revisiting the same archive with both preferences.
  /// The artificial pauses permit screenshots. Display timings from this path are not benchmarks.
  @MainActor enum PerformanceCheck {
    static let stages = [
      "perfSetup", "perfHigh", "perfLow", "perfGallery", "perfPhoto", "perfBack", "perfRise",
      "perfReport",
    ]
    static let frozen = ["perfHigh", "perfLow", "perfBack"]

    enum Failure: Error { case scene, population, archive, gallery, profile, intervals, returnTrip }

    static func verify(_ stage: String, _ game: Game) throws {
      guard stage != "perfSetup" else { return }
      guard let view = game.sceneForCheck else { throw Failure.scene }
      let w = game.world
      let hero = w.player
      let low = ["perfLow", "perfGallery", "perfPhoto"].contains(stage)
      guard game.effectiveHigh != low, view.skins[0]?.detailed == true else { throw Failure.profile }
      let active = view.skins.filter { $0.value.model.isEnabled }
      let directory = URL.documentsDirectory
      if frozen.contains(stage) || stage == "perfPhoto" || stage == "perfGallery" {
        guard try Archive.pack(w) == Archive.pack(PresentationCheck.fixture()) else {
          throw Failure.archive
        }
        if stage == "perfGallery" {
          guard game.screen == .lineage, game.generation == 1, view.skins.count == 1,
            view.skins[0]?.dna.total == 1
          else { throw Failure.gallery }
        } else {
          let sight = w.ocean.sight(for: hero.dna)
          let visible = w.animals.indices.filter { (w.animals[$0].pos - hero.pos).length <= sight + 0.7 }
          guard active.count > 1, Set(active.keys) == Set(visible),
            active.allSatisfy({ w.animals[$0.key].dna == $0.value.dna }),
            active[3]?.detailed == !low
          else { throw Failure.population }
          if stage == "perfPhoto", game.screen != .photo { throw Failure.scene }
        }
      }
      if stage == "perfRise" {
        guard !w.dead, hero.energy > 0, w.mass == 23, (6754...6758).contains(w.tick) else {
          throw Failure.returnTrip
        }
        try Archive.pack(w).write(to: directory.appending(path: "rise.json"))
      }
      if stage == "perfReport" {
        guard game.screen == .pause, game.journalPage == .settings,
          game.cadence.fast.count > 0, game.cadence.eco.count > 0
        else { throw Failure.intervals }
        try Data(game.cadence.report.utf8).write(to: directory.appending(path: "intervals.txt"))
      }
      let detail = active.values.filter { $0.detailed }.count
      let vertices = active.values.reduce(0) { $0 + $1.surface.vertices.count }
      let row = [w.tick, low ? 30 : 60, view.skins.count, active.count, detail, vertices]
        .map(String.init).joined(separator: ",")
      try Data(row.utf8).write(to: directory.appending(path: stage + ".csv"))
    }

    static func advance(_ stage: String, _ game: Game) throws {
      switch stage {
      case "perfSetup":
        game.high = true
        game.world = try PresentationCheck.fixture()
        game.start(fresh: false)
      case "perfHigh": game.high = false
      case "perfLow":
        game.pause()
        game.gallery()
        game.generation = 1
      case "perfGallery":
        game.trimHidden()
        game.photo()
        game.framePhoto(.profile)
      case "perfPhoto":
        game.high = true
        game.start(fresh: false)
      case "perfRise":
        game.pause()
        game.journalPage = .settings
      default: break
      }
    }
  }
#endif
