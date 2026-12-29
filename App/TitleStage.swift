import Foundation
import RealityKit
import UIKit

@MainActor final class TitleStage {
  private var veil: ModelEntity?
  private var glints: Plume?
  private(set) var phase: Float = 0
  var visible: Bool { veil?.isEnabled == true }

  func retire() {
    veil?.removeFromParent()
    glints?.model.removeFromParent()
    glints = nil
    veil = nil
    phase = 0
  }

  func draw(_ ocean: OceanRenderer, _ world: World, _ dt: Float, _ batch: PoseBatch, high: Bool) throws {
    let hero = world.player
    let base = world.imprint?.pigment ?? world.history.first?.pigment ?? ocean.colors[0]
    let pigment = ocean.dye?.color ?? base
    let reduced = UIAccessibility.isReduceMotionEnabled
    if !reduced { phase += max(0, dt) }
    if veil == nil {
      let node = try ocean.sculpture(TitleGarden.rosette(), "titleFilament", "petalDrift", SIMD4(pigment, phase))
      ocean.root.addChild(node)
      veil = node
      let plume = try Plume(92, material: ocean.paint("halo", SIMD4(pigment, 0)))
      ocean.root.addChild(plume.model)
      glints = plume
    }
    guard let veil, let glints else { return }
    let size = hero.size * (world.imprint == nil ? 1 : 1.24)
    let offset = V3(hero.pos.x, -0.66 * size, hero.pos.y - 0.30 * size)
    veil.position = offset
    veil.scale = V3(repeating: size)
    veil.orientation = simd_quatf(angle: 0.056 * phase, axis: [0, 1, 0])
    ocean.tint(veil, SIMD4(pigment, phase))
    for k in 0..<(high ? 89 : 43) {
      let n = Float(k)
      let span = phase * 0.074 + n * 0.134
      let progress = span - floor(span)
      let a = 2.399963 * n + 0.52 * progress + 0.041 * phase
      let r = 1.38 + progress * 2.65
      let lift = progress * 0.73 + 0.24 * sin(phase + n)
      let point = offset + size * V3(r * cos(a), lift, r * sin(a))
      glints.add(point, size * (0.053 + 0.032 * sin(phase + n)) * sin(progress * .pi))
    }
    glints.submit(batch)
  }
}
