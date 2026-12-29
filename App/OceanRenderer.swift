import Metal
import RealityKit
import UIKit

/// Keep each posed surface immutable until Metal finishes consuming its upload.
/// RealityKit owns the destination and fences its use on the same command buffer.
/// Staging is private to each surface and bounded to three reusable copies.
@MainActor
final class PoseUpload {
  private var ring: [(bytes: MTLBuffer, last: MTLCommandBuffer)] = []

  func copy(_ vertices: [Vertex], to mesh: LowLevelMesh, in batch: PoseBatch) {
    vertices.withUnsafeBytes { bytes in
      guard let src = bytes.baseAddress, bytes.count > 0 else { return }
      if let command = batch.command, let blit = batch.blit,
        let staging = checkout(bytes.count, command)
      {
        staging.contents().copyMemory(from: src, byteCount: bytes.count)
        let target = mesh.replace(bufferIndex: 0, using: command)
        blit.copy(from: staging, sourceOffset: 0, to: target, destinationOffset: 0,
                  size: bytes.count)
      } else {
        // Allocation pressure or a slow GPU must not stall a new topology.
        mesh.withUnsafeMutableBytes(bufferIndex: 0) { $0.copyMemory(from: bytes) }
      }
    }
  }

  private func checkout(_ length: Int, _ command: MTLCommandBuffer) -> MTLBuffer? {
    if let slot = ring.firstIndex(where: { entry in
      let status = entry.last.status
      return status == .completed || status == .error
    }) {
      ring[slot].last = command
      return ring[slot].bytes
    }
    guard let ptr = command.device.makeBuffer(length: length, options: .storageModeShared)
    else { return nil }
    // A retained-reference command keeps overflow bytes alive until completion.
    if ring.count < 3 { ring.append((ptr, command)) }
    return ptr
  }
}

@MainActor
final class PoseBatch {
  let command: MTLCommandBuffer?
  let blit: MTLBlitCommandEncoder?

  init(_ queue: MTLCommandQueue?) {
    let submission = queue?.makeCommandBuffer()
    submission?.label = "Genesis · superfici"
    command = submission
    blit = submission?.makeBlitCommandEncoder()
  }

  func finish() {
    blit?.endEncoding()
    command?.commit()
  }
}

@MainActor
final class Skin {
  var province: Province?
  let dna: DNA
  let imprint: Gene?
  let detailed: Bool
  var surface: Anatomy
  let amphibianStage: Int?
  let landRole: Species?
  var soleShadow: ModelEntity?
  let buffer: LowLevelMesh
  let model: ModelEntity
  private let upload = PoseUpload()
  init(_ dna: DNA, _ high: Bool, _ material: CustomMaterial, _ imprint: Gene?,
       stage: Int? = nil, role: Species = .genesis) throws {
    amphibianStage = stage
    landRole = stage == nil ? nil : role
    self.imprint = imprint
    self.dna = dna
    detailed = high
    let parts = stage.map { dna.landAnatomy(adaptation: $0, role: role) } ?? dna.anatomy()
    surface = Anatomy(parts: parts + (imprint?.crown ?? []), detailed: high)
    if let stage { surface.terrestrialGait = Gait(adaptation: stage, role: role) }
    var desc = LowLevelMesh.Descriptor()
    desc.vertexCapacity = surface.vertices.count
    desc.vertexAttributes = [
      .init(semantic: .position, format: .float3, offset: MemoryLayout<Vertex>.offset(of: \.p)!),
      .init(semantic: .normal, format: .float3, offset: MemoryLayout<Vertex>.offset(of: \.n)!),
      .init(semantic: .uv0, format: .float2, offset: MemoryLayout<Vertex>.offset(of: \.uv)!),
      .init(semantic: .uv1, format: .float2, offset: MemoryLayout<Vertex>.offset(of: \.light)!),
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
    var ink = material
    if stage == 3 {
      var mark = material.custom.value
      mark.w += 2
      ink.custom.value = mark
    }
    model = ModelEntity(mesh: try MeshResource(from: mesh), materials: [ink])
  }
  func update(_ a: Animal, _ time: Float, _ batch: PoseBatch) {
    surface.injury = a.injury
    surface.pose(time, a.action, a.progress, a.bend)
    upload.copy(surface.vertices, to: buffer, in: batch)
  }
}

@MainActor
final class OceanRenderer {
  let root = AnchorEntity(world: .zero)
  private weak var pendingView: ARView?
  var aurora = false
  var dye: Dye?
  private var previousDye: Dye?
  private var previousAurora = false
  private var skinMaterials: [V3: CustomMaterial] = [:]
  private func skinMaterial(_ pigment: V3) throws -> CustomMaterial {
    if let cached = skinMaterials[pigment] { return cached }
    let material = try paint("chromatophore", SIMD4(pigment, 0))
    skinMaterials[pigment] = material
    return material
  }
  let familyStage = FamilyStage()
  var familyDepth = 0
  var eggIndex = 0
  var familyAspect: Float = 2.16
  let titleStage = TitleStage()
  var photoRig = PhotoRig()
  var photoAspect: Float = 2.16
  let camera = PerspectiveCamera()
  let library: MTLLibrary
  private let uploads: MTLCommandQueue?
  var skins = [Int: Skin]()
  private var windows = [SkinWindow]()
  private var lastHigh: Bool?

