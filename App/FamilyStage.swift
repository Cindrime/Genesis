import Foundation
import RealityKit
import simd

/// A display-only scene. All resources are released on exit except the small
/// in-water nest, which reuses one rosette and one shell mesh across all sockets.
@MainActor final class FamilyStage {
  private var previous = [Entity]()
  private var pot: ModelEntity?
  private var film: ModelEntity?
  private var water: Entity?
  private var waterEggs = [ModelEntity]()
  private var waterInks = [SIMD4<Float>?](repeating: nil, count: FamilyBook.capacity)
  private var tree: Entity?
  private var shells = [ModelEntity]()
  private var branches = [ModelEntity]()
  private var motes: Plume?
  private(set) var lineage: BroodBranch?
  private(set) var organisms = [Skin]()
  private(set) var selection = -1
  private(set) var bearing: Float = 0
  var waterVisible: Bool { water?.isEnabled == true && water?.parent?.isEnabled == true }
  var visibleEggs: Int { waterVisible ? waterEggs.filter { $0.isEnabled }.count : 0 }

  private func templates(_ ocean: OceanRenderer) throws {
    if pot == nil {
      pot = try ocean.sculpture(
        BroodMesh.rosette(), "cradleVein", "cradleBeat", [0.18, 0.79, 0.91, 0.5])
    }
    if film == nil {
      film = try ocean.sculpture(BroodMesh.chorion(), "eggFilm", "cradleBeat", [0.54, 1, 0.9, 0])
    }
  }

  func swim(_ world: World, _ ocean: OceanRenderer, active: Bool) throws {
    guard active, let book = world.family, world.ocean.depth < 10,
      (book.nest - world.player.pos).length < world.ocean.sight(for: world.player.dna) + 2
    else {
      water?.isEnabled = false
      return
    }
    if water == nil {
      try templates(ocean)
      guard let pot, let film else { return }
      let hub = Entity()
      for i in 0..<FamilyBook.capacity {
        let socket = pot.clone(recursive: false)
        socket.position = BroodMesh.egg(i) - [0, 0, 0.94]
        socket.scale = V3(repeating: 0.7)
        let shell = film.clone(recursive: false)
        shell.position = socket.position
        hub.addChild(socket)
        hub.addChild(shell)
        waterEggs.append(shell)
      }
      hub.scale = V3(repeating: 0.69)
      ocean.habitat.addChild(hub)
      water = hub
    }
    water?.isEnabled = true
    water?.position = [book.nest.x, -0.5, book.nest.y]
    for (i, shell) in waterEggs.enumerated() {
      shell.isEnabled = book.eggs.indices.contains(i)
      guard shell.isEnabled else { continue }
      let egg = book.eggs[i]
      let ink = SIMD4<Float>(egg.pigment, egg.ripe ? 1 : 0)
      if waterInks[i] != ink {
        ocean.tint(shell, ink)
        waterInks[i] = ink
      }
      shell.scale = V3(repeating: 0.39 + 0.28 * egg.progress)
      shell.position.y = 0.065 * sin(ocean.time * 2.4 + Float(i))
    }
  }

  func leave() {
    guard let tree else { return }
    tree.removeFromParent()
    self.tree = nil
    organisms.removeAll()
    shells.removeAll()
    branches.removeAll()
    lineage = nil
    motes = nil
    selection = -1
    for node in previous { node.isEnabled = true }
    previous.removeAll()
  }

  private func build(_ page: BroodBranch, _ ocean: OceanRenderer) throws {
    try templates(ocean)
    guard let film, let pot else { return }
    if tree == nil {
      for node in ocean.root.children
      where node !== ocean.camera && node !== ocean.oceanFloor && node.isEnabled {
        previous.append(node)
        node.isEnabled = false
      }
      ocean.tint(ocean.oceanFloor, [0.07, 0.56, 0.81, 0.35])
      ocean.lastDepth = -10
    }
    let display = Entity()
    let pigment = page.crest?.pigment ?? ocean.colors[0]
    let skin = try Skin(
      page.parent, false, ocean.paint("chromatophore", SIMD4(pigment, 0)), page.crest)
    skin.surface.physiology = Physiology()
    display.addChild(skin.model)
    organisms = [skin]
    shells.removeAll()
    branches.removeAll()
    for i in 0..<FamilyBook.capacity {
      let socket = pot.clone(recursive: false)
      socket.position = BroodMesh.egg(i)
      socket.scale = V3(repeating: 0.66)
      display.addChild(socket)
      guard page.eggs.indices.contains(i) else { continue }
      let egg = page.eggs[i]
      let tube = try ocean.sculpture(
        BroodMesh.filament(to: i), "cradleVein", "cradleBeat", SIMD4(egg.pigment, 0))
      branches.append(tube)
      display.addChild(tube)
      let shell = film.clone(recursive: false)
      shells.append(shell)
      display.addChild(shell)
      let pigment = egg.dna.specializations.first?.family.pigment ?? egg.pigment
      let embryo = try Skin(egg.dna, false, ocean.paint("chromatophore", SIMD4(pigment, 0)), nil)
      embryo.surface.physiology = Physiology()
      organisms.append(embryo)
      display.addChild(embryo.model)
    }
    let light = try Plume(58, material: ocean.paint("halo", [0.28, 1, 0.86, 0]))
    display.addChild(light.model)
    motes = light
    ocean.root.addChild(display)
    tree?.removeFromParent()
    tree = display
    lineage = page
    selection = -1
  }

