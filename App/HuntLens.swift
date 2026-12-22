import Foundation
import RealityKit

extension OceanRenderer {
  /// Keep the planes and the small staging array warm across encounters.
  func showHunt(_ world: World, active: Bool) throws {
    if active { world.huntSignals(into: &huntMarks) }
    else { huntMarks.removeAll(keepingCapacity: true) }
    for i in huntMarks.indices {
      let mark = huntMarks[i]
      if i == huntPlanes.count {
        let plane = ModelEntity(
          mesh: .generatePlane(width: 2.2, depth: 2.2),
          materials: [try paint("huntLens", .zero)])
        root.addChild(plane)
        huntPlanes.append(plane)
      }
      let plane = huntPlanes[i]
      plane.position = [mark.center.x, (world.onLand ? 0.35 : -0.024) - 0.002 * Float(i), mark.center.y]
      plane.scale = V3(repeating: mark.radius)
      plane.isEnabled = true
      tint(plane, mark.ink)
    }
    for i in huntMarks.count..<huntPlanes.count { huntPlanes[i].isEnabled = false }
  }
}
