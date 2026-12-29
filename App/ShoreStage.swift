import Foundation
import RealityKit

/// Land replaces the underwater landscape. Creatures and combat telegraphs
/// still use the same render slots. Static geometry is rebuilt only for LOD.
@MainActor
final class ShoreStage {
  private struct Layer {
    let high: Bool
    let node: Entity
    let sky, rock, soil, plants, nest, pollen, fruit: ModelEntity
    let glows: Plume
  }
  private var layer: Layer?
  private var fruits: [ModelEntity] = []
  private var egg: ModelEntity?
  private var colonies = [ModelEntity]()

  private func releaseBrood() {
    egg = nil
    colonies.removeAll()
  }

  /// Instantiate only after the alpha encounter. The player's egg dries from
  /// green to ochre. Settled pools keep pulsing even after a return from sea.
  private func showBrood(_ shore: Shore, hero: Animal, focus: V3, layer: Layer,
                         renderer: OceanRenderer) throws {
    let brood = shore.brood
    if !shore.settled {
      egg?.isEnabled = false
      for node in colonies { node.isEnabled = false }
      return
    }
    if brood.carrying && egg == nil {
      let node = try renderer.sculpture(BroodMesh.chorion(), "eggFilm", "cradleBeat", [0.4, 1, 0.8, 1])
      layer.node.addChild(node)
      egg = node
    }
    if let egg {
      egg.isEnabled = brood.carrying
      if brood.carrying {
        let water = brood.moisture / Clutch.duration
        renderer.tint(egg, [1 - 0.64 * water, 0.38 + 0.62 * water, 0.12 + 0.78 * water, 1])
        let drift = sin(shore.elapsed * 3.2)
        egg.position = focus + V3(sin(hero.yaw) * 0.42, 0.56 + drift * 0.035, cos(hero.yaw) * 0.42)
        egg.scale = V3(repeating: 0.36 + 0.07 * water)
      }
    }
    while colonies.count < brood.pools.count {
      let rosette = try renderer.sculpture(BroodMesh.rosette(), "cradleVein", "cradleBeat", [0.29, 1, 0.75, 1])
      layer.node.addChild(rosette)
      colonies.append(rosette)
    }
    for (i, node) in colonies.enumerated() {
      node.isEnabled = brood.pools.indices.contains(i)
      guard node.isEnabled else { continue }
      let p = Shore.pools[brood.pools[i]]
      node.position = V3(p.x, Shore.ground(at: p) + 0.50, p.y)
      node.scale = V3(0.95, 0.56, 0.95)
    }
  }
  private(set) var active = false
  private(set) var lastCamera: ShoreCamera?
  private(set) var pulse: Float = 0
  private(set) var fruitCount = 0
  var highDetail: Bool? { layer?.high }

  private func build(_ renderer: OceanRenderer, high: Bool) throws -> Layer {
    let group = Entity()
    func surface(_ m: Seascape, _ shader: String, _ deformation: String = "reefStill",
                 transparent: Bool = false) throws -> ModelEntity {
      let model = try renderer.sculpture(m, shader, deformation, .zero)
      if transparent, var paint = model.model?.materials.first as? CustomMaterial {
        paint.blending = .transparent(opacity: 1.0)
        model.model?.materials = [paint]
      }
      group.addChild(model)
      return model
    }
    let sky = try surface(.dawnVault(), "twinDawn")
    let soil = try surface(.shorePlateau(high: high), "basaltShelf")
    let rock = try surface(.basaltCoast(high: high), "basaltFlutes")
    let plants = try surface(.shoreFlora(high: high), "shoreOrchids", "shoreBreeze")
    let nest = try surface(.shoreNest(high: high), "ancestralNest", transparent: true)
    let pollen = try surface(.dawnPollen(high: high), "amberPollen", "pollenFlight", transparent: true)
    let pod = try renderer.sculpture(.shoreFruit(), "amberFruit", "reefStill", .zero)
    let glows = try Plume(112, material: renderer.paint("halo", [1.32, 0.39, 0.033, 0]))
    group.addChild(glows.model)
    return Layer(high: high, node: group, sky: sky, rock: rock, soil: soil,
                 plants: plants, nest: nest, pollen: pollen, fruit: pod, glows: glows)
  }

  func dismiss() {
    active = false
    lastCamera = nil
    pulse = 0
    fruitCount = 0
    if layer?.node.isEnabled == true { layer?.node.isEnabled = false }
  }

