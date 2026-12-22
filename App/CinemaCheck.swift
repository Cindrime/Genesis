#if DEBUG && targetEnvironment(simulator)
  import RealityKit
  import UIKit

  @MainActor enum CinemaCheck: ChapterCheck {
    static let stages = [
      "titleReef", "turnSpecimen", "leftThird", "lowAngle", "exposure19",
      "amberProof", "focusProof", "silverPrint", "clearLens",
    ] + HydrophoneCheck.stages
    enum Failure: Error { case scene, playback, lens, aperture, source, copy, pixels, drift }
    private static let record = URL.documentsDirectory.appending(path: "cinema-frozen.json")
    private static var firstPhase: Float = 0

    static func settled(_ stage: String, _ game: Game, _ elapsed: Float) -> Bool {
      if HydrophoneCheck.stages.contains(stage) { return elapsed >= 1.65 }
      if elapsed > 9 { return true }
      switch stage {
      case "exposure19": return game.exposure != nil && elapsed > 0.6
      case "amberProof", "focusProof", "silverPrint":
        return game.plate?.busy == false && elapsed > 0.9
      default: return elapsed >= 1.40
      }
    }

    static func prepare(_ stage: String, _ game: Game) throws {
      if HydrophoneCheck.stages.contains(stage) { return try HydrophoneCheck.prepare(stage, game) }
      switch stage {
      case "titleReef":
        game.start(fresh: true)
        var w = World(seed: 719)
        w.animals = [w.player, Animal(.grazer, [2.4, -1.6]), Animal(.dart, [-2.5, 1.6])]
        w.food = [[2.3, 0.8], [-0.9, -1.7], [-2.4, -1.9], [0.7, 2.4]]
        w.mass = 700
        w.kills = 7
        for g: Gene in [.fin, .volt, .tendril, .repair, .fin, .veil, .antenna, .shell, .thorn] {
          guard w.evolve(g, fins: .sail) else { throw Failure.scene }
        }
        w.animals[0].play(.idle, 0.1)
        game.world = w
        game.start(fresh: false)
        game.pause()
        game.screen = .menu
        try Archive.pack(w).write(to: record)
      case "turnSpecimen":
        game.orbit = 1.14
      case "leftThird":
        game.start(fresh: false)
        game.photo()
        game.framePhoto(.profile)
        game.photoRig.shift()
        game.photoRig.raise(to: 1.12)
      case "lowAngle":
        game.photoRig.shift()
        game.photoRig.raise(to: 0.42)
        game.orbit = 2.35
        game.magnification = 1.20
        game.photoGuides = false
      case "exposure19":
        game.capture()
      case "amberProof":
        game.develop()
        game.plate?.recipe.tone = .amber
        game.plate?.recipe.ev = 0.36
      case "focusProof":
        guard let plate = game.plate else { throw Failure.source }
        var recipe = FilmRecipe(tone: .silver, ev: 0.72, softness: 0.86)
        recipe.focus([Float(2) / 3, 0.5])
        plate.recipe = recipe
      case "silverPrint":
        game.plate?.printImage()
      case "clearLens":
        game.closePlate()
        game.resetPhoto()
      default: throw Failure.scene
      }
    }

    private static func samples(_ image: CGImage) throws -> [UInt8] {
      var rgba = [UInt8](repeating: 0, count: 48 * 24 * 4)
      let ok = rgba.withUnsafeMutableBytes { pixels in
        guard let canvas = CGContext(
          data: pixels.baseAddress, width: 48, height: 24, bitsPerComponent: 8, bytesPerRow: 48 * 4,
          space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { return false }
        canvas.interpolationQuality = .high
        canvas.draw(image, in: CGRect(x: 0, y: 0, width: 48, height: 24))
        return true
      }
      guard ok else { throw Failure.pixels }
      return rgba
    }

    static func verify(_ stage: String, _ game: Game) throws -> String {
      if HydrophoneCheck.stages.contains(stage) { return try HydrophoneCheck.verify(stage, game) }
      #if GENESIS_REFERENCE
      guard let body = game.reference.scene.bodies[0],
        try Archive.pack(game.world) == Data(contentsOf: record)
      else { throw Failure.drift }
      if stage == "titleReef" || stage == "turnSpecimen" {
        guard game.screen == .menu, game.saved else { throw Failure.scene }
        if stage == "titleReef" { firstPhase = game.reference.time }
        else if game.orbit != 1.14 || game.reference.time <= firstPhase { throw Failure.playback }
        return "menuTime=\(game.reference.time) orbit=\(game.orbit) vertices=\(body.vertices.count)"
      }
      guard game.screen == .photo else { throw Failure.scene }
      let minWidth = 640
      #else
      let minWidth = 900
      guard let scene = game.sceneForCheck, let hero = scene.skins[0], hero.model.isEnabled,
        try Archive.pack(game.world) == Data(contentsOf: record)
      else { throw Failure.drift }
      if stage == "titleReef" || stage == "turnSpecimen" {
        guard game.screen == .menu, scene.titleStage.visible, game.saved else { throw Failure.scene }
        if stage == "titleReef" { firstPhase = scene.titleStage.phase }
        else {
          guard game.orbit == 1.14, UIAccessibility.isReduceMotionEnabled || scene.titleStage.phase > firstPhase
          else { throw Failure.playback }
        }
        return "menuPhase=\(scene.titleStage.phase) orbit=\(game.orbit) vertices=\(hero.surface.vertices.count)"
      }
      guard game.screen == .photo, !scene.titleStage.visible else { throw Failure.scene }
      #endif
      let rig = game.photoRig
      var details = ""
      switch stage {
      case "leftThird", "lowAngle":
        guard rig.placement == (stage == "leftThird" ? .left : .right),
          game.world.player.pos == .zero
        else { throw Failure.lens }
        #if GENESIS_REFERENCE
        let lens = game.reference.scene.image.lens
        guard abs(lens.cx / 640 - 0.5 - rig.placement.horizontal) < 0.001,
          abs(asin(lens.eye.y / lens.distance) - rig.elevation) < 0.005 else { throw Failure.lens }
        #else
        guard scene.photoRig == rig else { throw Failure.lens }
        let expected = rig.offset(orbit: game.orbit, zoom: scene.zoom, aspect: scene.photoAspect)
        let difference = scene.focus - expected
        guard (difference * difference).sum() < 0.00001 else { throw Failure.lens }
        let eye = scene.camera.position - scene.focus
        let actual = atan2(eye.y, hypot(eye.x, eye.z))
        guard abs(actual - rig.elevation) < 0.005 else { throw Failure.lens }
        #endif
      case "exposure19":
        guard let source = game.exposure, let image = UIImage(contentsOfFile: source.path)?.cgImage,
          image.width > image.height, image.width >= minWidth
        else { throw Failure.source }
        details = "exposure=\(image.width)x\(image.height)"
      case "amberProof", "focusProof":
        guard let plate = game.plate, plate.image != nil, plate.issue == nil,
          plate.source == game.exposure, !plate.busy, plate.output == nil
        else { throw Failure.source }
        if stage == "amberProof" && plate.recipe.tone != .amber { throw Failure.aperture }
        if stage == "focusProof" && (plate.recipe.tone != .silver || plate.recipe.softness < 0.8) {
          throw Failure.aperture
        }
        details = "tone=\(plate.recipe.tone.rawValue) EV=\(plate.recipe.stops) blur=\(plate.recipe.softness)"
      case "silverPrint":
        guard let plate = game.plate, let url = plate.output, url != plate.source,
          let original = UIImage(contentsOfFile: plate.source.path)?.cgImage,
          let print = UIImage(contentsOfFile: url.path)?.cgImage,
          original.width == print.width, original.height == print.height
        else { throw Failure.copy }
        let source = try samples(original)
        let result = try samples(print)
        var changed = 0, chroma = 0, bright = 0
        for i in stride(from: 0, to: result.count, by: 4) {
          let r = Int(result[i]), g = Int(result[i + 1]), b = Int(result[i + 2])
          if abs(Int(source[i]) - r) + abs(Int(source[i + 1]) - g) + abs(Int(source[i + 2]) - b) > 5 {
            changed += 1
          }
          chroma += abs(r - g) + abs(g - b)
          if g > 15 { bright += 1 }
        }
        guard changed > 30, chroma < 48 * 24 * 6, bright > 25 else { throw Failure.pixels }
        try Data(contentsOf: url).write(to: URL.documentsDirectory.appending(path: "silver-print.jpg"))
        details = "print=\(print.width)x\(print.height) changed=\(changed) chroma=\(chroma) bright=\(bright)"
      case "clearLens":
        #if !GENESIS_REFERENCE
        guard scene.photoRig == PhotoRig() else { throw Failure.lens }
        #endif
        guard game.plate == nil, game.exposure != nil, game.photoRig == PhotoRig(),
          game.magnification == 1, game.orbit == 0 else { throw Failure.lens }
      default: throw Failure.scene
      }
      return "tick=\(game.world.tick) lens=\(rig.placement.name) tilt=\(rig.degrees) \(details)"
    }
  }
#endif
