import Metal
import RealityKit
import UIKit

@MainActor
final class Skin {
  let dna: DNA
  let detailed: Bool
  var surface: Anatomy
  let buffer: LowLevelMesh
  let model: ModelEntity
  var material: CustomMaterial
  var last: Float = -10
  init(_ dna: DNA, _ high: Bool, _ material: CustomMaterial) throws {
    self.dna = dna
    detailed = high
    self.material = material
    surface = Anatomy(parts: dna.anatomy(), detailed: high)
    var desc = LowLevelMesh.Descriptor()
    desc.vertexCapacity = surface.vertices.count
    desc.vertexAttributes = [
      .init(semantic: .position, format: .float3, offset: MemoryLayout<Vertex>.offset(of: \.p)!),
      .init(semantic: .normal, format: .float3, offset: MemoryLayout<Vertex>.offset(of: \.n)!),
      .init(semantic: .uv0, format: .float2, offset: MemoryLayout<Vertex>.offset(of: \.uv)!),
    ]
    desc.vertexLayouts = [
      .init(bufferIndex: 0, bufferOffset: 0, bufferStride: MemoryLayout<Vertex>.stride)
    ]
    desc.indexCapacity = surface.indices.count
    desc.indexType = .uint32
    let mesh = try LowLevelMesh(descriptor: desc)
    buffer = mesh
    let ids = surface.indices
    let verts = surface.vertices
    mesh.withUnsafeMutableIndices { dst in ids.withUnsafeBytes { dst.copyMemory(from: $0) } }
    mesh.withUnsafeMutableBytes(bufferIndex: 0) { dst in
      verts.withUnsafeBytes { dst.copyMemory(from: $0) }
    }
    mesh.parts.replaceAll([
      .init(
        indexOffset: 0, indexCount: ids.count, topology: .triangle, materialIndex: 0,
        bounds: BoundingBox(min: V3(repeating: -4), max: V3(repeating: 4)))
    ])
    model = ModelEntity(mesh: try MeshResource(from: mesh), materials: [material])
  }
  func update(_ a: Animal, _ time: Float, _ tint: V3) {
    surface.pose(time, a.action, a.progress, a.bend)
    buffer.withUnsafeMutableBytes(bufferIndex: 0) { dst in
      surface.vertices.withUnsafeBytes { dst.copyMemory(from: $0) }
    }
    let flash: Float
    switch a.action {
    case .hit: flash = -1
    case .molt, .bite, .feed: flash = sin(a.progress * Float.pi)
    default: flash = 0
    }
    if flash != last {
      material.custom.value = SIMD4(tint, flash)
      model.model?.materials = [material]
      last = flash
    }
  }
}