  func compose(
    _ renderer: OceanRenderer, world: World, mode: Screen, high: Bool, visible: Bool,
    orbit: Float, magnification: Float
  ) throws {
    guard visible, let shore = world.shore else {
      dismiss()
      if world.shore == nil && layer != nil {
        layer?.node.removeFromParent()
        layer = nil
        releaseBrood()
        fruits.removeAll(keepingCapacity: true)
      }
      return
    }
    if layer?.high != high {
      let next = try build(renderer, high: high)
      renderer.root.addChild(next.node)
      layer?.node.removeFromParent()
      releaseBrood()
      layer = next
      fruits.removeAll(keepingCapacity: true)
    }
    guard let layer else { return }
    if !active { renderer.wake.reset() }
    active = true
    if !layer.node.isEnabled { layer.node.isEnabled = true }
    if renderer.oceanFloor.isEnabled { renderer.oceanFloor.isEnabled = false }
    let hero = world.player
    let changing = mode == .molt
    let focus = V3(hero.pos.x, world.bodyY(0, at: renderer.time), hero.pos.y)
    try showBrood(shore, hero: hero, focus: focus, layer: layer, renderer: renderer)
    let camera: ShoreCamera
    if mode == .photo {
      // The 1.9 rig has already applied pitch, orbit, framing and focal distance.
      camera = ShoreCamera(eye: renderer.camera.position, aim: renderer.focus, reveal: 1)
    } else {
      camera = ShoreCamera.frame(
        focus: focus, velocity: hero.vel, size: hero.size, elapsed: shore.elapsed,
        photo: changing, orbit: changing ? 0.63 * sin(hero.progress * .pi) : orbit,
        magnification: changing ? 0.88 : magnification)
      renderer.camera.look(at: camera.aim, from: camera.eye, relativeTo: nil)
    }
    lastCamera = camera
    let t = shore.elapsed
    let field = SIMD4<Float>(hero.pos.x, hero.pos.y, t, high ? 1 : 0)
    layer.sky.position = camera.eye
    renderer.tint(layer.sky, SIMD4(camera.eye, t))
    renderer.tint(layer.soil, field)
    renderer.tint(layer.rock, field)
    renderer.tint(layer.plants, field)
    renderer.tint(layer.pollen, field)
    let warning = shore.windup > 0 && !shore.alphaDefeated
    pulse = warning ? max(0, min(1, 1 - shore.windup / Shore.chargeTime)) : 0
    renderer.tint(layer.nest, [warning ? pulse : -1, shore.alphaDefeated ? 1 : 0,
                               Shore.rootRadius / Shore.shockRadius, t])
    let range = max(high ? 10 : 8, hero.dna.sight)
    var count = 0
    if !changing {
      for point in world.activeFood where (point - hero.pos).length < range {
        if fruits.count == count {
          let fruit = layer.fruit.clone(recursive: false)
          layer.node.addChild(fruit)
          fruits.append(fruit)
        }
        let pod = fruits[count]
        if !pod.isEnabled { pod.isEnabled = true }
        let height = Shore.ground(at: point) + 0.096 + sin(t * 2.08 + point.x) * 0.036
        pod.position = [point.x, height, point.y]
        pod.orientation = simd_quatf(angle: t * 0.75 + point.y, axis: [0, 1, 0])
        count += 1
      }
    }
    for i in count..<fruits.count where fruits[i].isEnabled { fruits[i].isEnabled = false }
    fruitCount = count
  }

  func illuminate(_ world: World, batch: PoseBatch) {
    guard active, let layer, let shore = world.shore else { return }
    let glows = layer.glows
    for i in 0..<fruitCount {
      let position = fruits[i].position
      glows.add(position - V3(0, 0.022, 0), 0.41)
    }
    let t = shore.elapsed
    for center in Shore.hazards where (center - world.player.pos).length < 11 {
      for i in 0..<(layer.high ? 12 : 5) {
        let f = Float(i)
        let h = (t * 0.52 + f * 0.618).truncatingRemainder(dividingBy: 1)
        let wind = V(sin(4.6 * f + h), cos(3.2 * f + h)) * (0.32 + h * 0.66)
        let point = center + wind
        glows.add([point.x, 0.31 + h * 1.35, point.y], 0.117 * (1 - h))
      }
    }
    glows.submit(batch)
  }
}
