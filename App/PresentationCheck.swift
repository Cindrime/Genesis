#if DEBUG && targetEnvironment(simulator)
  import UIKit

  @MainActor enum PresentationCheck {
    static let open = ["setup", "bud"]
    static let revisit = [
      "restored", "growing", "mature", "journal08", "origin08", "first08", "middle08",
      "apex08", "crest08", "viewfinder", "exported", "lab08", "compass", "replenish",
    ]
    static let marks = ["origin08": 0, "first08": 1, "middle08": 5, "apex08": 9, "crest08": 16]
    static let folder = URL.documentsDirectory
    enum Failure: Error { case archive, photo, projection, frozen, guide, harvest }

    static func verify(_ stage: String, _ game: Game) throws {
      let w = game.world
      if stage == "journal08" {
        guard game.screen == .pause, w.imprint == .fin else { throw Failure.frozen }
        try Archive.pack(w).write(to: folder.appending(path: "adult.json"))
        try Data(UIApplication.shared.preferredContentSizeCategory.rawValue.utf8)
          .write(to: folder.appending(path: "category.txt"))
      }
      if let mark = marks[stage] {
        guard game.screen == .lineage, game.generation == mark,
          let ancestor = game.illustration, ancestor.player.dna.total == mark,
          ancestor.history == Array(w.history.prefix(mark))
        else { throw Failure.projection }
      }
      if stage == "viewfinder" || stage == "exported" {
        guard game.screen == .photo, game.illustration == nil else { throw Failure.photo }
        if stage == "exported" {
          guard let url = game.exposure, let image = UIImage(contentsOfFile: url.path),
            image.size.width > image.size.height, image.size.width >= 900
          else { throw Failure.photo }
          try Data(contentsOf: url).write(to: folder.appending(path: "photograph.jpg"))
        }
      }
      if stage == "lab08" {
        guard game.screen == .genes, game.illustration == nil else { throw Failure.projection }
      }
      if marks[stage] != nil || ["journal08", "viewfinder", "exported", "lab08"].contains(stage) {
        let start = try Data(contentsOf: folder.appending(path: "adult.json"))
        guard try Archive.pack(w) == start, let loaded = Game().savedWorldForCheck,
          try Archive.pack(loaded) == start
        else { throw Failure.frozen }
      }
      if stage == "compass" {
        try Data(UIApplication.shared.preferredContentSizeCategory.rawValue.utf8)
          .write(to: folder.appending(path: "category.txt"))
        guard game.screen == .swim, w.tick == 6574, w.player.energy == 0,
          game.guidance, w.seedGuide != nil
        else { throw Failure.guide }
      }
      if stage == "replenish" {
        let initial = try fixture()
        try Archive.pack(w).write(to: folder.appending(path: "harvest.json"))
        guard !w.dead, w.mass > initial.mass, w.player.energy > 0 else { throw Failure.harvest }
      }
    }

    static func fixture() throws -> World {
      let data = try Data(contentsOf: folder.appending(path: "ascent-2033.json"))
      guard let w = Archive.restore(data) else { throw Failure.archive }
      return w
    }

    static func advance(_ stage: String, _ game: Game) throws {
      switch stage {
      case "mature": game.pause()
      case "journal08":
        game.gallery()
        game.generation = 0
      case "origin08": game.generation = 1
      case "first08": game.generation = 5
      case "middle08": game.generation = 9
      case "apex08": game.generation = 16
      case "crest08":
        game.screen = .pause
        game.photo()
        game.framePhoto(.profile)
      case "viewfinder": game.capture()
      case "exported":
        game.screen = .pause
        game.lab()
      case "lab08", "guideSetup":
        game.world = try fixture()
        game.start(fresh: false)
      default: break
      }
    }
  }

  extension Game {
    fileprivate var savedWorldForCheck: World? { saved ? world : nil }
  }
#endif