@MainActor
final class OceanRenderer {
  let root = AnchorEntity(world: .zero)
  let camera = PerspectiveCamera()
  let library: MTLLibrary
  var skins = [Int: Skin]()
  var food = [ModelEntity]()
  var silt = [ModelEntity]()
  var time: Float = 0
  var frame = 0
  var focus = V3.zero
  var zoom: Float = 4
  let wave = ModelEntity()
  let shock = ModelEntity()
  let habitat = Entity()
  let colors: [V3] = [
    [0.08, 0.98, 0.86], [0.68, 0.99, 0.26], [0.35, 0.6, 1], [1, 0.32, 0.12], [1, 0.58, 0.13],
    [1, 0.08, 0.27], [0.7, 0.22, 1],
  ]
  enum Failure: Error { case noLibrary }
  init(_ view: ARView) throws {
    guard let lib = MTLCreateSystemDefaultDevice()?.makeDefaultLibrary() else {
      throw Failure.noLibrary
    }
    library = lib
    view.environment.background = .color(UIColor(red: 0.01, green: 0.05, blue: 0.12, alpha: 1))
    view.renderOptions.insert(.disableMotionBlur)
    view.scene.addAnchor(root)
    root.addChild(camera)
    root.addChild(habitat)
    camera.camera.fieldOfViewInDegrees = 49
    let floor = ModelEntity(
      mesh: .generatePlane(width: 120, depth: 120), materials: [try paint("trench", .zero)])
    floor.position.y = -4
    root.addChild(floor)
    for vent in World.vents {
      let hazard = try halo(3.55, [1, 0.08, 0.16, 1])
      hazard.position = [vent.x, -0.43, vent.y]
      habitat.addChild(hazard)
    }
    let pulse = try halo(2, [0.36, 0.92, 1, 1])
    wave.model = pulse.model
    root.addChild(wave)
    shock.model = try halo(2, [0.65, 0.46, 1, 2]).model
    root.addChild(shock)
    let dot = try halo(0.73, [0.62, 1, 0.22, 0.33])
    for _ in 0..<100 {
      let node = dot.clone(recursive: false)
      food.append(node)
      habitat.addChild(node)
    }
    let speck = try halo(0.085, [0.35, 0.83, 1, 0])
    for _ in 0..<64 {
      let node = speck.clone(recursive: false)
      silt.append(node)
      root.addChild(node)
    }
    // Rooted colonies share a single generated branching mesh.
    var branches = [Tissue]()
    for i in 0..<13 {
      let a = Float(i) * 2.399
      branches.append(
        Tissue(
          origin: [0, 0, 0], extent: [cos(a), 1.6 + sin(a * 4), sin(a)], width: 0.13,
          thickness: 0.15, pigment: 2, phase: a))
    }
    let coral = Anatomy(parts: branches, detailed: false)
    var desc = MeshDescriptor()
    desc.positions = .init(coral.vertices.map(\.p))
    desc.normals = .init(coral.vertices.map(\.n))
    desc.textureCoordinates = .init(coral.vertices.map(\.uv))
    desc.primitives = .triangles(coral.indices)
    let reef = ModelEntity(
      mesh: try .generate(from: [desc]),
      materials: [try paint("chromatophore", [0.02, 0.15, 0.2, 0])])
    for i in 0..<48 {
      let node = reef.clone(recursive: false)
      let a = Float(i) * 2.4
      let r = sqrt(Float(i) + 1) * 3.35
      node.position = [r * cos(a), -3.98, r * sin(a)]
      habitat.addChild(node)
    }
  }
  func paint(_ name: String, _ value: SIMD4<Float>) throws -> CustomMaterial {
    var m = try CustomMaterial(
      surfaceShader: .init(named: name, in: library), lightingModel: .unlit)
    m.custom.value = value
    if name != "trench" { m.blending = .transparent(opacity: 1.0) }
    return m
  }
  func halo(_ width: Float, _ color: SIMD4<Float>) throws -> ModelEntity {
    ModelEntity(
      mesh: .generatePlane(width: width, depth: width), materials: [try paint("halo", color)])
  }
  func draw(_ world: World, mode: Screen, high: Bool, dt: Float, orbit: Float) throws {
    time += dt
    frame += 1
    let hero = world.player
    let show = mode == .menu || mode == .genes || mode == .molt
    habitat.isEnabled = !show
    let center = V3(hero.pos.x, 0, hero.pos.y)
    let look = center + V3(hero.vel.x, 0, hero.vel.y) * 0.18
    let desired = show ? 5.3 * hero.size : 8.6 + hero.dna[.antenna] * 1.3 + hero.size
    zoom += (desired - zoom) * min(1, dt * 6)
    let shift: Float = mode == .genes ? 0.53 : mode == .menu ? -0.5 : 0
    let target = show ? center + V3(zoom * shift, 0, 0) : look
    if frame == 1 || simd_distance(focus, target) > 6 { focus = target }
    focus += (target - focus) * min(1, dt * 7)
    let shake = hero.action == .hit && !show ? sin(time * 85) * 0.09 : 0
    camera.look(
      at: focus, from: focus + V3(shake, zoom, zoom * (show ? 0.46 : 0.6)), relativeTo: nil)
    for (i, a) in world.animals.enumerated() {
      if i != 0 && (show || (a.pos - hero.pos).length > hero.dna.sight + 2) {
        skins[i]?.model.isEnabled = false
        continue
      }
      let existing = skins[i]?.detailed ?? false
      let detailed = i == 0 || (high && (a.pos - hero.pos).length < (existing ? 4.65 : 3.65))
      if skins[i]?.dna != a.dna || skins[i]?.detailed != detailed {
        let old = skins[i]?.surface.parts ?? []
        skins[i]?.model.removeFromParent()
        let skin = try Skin(a.dna, detailed, paint("chromatophore", .zero))
        if i == 0 && mode == .molt && a.dna.total > 0 {
          for (index, part) in skin.surface.parts.enumerated() where !old.contains(part) {
            skin.surface.budding.insert(index)
          }
        }
        root.addChild(skin.model)
        skins[i] = skin
      }
      guard let skin = skins[i] else { continue }
      let node = skin.model
      node.isEnabled = true
      node.position = [a.pos.x, 0.09 * sin(time * 2 + Float(i)), a.pos.y]
      let birth = i == 0 && mode == .molt && a.dna.total == 0
      node.scale = V3(repeating: a.size * (birth ? 0.06 + 0.94 * sqrt(a.progress) : 1))
      let yaw = show ? orbit + sin(time * 0.68) * 0.41 : a.yaw
      node.orientation = simd_quatf(angle: yaw, axis: [0, 1, 0])
      if i == 0 || (frame + i) % 2 == 0 || skin.last == -10 {
        var pose = a
        if show && mode != .molt { pose.action = .idle }
        skin.update(pose, time + Float(i), colors[a.kind.rawValue])
      }
    }
    let electric = hero.action == .bite && hero.dna[.volt] > 0
    wave.isEnabled = (hero.action == .bite && !electric) || hero.action == .molt
    shock.isEnabled = electric
    wave.position = center + [0, -0.1, 0]
    wave.scale = V3(repeating: hero.progress * (hero.dna.reach + hero.dna[.volt] * 0.81))
    shock.position = wave.position
    shock.scale = wave.scale
    for (i, p) in world.food.enumerated() where i < food.count {
      let node = food[i]
      node.isEnabled = (p - hero.pos).length < hero.dna.sight
      if node.isEnabled { node.position = [p.x, 0.14 * sin(time + Float(i)), p.y] }
    }
    for (i, node) in silt.enumerated() {
      node.isEnabled = high || i < 22
      if !node.isEnabled { continue }
      let f = Float(i)
      let pos = V(sin(53 * f) * 10, cos(19 * f) * 6)
      let drift = world.current(hero.pos) * sin(time * 0.47 + f)
      node.position = focus + V3(pos.x + drift.x, 1.8 * sin(f + time * 0.26), pos.y + drift.y)
    }
  }
}