  func trimHidden() {
    for index in windows.indices where windows[index].discardIfHidden() {
      skins.removeValue(forKey: index)?.model.removeFromParent()
    }
    for zone in Array(gardens.keys) where zone != activeZone {
      gardens.removeValue(forKey: zone)?.removeFromParent()
    }
    for kind in Array(titans.keys) where kind != displayedTitan {
      titans.removeValue(forKey: kind)?.removeFromParent()
    }
  }

  var plankton: Plume?
  var seeds: Plume?
  var surf: Plume?
  var wake = Wake()
  let waterColumn = PelagicStage()
  let provinceStage = ProvinceStage()
  let reef = ReefStage()
  let shoreStage = ShoreStage()
  let regalia = RegaliaStage()
  var oceanFloor = ModelEntity()
  var shell = ModelEntity()
  var threat = ModelEntity()
  var barbs = ModelEntity()
  private var beacon = ModelEntity()
  private var signals = [ModelEntity]()
  var huntMarks = [HuntSignal]()
  var huntPlanes = [ModelEntity]()
  var titans = [Titan: ModelEntity]()
  var gardens = [Biome: Entity]()
  var activeZone: Biome?
  var displayedTitan: Titan?
  var lastDepth: Float = -10
  var precession: Float = 0
  var lastScreen: Screen?
  let waters: [V3] = [
    [0.08, 0.87, 1], [0.44, 0.32, 1], [1, 0.18, 0.10], [0.15, 0.30, 0.59], [1, 0.65, 0.25],
  ]
  var time: Float = 0
  var frame = 0
  var focus = V3.zero
  var zoom: Float = 4
  // Draw the body before the transparent chrysalis and shock ring. Delay
  // depth writes until all members have contributed to the same image.
  private let moltGroup = ModelSortGroup(depthPass: .postPass)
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
    #if DEBUG && targetEnvironment(simulator)
      let control = NativeControl.selected
      uploads = control == "noBlit" || control == "both" ? nil : lib.device.makeCommandQueue()
    #else
      uploads = lib.device.makeCommandQueue()
    #endif
    view.environment.background = .color(UIColor(red: 0.01, green: 0.05, blue: 0.12, alpha: 1))
    view.renderOptions.insert(.disableMotionBlur)
    pendingView = view
    root.addChild(camera)
    root.addChild(habitat)
    camera.camera.fieldOfViewInDegrees = 49
    oceanFloor = ModelEntity(
      mesh: .generatePlane(width: 120, depth: 120), materials: [try paint("benthos", .zero)])
    oceanFloor.position.y = -4
    root.addChild(oceanFloor)
    let rim = World.ventRadius * 2.5
    let spring = MeshResource.generatePlane(width: rim, depth: rim)
    let thermal = try paint("thermalSpring", .zero)
    for vent in World.vents {
      let hazard = ModelEntity(mesh: spring, materials: [thermal])
      hazard.position = [vent.x, -0.035, vent.y]
      habitat.addChild(hazard)
    }
    barbs = ModelEntity(
      mesh: .generatePlane(width: 3.2, depth: 3.2),
      materials: [try paint("spineSignal", .zero)])
    barbs.isEnabled = false
    root.addChild(barbs)
    beacon = ModelEntity(
      mesh: .generatePlane(width: 1.48, depth: 1.48),
      materials: [try paint("seedPetals", .zero)])
    beacon.isEnabled = false
    habitat.addChild(beacon)
    let pulse = try halo(2, [0.36, 0.92, 1, 1])
    wave.model = pulse.model
    root.addChild(wave)
    shock.model = try halo(2, [0.65, 0.46, 1, 2]).model
    root.addChild(shock)
    let dust = try Plume(136, material: paint("halo", [0.57, 0.94, 1, 0]))
    let nutrients = try Plume(100, material: paint("halo", [0.63, 1, 0.20, 0.22]))
    let trace = try Plume(184, material: paint("halo", [0.31, 0.94, 0.91, 0]))
    root.addChild(dust.model)
    habitat.addChild(nutrients.model)
    root.addChild(trace.model)
    plankton = dust
    seeds = nutrients
    surf = trace
    shell = try sculpture(Seascape.cocoon(), "chrysalis", "openCyst", [0.2, 1.0, 0.83, 0])
    shell.isEnabled = false
    root.addChild(shell)
    shell.components.set(ModelSortGroupComponent(group: moltGroup, order: 1))
    wave.components.set(ModelSortGroupComponent(group: moltGroup, order: 2))
    threat = ModelEntity(
      mesh: .generatePlane(width: 2.5, depth: 2.5),
      materials: [try paint("strikeBoundary", [1, 0.20, 0.05, 1])])
    threat.isEnabled = false
    habitat.addChild(threat)
  }
  func sculpture(_ mesh: Seascape, _ name: String, _ modifier: String, _ ink: SIMD4<Float>) throws
    -> ModelEntity
  {
    var desc = MeshDescriptor()
    desc.positions = .init(mesh.vertices.map(\.p))
    desc.normals = .init(mesh.vertices.map(\.n))
    desc.textureCoordinates = .init(mesh.vertices.map(\.uv))
    desc.primitives = .triangles(mesh.indices)
    var geometry: CustomMaterial.GeometryModifier? = .init(named: modifier, in: library)
    #if DEBUG && targetEnvironment(simulator)
      if NativeControl.selected == "noDrift" || NativeControl.selected == "both" { geometry = nil }
    #endif
    var m = try CustomMaterial(
      surfaceShader: .init(named: name, in: library),
      geometryModifier: geometry, lightingModel: .unlit)
    m.faceCulling = .none
    m.custom.value = ink
    if name == "chrysalis" || name == "eggFilm" || name == "titleFilament" { m.blending = .transparent(opacity: 1.0) }
    return ModelEntity(mesh: try MeshResource.generate(from: [desc]), materials: [m])
  }
  func tint(_ node: ModelEntity, _ ink: SIMD4<Float>) {
    guard var m = node.model?.materials.first as? CustomMaterial, m.custom.value != ink else {
      return
    }
    m.custom.value = ink
    node.model?.materials = [m]
  }
  func paint(_ name: String, _ value: SIMD4<Float>) throws -> CustomMaterial {
    var m = try CustomMaterial(
      surfaceShader: .init(named: name, in: library), lightingModel: .unlit)
    m.custom.value = value
    if name != "benthos" { m.blending = .transparent(opacity: 1.0) }
    return m
  }
  func halo(_ width: Float, _ color: SIMD4<Float>) throws -> ModelEntity {
    ModelEntity(
      mesh: .generatePlane(width: width, depth: width), materials: [try paint("halo", color)])
  }
  private func signalsAround(_ world: World, active: Bool, sight: Float) throws {
    var count = 0
    if active {
      for hunter in world.animals.dropFirst() {
        guard let pulse = hunter.discharge, hunter.hp > 0 else { continue }
        let reach = hunter.reachAgainst(world.player)
        guard (hunter.pos - world.player.pos).length < max(sight + 0.7, reach + 1) else { continue }
        if count == signals.count {
          let node = ModelEntity(
            mesh: .generatePlane(width: 2.2, depth: 2.2),
            materials: [try paint("dischargeSignal", .zero)])
          root.addChild(node)
          signals.append(node)
        }
        let node = signals[count]
        node.isEnabled = true
        node.position = [hunter.pos.x, world.onLand ? 0.34 : -0.02, hunter.pos.y]
        node.scale = V3(repeating: reach)
        tint(node, [hunter.pos.x, hunter.pos.y, atan2(pulse.axis.y, pulse.axis.x), pulse.progress])
        count += 1
      }
    }
    for i in count..<signals.count { signals[i].isEnabled = false }
  }

