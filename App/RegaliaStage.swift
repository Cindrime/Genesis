import Foundation
import RealityKit

/// One pooled receptor and two analytic rings, independently of species.
/// The grafts move with the skin even when a molt replaces the parent.
@MainActor
final class RegaliaStage {
  private var links: [Titan: ModelEntity] = [:]
  private var nerve: ModelEntity?
  private var halo: ModelEntity?
  private var warning: ModelEntity?

  #if DEBUG && targetEnvironment(simulator)
    var position: V? {
      guard let nerve, nerve.isEnabled else { return nil }
      return [nerve.position.x, nerve.position.z]
    }
    var marker: V? {
      guard let warning, warning.isEnabled else { return nil }
      return [warning.position.x, warning.position.z]
    }
    func attached(_ titan: Titan, to skin: ModelEntity) -> Bool {
      guard let piece = links[titan] else { return false }
      return piece.isEnabled && piece.parent === skin
    }
  #endif

  private func grow(_ renderer: OceanRenderer, _ world: World, _ mode: Screen) throws {
    guard let parent = renderer.skins[0]?.model else { return }
    let joins = world.trophies
    for (titan, piece) in links where !joins.contains(titan) {
      if piece.parent != nil { piece.removeFromParent() }
    }
    let body = world.player
    for titan in joins {
      if links[titan] == nil {
        links[titan] = try renderer.sculpture(
          .graft(titan), "relicSkin", "relicSway", SIMD4(titan.emission, Float(2 * titan.rawValue)))
      }
      guard let piece = links[titan] else { continue }
      if piece.parent !== parent { parent.addChild(piece) }
      let visible = !(mode == .swim && body.cloaked)
      if piece.isEnabled != visible { piece.isEnabled = visible }
      guard visible else { continue }
      var size: Float = 1
      if let g = world.ocean.giant, g.kind == titan, g.released {
        let u = min(1, g.retreat * 2.5)
        size = 0.045 + 0.955 * u * u * (3 - 2 * u)
      }
      if body.action == .death { size *= max(0.01, 1 - body.progress) }
      if piece.scale.x != size { piece.scale = V3(repeating: size) }
      let action: Float
      switch titan {
      case .devourer: action = body.action == .bite ? sin(body.progress * Float.pi) : 0
      case .mother: action = body.action == .feed ? 1 - body.progress : 0
      case .leviathan: action = max(0, min(1, (world.ocean.temperature - 39) / 7))
      case .ancient: action = body.boost > 0 ? 1 : 0
      }
      let value = SIMD4(titan.emission, Float(titan.rawValue * 2) + action)
      if (piece.model?.materials.first as? CustomMaterial)?.custom.value != value {
        renderer.tint(piece, value)
      }
    }
  }

  private func ring(_ renderer: OceanRenderer, _ shader: String) throws -> ModelEntity {
    let node = ModelEntity(mesh: .generatePlane(width: 2, depth: 2),
                           materials: [try renderer.paint(shader, .zero)])
    renderer.habitat.addChild(node)
    return node
  }

  func draw(_ renderer: OceanRenderer, _ world: World, mode: Screen) throws {
    try grow(renderer, world, mode)
    guard let g = world.ocean.giant, let target = g.target, renderer.habitat.isEnabled,
          let titan = renderer.titans[g.kind] else {
      nerve?.isEnabled = false
      halo?.isEnabled = false
      warning?.isEnabled = false
      return
    }
    if nerve == nil {
      let node = try renderer.sculpture(.nerve(), "neuralSkin", "neuralSweep", .zero)
      renderer.habitat.addChild(node)
      nerve = node
    }
    let state = g.rite
    let tint: V3 = g.kind.hostile ? [0.20, 1, 0.94] : [0.46, 1, 0.25]
    let charge = world.chargeLevel
    let aim = charge > 0 ? world.biteAxis : world.player.attackAxis
    let locked = g.accepts(world.player, charge: charge, aim: aim)
    let factor = g.kind.hostile ? (locked ? 1 : Float(0)) : state.contact / Covenant.attune
    let ink = SIMD4(tint, state.remaining > 0 ? -1 - state.progress : factor)
    if let nerve {
      nerve.isEnabled = true
      nerve.position = [target.x, -0.035, target.y]
      nerve.scale = [1, max(0.3, -titan.position.y), 1]
      renderer.tint(nerve, ink)
    }
    if halo == nil { halo = try ring(renderer, "neuralBeacon") }
    if let halo {
      halo.isEnabled = mode == .swim
      halo.position = [target.x, 0.026, target.y]
      halo.scale = V3(repeating: g.kind.hostile ? 0.84 : 0.8 + 0.55 * world.player.size)
      renderer.tint(halo, ink)
    }
    if let center = state.response {
      if warning == nil { warning = try ring(renderer, "retort") }
      if let warning {
        warning.isEnabled = true
        warning.position = [center.x, 0.037, center.y]
        warning.scale = V3(repeating: state.outer)
        renderer.tint(warning, [state.inner / state.outer, state.progress, 0, 0])
      }
    } else {
      warning?.isEnabled = false
    }
  }
}

extension OceanRenderer {
  /// Material travels from a retreating titan along a tapering double helix.
  func offering(_ g: Colossus, to hero: V, high: Bool) {
    let arrives = g.retreat
    let count = high ? 62 : 34
    let span = hero - g.pos
    let side = V(-span.y, span.x).unit
    for i in 0..<count {
      let f = Float(i) / Float(count)
      let t = (arrives * 1.82 - 0.76 * f)
      guard t > 0 && t < 1 else { continue }
      let phase = 7 * Float.pi * t + (i.isMultiple(of: 2) ? 0 : Float.pi)
      let u = t * t * (3 - 2 * t)
      let r = 0.2 + 0.85 * (1 - u)
      let p = g.pos + span * u + side * (r * sin(phase))
      surf?.add([p.x, r * cos(phase) - 0.68 * (1 - u), p.y], 0.17 * sin(t * Float.pi))
    }
  }
}
