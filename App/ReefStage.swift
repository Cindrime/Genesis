import Foundation
import RealityKit

/// All surfaces stay resident until a change of detail. All three openings
/// share one mesh and a single gaze-dependent cutaway parameter.
@MainActor
final class ReefStage {
  private struct Layer {
    let high: Bool
    let node: Entity
    let shelves: ModelEntity
    let caves: ModelEntity
    let outline: ModelEntity
    let ray: ModelEntity
  }
  private var layer: Layer?
  private var lastPortal: SIMD4<Float>?
  private var lastDepth: Float = -10
  #if DEBUG && targetEnvironment(simulator)
    var resident: Bool { layer?.node.parent != nil }
    var highDetail: Bool? { layer?.high }
    var pilgrimPosition: V3? { layer?.ray.position }
    var openingRay: SIMD4<Float>? { lastPortal }
  #endif

  private func build(_ renderer: OceanRenderer, sea: Abyss, high: Bool) throws -> Layer {
    let ink = SIMD4(sea.hue, sea.depth / Abyss.maximumDepth)
    let group = Entity()
    let floor = try renderer.sculpture(
      .shelves(detailed: high), "reefFace", "reefStill", ink)
    let arch = try renderer.sculpture(
      .vaults(detailed: high), "vaultSkin", "reefStill", .zero)
    let rim = try renderer.sculpture(.littoral(), "reefBoundary", "reefStill", ink)
    let kite = try renderer.sculpture(
      .pilgrim(detailed: high), "pilgrimSkin", "pilgrimStroke", ink)
    for surface in [arch, rim] {
      if var material = surface.model?.materials.first as? CustomMaterial {
        material.blending = .transparent(opacity: 1.0)
        surface.model?.materials = [material]
      }
    }
    group.addChild(floor)
    group.addChild(kite)
    group.addChild(arch)
    group.addChild(rim)
    return Layer(high: high, node: group, shelves: floor, caves: arch, outline: rim, ray: kite)
  }

  func draw(_ renderer: OceanRenderer, world: World, high: Bool) throws {
    let active = renderer.habitat.isEnabled
    // Keep the original quiet backdrop for the lab, the menu and the molt.
    if renderer.oceanFloor.isEnabled == active { renderer.oceanFloor.isEnabled = !active }
    guard active else { return }
    let sea = world.ocean
    if layer?.high != high {
      let next = try build(renderer, sea: sea, high: high)
      renderer.habitat.addChild(next.node)
      layer?.node.removeFromParent()
      layer = next
      lastDepth = sea.depth
      lastPortal = nil
    }
    guard let layer else { return }
    if abs(lastDepth - sea.depth) >= 0.45 || (sea.depth == 0 && lastDepth != 0) {
      let ink = SIMD4(sea.hue, sea.depth / Abyss.maximumDepth)
      renderer.tint(layer.shelves, ink)
      renderer.tint(layer.outline, ink)
      renderer.tint(layer.ray, ink)
      lastDepth = sea.depth
    }
    let flight = Trench.ray(at: world.clock)
    let visible = simd_distance(flight.position, renderer.focus) < 14 + renderer.zoom * 1.75
    if layer.ray.isEnabled != visible { layer.ray.isEnabled = visible }
    if visible {
      layer.ray.position = flight.position
      layer.ray.orientation = simd_quatf(angle: flight.yaw, axis: [0, 1, 0])
    }
    let portal = Trench.portal(hero: world.player.pos, camera: renderer.camera.position)
    if lastPortal.map({ simd_distance($0, portal) > 0.025 }) ?? true {
      renderer.tint(layer.caves, portal)
      lastPortal = portal
    }
  }
}