  func draw(
    _ world: World, mode: Screen, high: Bool, dt: Float, orbit: Float, magnification: Float = 1, guidance: Bool = true
  ) throws {
    try compose(world, mode: mode, high: high, dt: dt, orbit: orbit,
                magnification: magnification, guidance: guidance)
    // Publish only after camera, visibility, uniforms and all mesh transfers
    // for the first pose are submitted. No partial scene on setup failure.
    if let view = pendingView {
      view.scene.addAnchor(root)
      pendingView = nil
    }
  }

  private func compose(
    _ world: World, mode: Screen, high: Bool, dt: Float, orbit: Float,
    magnification: Float, guidance: Bool
  ) throws {
    let photo = mode == .photo
    defer {
      lastScreen = mode
      lastHigh = high
    }
    let oldFocus = focus
    let oldZoom = zoom
    if !photo { time += dt }
    frame += 1
    if mode != .menu && titleStage.visible { titleStage.retire() }
    if mode == .family {
      shoreStage.dismiss()
      let batch = PoseBatch(uploads)
      defer { batch.finish() }
      try familyStage.exhibit(world, self, offset: familyDepth, choice: eggIndex,
                              orbit: orbit, aspect: familyAspect, high: high, batch: batch)
      return
    }
    familyStage.leave()
    let hero = world.player
    let resuming = mode == .menu && hero.transforming
    let changing = mode == .molt || resuming
    let show = mode == .menu || mode == .genes || mode == .molt
    let landScene = world.onLand && (!show || mode == .molt)
    habitat.isEnabled = !show && !landScene
    try familyStage.swim(world, self, active: !show && !landScene)
    let landHeight = world.onLand ? world.bodyY(0, at: time) : 0
    let center = V3(hero.pos.x, landHeight, hero.pos.y)
    let look = center + V3(hero.vel.x, 0, hero.vel.y) * 0.18
    let sea = world.ocean
    let sight = world.pelagicSight(for: hero)
    let pulse = changing ? sin(Float.pi * hero.progress) : 0
    let desired: Float
    if show {
      let clearance: Float =
        world.imprint == nil ? (mode == .genes ? 5.92 : 5.28) : (mode == .genes ? 7.58 : 6.32)
      let extra: Float = hero.dna.genome == nil || world.imprint != nil ? 0 : 0.76
      desired = (clearance + extra - 0.44 * pulse) * hero.size
    } else if photo {
      let crowd = world.animals.dropFirst().filter {
        $0.hp > 0 && ($0.pos - hero.pos).length < 1.45 * (hero.size + $0.size)
      }.count
      let extra = 0.44 * Float(min(4, crowd))
      desired = (5.8 * hero.size + extra) / min(2, max(0.6, magnification))
    } else {
      let speedPull = min(1.05, hero.vel.length * 0.09)
      let danger: Float = sea.giant.map { 1.1 + 0.38 * $0.radius } ?? 0
      desired = 7.7 + hero.dna[.antenna] * 1.3 + hero.size + speedPull + danger
        - 1.65 * sin(Float.pi * (sea.giant?.retreat ?? 0))
    }
    zoom += (desired - zoom) * (1 - exp(-dt * 5.7))
    let shift: Float = mode == .genes ? 0.53 : mode == .menu ? -0.5 : 0
    let target: V3
    if photo {
      target = center + photoRig.offset(orbit: orbit, zoom: zoom, aspect: photoAspect)
      focus = target
    } else {
      target = show ? center + V3(zoom * shift, 0, 0) : look
    }
    if frame == 1 || simd_distance(focus, target) > 6 { focus = target }
    focus += (target - focus) * (1 - exp(-dt * 8))
    let shake =
      hero.action == .hit && !show && !photo ? sin(time * 85) * 0.084 * (1 - hero.progress) : 0
    let handoff = mode == .molt ? max(0, (hero.progress - 0.8) * 5) : 0
    let tilt: Float = photo ? photoRig.tilt : show ? 0.46 + pulse * 0.32 + handoff * 0.14 : 0.6
    precession = photo ? orbit : 0
    let elevation = photo ? zoom * photoRig.altitude : zoom
    let origin = V3(shake + sin(precession) * elevation * tilt, elevation, cos(precession) * elevation * tilt)
    camera.look(at: focus, from: focus + origin, relativeTo: nil)
    if !landScene { try reef.draw(self, world: world, high: high) }
    try shoreStage.compose(self, world: world, mode: mode, high: high, visible: landScene,
                           orbit: orbit, magnification: magnification)
    // A stationary photo changes only the camera orbit. Keep the existing buffers,
    // including the frozen pose and particles, until zoom or quality changes.
    if photo && lastScreen == mode && lastHigh == high && focus == oldFocus && zoom == oldZoom {
      return
    }
    if !landScene { try scenery(sea, high: high) }
    try signalsAround(world, active: mode == .swim, sight: sight)
    try showHunt(world, active: mode == .swim)
    if mode == .swim, let id = world.counterTarget {
      let target = world.animals[id]
      barbs.position = [target.pos.x, world.onLand ? 0.34 : 0.025, target.pos.y]
      barbs.orientation = simd_quatf(angle: target.yaw, axis: [0, 1, 0])
      barbs.scale = V3(repeating: target.size)
      barbs.isEnabled = true
    } else {
      barbs.isEnabled = false
    }
    let batch = PoseBatch(uploads)
    defer { batch.finish() }
    if habitat.isEnabled {
      try waterColumn.draw(in: self, world: world, high: high, batch: batch)
      try provinceStage.draw(self, in: world)
    }
    if mode == .menu { try titleStage.draw(self, world, dt, batch, high: high) }
    while windows.count > world.animals.count {
      windows.removeLast()
      skins.removeValue(forKey: windows.count)?.model.removeFromParent()
    }
    while windows.count < world.animals.count { windows.append(SkinWindow()) }
    for (i, a) in world.animals.enumerated() {
      let distance = (a.pos - hero.pos).length
      let plan = windows[i].advance(
        player: i == 0, visible: !show && (a.hp > 0 || a.remaining > 0) && distance <= sight + 0.7,
        distance: distance, high: high, dt: dt)
      guard case .display(let detailed, let refresh) = plan else {
        if plan == .hide { skins[i]?.model.isEnabled = false }
        if plan == .release { skins.removeValue(forKey: i)?.model.removeFromParent() }
        continue
      }
      let imprint = i == 0 ? world.imprint : nil
      let stage = world.amphibianStage(index: i)
      let anatomyChanged = skins[i]?.amphibianStage != stage
        || (stage != nil && skins[i]?.landRole != a.kind)
      let rebuild = anatomyChanged || (i == 0 && (aurora != previousAurora || dye != previousDye)) || skins[i]?.dna != a.dna || skins[i]?.detailed != detailed || skins[i]?.imprint != imprint || skins[i]?.province != a.province
      if rebuild {
        let base = imprint?.pigment ?? a.province?.pigment ?? colors[a.kind.rawValue]
        let pigment = i == 0 ? (dye?.color ?? base) : base
        var material = try skinMaterial(pigment)
        if i == 0 && aurora { material.custom.value = SIMD4(pigment, 1) }
        let skin = try Skin(a.dna, detailed, material, imprint, stage: stage, role: a.kind)
        if stage != nil {
          let shadow = ModelEntity(mesh: .generatePlane(width: 2.42, depth: 3.18),
                                   materials: [try paint("soleShadow", .zero)])
          skin.model.addChild(shadow)
          skin.soleShadow = shadow
        }
        if i == 0 {
          previousAurora = aurora
          previousDye = dye
        }
        // Install the new topology before detaching its predecessor.
        skin.province = a.province
        root.addChild(skin.model)
        skins[i]?.model.removeFromParent()
        skins[i] = skin
      }
      guard let skin = skins[i] else { continue }
      if i == 0 && a.transforming && a.dna.total > 0
        && (lastScreen != mode || skin.surface.budding.isEmpty)
      {
        skin.surface.budding = world.landBuds(in: skin.surface.parts)
      }
      let node = skin.model
      if i == 0 && (rebuild || lastScreen != mode || node.components[ModelSortGroupComponent.self] != nil && !changing) {
        if changing {
          node.components.set(ModelSortGroupComponent(group: moltGroup, order: 0))
        } else {
          node.components.remove(ModelSortGroupComponent.self)
        }
      }
      if !node.isEnabled { node.isEnabled = true }
      let elevation = world.bodyY(i, at: time)
      node.position = [a.pos.x, elevation, a.pos.y]
      if let shadow = skin.soleShadow {
        shadow.isEnabled = !show && a.hp > 0
        let floor = Shore.ground(at: a.pos)
        shadow.position = [0, (floor + 0.075 - elevation) / a.size, 0]
      }
      let hatchScale: Float = i == 0 && world.hatching ? 0.21 + 0.79 * sqrt(a.progress) : 1
      node.scale = V3(repeating: (i == 0 && !world.changingStance ? a.moltSize : a.size) * hatchScale)
      let drift = sin(time * 0.68) * 0.41
      let yaw =
        changing
        ? a.moltAngle(start: resuming ? 0 : orbit, drift: drift) + (resuming ? orbit : 0)
        : show ? orbit + drift : a.yaw
      node.orientation = simd_quatf(angle: yaw, axis: [0, 1, 0])
      let scheduled = SkinWindow.scheduled(index: i, frame: frame, high: high, detailed: detailed)
      if rebuild || refresh || lastScreen != mode || (!photo && scheduled) {
        var pose = a
        if show && !a.transforming { pose.action = .idle }
        if i == 0 {
          skin.surface.gatheringTarget = show ? nil : world.gatheringTarget
          skin.surface.cloaked = !show && !photo && a.cloaked
        }
        skin.surface.physiology = a.physiology ?? Physiology()
        skin.surface.grasp = show ? nil : world.grasp(by: i, at: time)
        skin.surface.trauma = a.trauma
        skin.surface.poisoned = (a.wounds?.poison ?? 0) > 0
        skin.surface.finSide = a.wounds?.finSide ?? -1
        if a.dna[.tendril] > 0 {
          skin.surface.armContact.prepare(world: world, index: i, time: time, isolated: show)
        }
        if let shore = world.shore {
          skin.surface.terrestrialGait?.advance(
            pose, time: time, oxygen: i == 0 ? shore.oxygen : 100,
            height: elevation, yaw: yaw, growth: i == 0 ? world.landGrowth : 1,
            ground: Shore.ground(at:))
        }
        // A single direct write for a changing hero keeps the pose and
        // its growth attributes together when the topology is replaced.
        if i == 0 && (changing || rebuild || lastScreen == .molt) {
          let direct = PoseBatch(nil)
          skin.update(pose, time, direct)
          direct.finish()
        } else {
          skin.update(pose, time + Float(i), batch)
        }
      }
    }
    try regalia.draw(self, world, mode: mode)
    shell.isEnabled = changing && hero.progress < 0.9
    if shell.isEnabled {
      shell.position = center
      shell.scale = V3(repeating: hero.size * (0.88 + 0.12 * pulse))
      shell.orientation = skins[0]?.model.orientation ?? simd_quatf(angle: 0, axis: [0, 1, 0])
      tint(shell, [0.31, 1, 0.87, hero.progress])
    }
    let electric = hero.action == .bite && hero.dna[.volt] > 0
    if mode != lastScreen {
      // A hollow wave leaves a clear window onto budding organs.
      tint(wave, [0.36, 0.92, 1, mode == .molt ? -1 : 1])
    }
    wave.isEnabled =
      (!show && hero.action == .bite && !electric) || (mode == .molt && hero.progress < 0.9)
    shock.isEnabled = electric && !show
    wave.position = center + [0, -0.1, 0]
    wave.scale = V3(repeating: hero.progress * (hero.dna.reach + hero.dna[.volt] * 0.81 + hero.dna.phenotype.sparkRange))
    shock.position = wave.position
    shock.scale = wave.scale
    if !show && !landScene {
      for p in world.activeFood where (p - hero.pos).length < sight {
        seeds?.add([p.x, 0.125 * sin(time + p.x), p.y], 0.37)
      }
    }
    seeds?.submit(batch)
    if !landScene, mode == .swim, guidance, let goal = world.seedGuide {
      beacon.isEnabled = true
      beacon.position = [goal.point.x, 0.125 * sin(time + goal.point.x), goal.point.y]
    } else {
      beacon.isEnabled = false
    }
    if landScene {
      plankton?.model.isEnabled = false
      surf?.model.isEnabled = false
      shoreStage.illuminate(world, batch: batch)
    } else {
      particles(world, batch: batch, dt: dt, mode: mode, high: high, center: center)
    }
  }
}