  /// The camera orbits in world space. Keep the tree in the open left half
  /// by shifting the look-at point along the instantaneous camera right axis.
  func exhibit(
    _ world: World, _ ocean: OceanRenderer, offset: Int, choice: Int, orbit: Float,
    aspect: Float, high: Bool, batch: PoseBatch
  ) throws {
    guard let page = world.familyBranch(offset) else { return }
    let changed = lineage != page
    if changed { try build(page, ocean) }
    guard !organisms.isEmpty else { return }
    let t = ocean.time
    bearing = orbit
    let ratio = min(2.4, max(1.33, aspect))
    let distance = max(6.45, 11.6 / ratio)
    let target = V3(cos(orbit), 0, -sin(orbit)) * (distance * 0.20 * ratio)
    let lens = V3(0.5 * sin(orbit), 0.866, 0.5 * cos(orbit)) * distance
    ocean.camera.look(at: target, from: target + lens, relativeTo: nil)
    if selection != choice {
      for (i, egg) in page.eggs.enumerated() {
        let chosen = page.chosen == i
        let strength: Float = i == choice ? 1 : (chosen ? 0.7 : 0.16)
        let color: V3 = chosen ? [1, 0.73, 0.21] : egg.pigment
        ocean.tint(branches[i], SIMD4(color, strength))
        ocean.tint(shells[i], SIMD4(color, strength))
      }
      selection = choice
    }
    for (id, model) in organisms.enumerated() {
      let phase = t * 1.82 + Float(id) * 1.43
      let node = model.model
      var specimen = Animal(.genesis, .zero)
      specimen.dna = model.dna
      if id == 0 {
        node.position = BroodMesh.parent + V3(0, 0.07 * sin(phase), 0)
        node.scale = V3(repeating: page.crest == nil ? 0.57 : 0.45)
        node.orientation = simd_quatf(angle: .pi + 0.25 * sin(0.45 * phase), axis: [0, 1, 0])
      } else {
        let i = id - 1
        let egg = page.eggs[i]
        let active = i == choice
        let center = BroodMesh.egg(i) + V3(0, (active ? 0.16 : 0) + 0.065 * sin(phase), 0)
        let radius: Float = (0.50 + egg.progress * 0.13) * (active ? 1.17 : 1)
        shells[i].position = center
        shells[i].scale = V3(repeating: radius)
        node.position = center
        node.scale = V3(repeating: radius * (0.36 + 0.14 * egg.progress))
        node.orientation = simd_quatf(angle: 0.36 * sin(0.72 * phase), axis: [0, 1, 0])
        specimen.bend = 0.38 * sin(phase)
        if active {
          for k in 0..<10 {
            let a = Float(k) * 2.399963 + t * 0.74
            let pos = V3(cos(a), 0.28 * sin(t + a), sin(a))
            motes?.add(center + pos * (radius + 0.13), 0.086)
          }
        }
      }
      if changed || ocean.frame % (high ? 2 : 3) == id % (high ? 2 : 3) {
        model.update(specimen, t + Float(id), batch)
      }
    }
    for k in 0..<44 {
      let a = Float(k) * 2.399963 + t * 0.043
      let r = 2.15 + 0.13 * Float(k)
      motes?.add(
        [r * cos(a), -0.85 + 0.5 * sin(t + a), r * sin(a)], 0.044 + 0.024 * sin(2 * t + a))
    }
    motes?.submit(batch)
  }
}
