#if GENESIS_REFERENCE && targetEnvironment(simulator)
  import SwiftUI
  import UIKit

  /// Explicit compatibility build for virtual Macs that crash in ARView.init.
  /// Only the presentation changes. The display link, controls, saves, sound
  /// and simulation are those of the iOS app. No prerecorded frames.
  struct ReferenceView: UIViewRepresentable {
    let game: Game
    func makeCoordinator() -> Game { game }
    func makeUIView(context: Context) -> UIImageView {
      let image = UIImageView()
      image.contentMode = .scaleAspectFill
      image.clipsToBounds = true
      game.connectReference(image)
      return image
    }
    func updateUIView(_ uiView: UIImageView, context: Context) {}
    static func dismantleUIView(_ uiView: UIImageView, coordinator: Game) {
      coordinator.disconnectReference(uiView)
    }
  }

  @MainActor final class ReferenceOutput {
    weak var view: UIImageView?
    let scene = ReferenceScene(640, 296)
    private(set) var time: Float = 0
    var poseTime: Float?
    private(set) var familyCount = 0
    private var wasLand = false
    private(set) var hasBody = false
    private(set) var land = false

    func draw(_ world: World, _ game: Game, dt: Float) -> Bool {
      guard let view else { return false }
      if world.onLand != wasLand || world.clock < scene.lastClock {
        scene.reset()
        wasLand = world.onLand
      }
      if game.screen == .photo {
        if let poseTime { time = poseTime }
      } else { time += dt }
      let hero = world.player
      var shot = Shot(world.onLand ? 9.8 : 8.6, world.onLand ? 0.79 : 1.03, 0)
      if !world.onLand, world.ocean.giant != nil { shot.distance = 12.6 }
      switch game.screen {
      case .menu, .genes, .lineage:
        shot = Shot(4.5 * hero.size, 0.82, game.orbit + time * 0.18)
        shot.shift = [game.screen == .menu ? 0.205 : -0.15, -0.02]
        shot.isolate = true
      case .molt:
        shot = Shot(5.3 * hero.size, 0.8, 0.4 * sin(time))
        shot.isolate = true
      case .photo:
        shot = Shot(7.5 / max(0.5, game.magnification), game.photoRig.elevation, game.orbit)
        shot.shift.x = game.photoRig.placement.horizontal
      default:
        if world.onLand, let shore = world.shore {
          let rise = smooth(0, 3.8, shore.elapsed)
          shot.pitch = 0.13 + rise * 0.66
          shot.shift = [0, 0.12 * (1 - rise)]
        }
      }
      scene.aurora = game.store.glow
      if game.screen == .family {
        familyCount = scene.renderFamily(
          world, depth: game.familyDepth, selected: game.eggIndex, orbit: game.orbit, time: time)
      } else {
        if familyCount > 0 { scene.reset() }
        familyCount = 0
        scene.render(world, shot, time)
      }
      let frame = scene.image
      guard let pixels = CGDataProvider(data: Data(frame.output) as CFData),
        let image = CGImage(
          width: frame.w, height: frame.h, bitsPerComponent: 8, bitsPerPixel: 24,
          bytesPerRow: frame.w * 3, space: CGColorSpaceCreateDeviceRGB(),
          bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.none.rawValue), provider: pixels,
          decode: nil, shouldInterpolate: true, intent: .defaultIntent)
      else { return false }
      view.image = UIImage(cgImage: image)
      hasBody = game.screen == .family ? familyCount > 0 : scene.bodies[0]?.vertices.isEmpty == false
      land = world.onLand
      return hasBody
    }
  }
#endif
