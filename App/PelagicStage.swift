import Foundation
import RealityKit

/// Lighting and travelling events sit inside the normal gameplay habitat.
/// Positions and density use the game clock. Pausing never moves the storm
/// relative to the swimmer. Only shader glints continue in camera mode.
@MainActor
final class PelagicStage {
  private var column: ModelEntity?
  private var polish: SIMD4<Float>?
  private var largeSchool: ModelEntity?
  private var smallSchool: ModelEntity?
  private var cyclone: ModelEntity?
  private var plankton: Plume?
  private var lastPower: Float?
  private var lastGarden: ObjectIdentifier?
  private var currents: [Int: Int] = [:]
  private var paints: [Int: CustomMaterial] = [:]

  func draw(in renderer: OceanRenderer, world: World, high: Bool, batch: PoseBatch) throws {
    let water = world.pelagic
    let player = world.player
    let light = player.dna[.volt] * 0.21 + player.dna[.antenna] * 0.1
    let properties = SIMD4<Float>((water.depth * 0.5).rounded() * 2, light, high ? 1 : 0, 0)
    if column == nil {
      let node = ModelEntity(mesh: .generatePlane(width: 116, depth: 116),
                             materials: [try renderer.paint("pelagicScatter", properties)])
      column = node
      polish = properties
      renderer.habitat.addChild(node)
    }
    if let column {
      column.position = [player.pos.x, -1.08, player.pos.y]
      if properties != polish {
        renderer.tint(column, properties)
        polish = properties
      }
    }
    // A single mesh for the entire school. Keep both tessellations for
    // switching energy profile mid-transit, releasing neither mid-frame.
    let migration = water.schoolPower > 0 && (water.school - player.pos).length < renderer.zoom * 2 + 5
    if migration && (high ? largeSchool : smallSchool) == nil {
      let body = try renderer.sculpture(Seascape.lanterns(detailed: high), "larvalGlow",
                                        "larvalStroke", .zero)
      renderer.habitat.addChild(body)
      if high { largeSchool = body } else { smallSchool = body }
    }
    largeSchool?.isEnabled = migration && high
    smallSchool?.isEnabled = migration && !high
    if migration, let school = high ? largeSchool : smallSchool {
      school.position = [water.school.x, -0.55, water.school.y]
      school.orientation = simd_quatf(angle: -atan2(water.heading.y, water.heading.x), axis: [0,1,0])
      school.scale = V3(repeating: 0.82 + 0.18 * water.schoolPower)
    }
    if let zone = renderer.activeZone, let garden = renderer.gardens[zone] {
      sway(garden, field: water, renderer: renderer, zone: zone, high: high)
    }
    let storm = water.stormPower > 0 && (water.eye - player.pos).length < renderer.zoom * 2 + 8
    if !storm {
      cyclone?.isEnabled = false
      plankton?.model.isEnabled = false
      return
    }
    let diameter = PelagicWeather.outerRadius * 2
    let power = (water.stormPower * 12).rounded() / 12
    let propertiesStorm = SIMD4<Float>(diameter, PelagicWeather.eyeRadius, water.stormPower, power)
    if cyclone == nil {
      let disc = ModelEntity(mesh: .generatePlane(width: diameter, depth: diameter),
                             materials: [try renderer.paint("sporeVortex", propertiesStorm)])
      renderer.habitat.addChild(disc)
      cyclone = disc
      lastPower = power
    }
    if let cyclone {
      cyclone.isEnabled = true
      cyclone.position = [water.eye.x, -0.41, water.eye.y]
      if lastPower != power {
        renderer.tint(cyclone, propertiesStorm)
        lastPower = power
      }
    }
    if plankton == nil {
      let spores = try Plume(144, material: renderer.paint("sporeLens", .zero))
      renderer.habitat.addChild(spores.model)
      plankton = spores
    }
    if let plankton {
      let phase = water.clock.truncatingRemainder(dividingBy: 72)
      for i in 0..<(high ? 144 : 52) {
        let n = Float(i)
        let radius = 3.96 + 1.83 * sin(n * 2.384 + phase * 0.3)
        let angle = n * 2.399963 + phase * (1.42 / radius)
        let point = water.eye + V(cos(angle), sin(angle)) * radius
        let lift = 0.42 * sin(phase * 2.1 + n)
        let size = water.stormPower * (0.157 + 0.083 * cos(n * 5 + phase * 1.7))
        plankton.add([point.x, lift, point.y], size)
      }
      plankton.submit(batch)
    }
  }

  /// Quantize the local current to 1/7 unit. Reuse an existing material for
  /// neighboring colonies in similar streams, alternating updates at ~10 Hz.
  private func sway(_ garden: Entity, field: PelagicWeather, renderer: OceanRenderer,
                    zone: Biome, high: Bool) {
    let fresh = lastGarden != ObjectIdentifier(garden)
    if fresh {
      lastGarden = ObjectIdentifier(garden)
      currents.removeAll(keepingCapacity: true)
      paints.removeAll(keepingCapacity: true)
    }
    for (index, node) in garden.children.enumerated() {
      guard node.isEnabled, let stem = node as? ModelEntity else { continue }
      if !fresh && currents[index] != nil && (renderer.frame + index) % (high ? 6 : 3) != 0 { continue }
      let flow = field.flow(at: [node.position.x, node.position.z])
      let tilt = node.orientation.inverse.act(V3(flow.x, 0, flow.y))
      let x = max(1, min(31, 16 + Int((tilt.x * 7).rounded())))
      let z = max(1, min(31, 16 + Int((tilt.z * 7).rounded())))
      let key = x + 32 * z
      guard currents[index] != key else { continue }
      if let cached = paints[key] {
        stem.model?.materials = [cached]
      } else if var m = stem.model?.materials.first as? CustomMaterial {
        m.custom.value = SIMD4(renderer.waters[zone.rawValue], Float(key))
        if paints.count >= 96 { paints.removeAll(keepingCapacity: true) }
        paints[key] = m
        stem.model?.materials = [m]
      }
      currents[index] = key
    }
  }
}
