import RealityKit

/// A submerged rosette records the native colony's changing state even
/// when no resident is swimming through the player's field of view.
@MainActor
final class ProvinceStage {
  private var beds: [Province: ModelEntity] = [:]
  private(set) var phases: [Province: ProvinceLedger.Phase] = [:]

  func displayed(_ zone: Province) -> ProvinceLedger.Phase? {
    beds[zone]?.isEnabled == true ? phases[zone] : nil
  }

  func draw(_ renderer: OceanRenderer, in world: World) throws {
    for zone in Province.allCases {
      guard let entry = world.regions?[zone],
        (zone.center - world.player.pos).length <= renderer.zoom * 1.8 + Province.radius
      else {
        beds[zone]?.isEnabled = false
        continue
      }
      let ink = SIMD4<Float>(zone.pigment, Float(entry.phase.rawValue))
      if beds[zone] == nil {
        let d = Province.radius * 2
        let plane = MeshResource.generatePlane(width: d, depth: d)
        let node = ModelEntity(mesh: plane, materials: [try renderer.paint("nurseryRosette", ink)])
        renderer.habitat.addChild(node)
        node.position = [zone.center.x, -0.83, zone.center.y]
        beds[zone] = node
        phases[zone] = entry.phase
      }
      guard let bed = beds[zone] else { continue }
      if phases[zone] != entry.phase {
        renderer.tint(bed, ink)
        phases[zone] = entry.phase
      }
      bed.isEnabled = true
    }
  }
}
