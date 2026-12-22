#if GENESIS_REPLAY || (GENESIS_REFERENCE && targetEnvironment(simulator))
import Foundation

#if GENESIS_REPLAY
@testable import GenesisCore
#endif

extension ReferenceScene {
  private static let rosette = BroodMesh.rosette()
  private static let chorion = BroodMesh.chorion()
  private static let filaments = (0..<FamilyBook.capacity).map { BroodMesh.filament(to: $0) }

  /// Use the same branch, camera and growth curves as FamilyStage. Archived
  /// branches must not borrow the current player's anatomy or wounds.
  func renderFamily(_ world: World, depth: Int, selected: Int, orbit: Float, time: Float) -> Int {
    let ratio = min(2.4, max(1.33, Float(image.w) / Float(image.h)))
    let distance = max(6.45, 11.6 / ratio)
    let target = V3(cos(orbit), 0, -sin(orbit)) * (distance * 0.20 * ratio)
    image.lens = ReferenceLens(image.w, image.h, target, distance, .pi / 3, orbit)
    image.clear([0.07, 0.56, 0.81], time)
    defer { image.finish(time: time) }
    guard let page = world.familyBranch(depth) else { return 0 }
    for i in 0..<FamilyBook.capacity {
      cradle(Self.rosette, BroodMesh.egg(i), 0.66, [0.022, 0.25, 0.32], time)
    }
    let phase = time * 1.82
    specimen(
      -1, page.parent, page.crest, page.crest?.pigment ?? species[0],
      BroodMesh.parent + V3(0, 0.07 * sin(phase), 0), page.crest == nil ? 0.57 : 0.45,
      .pi + 0.25 * sin(0.45 * phase), 0, time)
    for (i, egg) in page.eggs.enumerated() {
      let active = i == selected
      let pulse = phase + Float(i + 1) * 1.43
      let center = BroodMesh.egg(i) + V3(0, (active ? 0.16 : 0) + 0.065 * sin(pulse), 0)
      let radius: Float = (0.50 + egg.progress * 0.13) * (active ? 1.17 : 1)
      let color: RGB = page.chosen == i ? [1, 0.73, 0.21] : egg.pigment
      let ink = color * (active ? 1 : (page.chosen == i ? 0.7 : 0.36))
      cradle(Self.filaments[i], .zero, 1, ink, time)
      specimen(
        -2 - i, egg.dna, nil, egg.dna.specializations.first?.family.pigment ?? egg.pigment,
        center, radius * (0.36 + 0.14 * egg.progress), 0.36 * sin(0.72 * pulse),
        0.38 * sin(pulse), time + Float(i + 1))
      cradle(Self.chorion, center, radius, ink, time, film: true)
      if active {
        for k in 0..<10 {
          let a = Float(k) * 2.399963 + time * 0.74
          let pos = V3(cos(a), 0.28 * sin(time + a), sin(a))
          image.beam(center + pos * (radius + 0.13), 0.086, color)
        }
      }
    }
    return page.eggs.count + 1
  }

  func renderNest(_ world: World, time: Float) -> Int {
    guard let book = world.family, world.ocean.depth < 10,
      (book.nest - world.player.pos).length < world.ocean.sight(for: world.player.dna) + 2
    else { return 0 }
    for i in 0..<FamilyBook.capacity {
      let offset = (BroodMesh.egg(i) - V3(0, 0, 0.94)) * 0.69
      var center = v3(book.nest, -0.5) + offset
      cradle(Self.rosette, center, 0.483, [0.04, 0.26, 0.33], time)
      guard book.eggs.indices.contains(i) else { continue }
      let egg = book.eggs[i]
      center.y = -0.5 + 0.045 * sin(time * 2.4 + Float(i))
      let size = 0.69 * (0.39 + 0.28 * egg.progress)
      cradle(Self.chorion, center, size, egg.pigment, time, film: true)
      image.beam(center, 0.23, egg.pigment * (egg.ripe ? 1 : 0.45))
    }
    return book.eggs.count
  }

  private func cradle(
    _ mesh: Seascape, _ center: V3, _ scale: Float, _ tint: RGB, _ time: Float, film: Bool = false
  ) {
    reserve(mesh.vertices.count)
    for (index, v) in mesh.vertices.enumerated() {
      let rim = sq(1 - sat(abs((v.n * image.lens.dir).sum())))
      let wave = 0.7 + 0.3 * cos(v.uv.y * 12 - time * 3)
      points[index] = ReferenceSample(
        p: image.lens.screen(center + v.p * scale), n: v.n,
        tint: tint * (wave + rim), alpha: film ? 0.035 + rim * 0.85 : 0.76)
    }
    image.triangles(points, mesh.indices, ReferenceMaterial(t: time))
  }

  /// Negative slots keep these cached poses independent of live animals.
  private func specimen(
    _ slot: Int, _ dna: DNA, _ crest: Gene?, _ pigment: RGB, _ center: V3,
    _ size: Float, _ yaw: Float, _ bend: Float, _ time: Float
  ) {
    if genes[slot] != dna || stages[slot] != crest?.rawValue {
      bodies[slot] = Anatomy(parts: dna.anatomy() + (crest?.crown ?? []), detailed: false)
      bodies[slot]?.physiology = Physiology()
      genes[slot] = dna
      stages[slot] = crest?.rawValue
    }
    guard var mesh = bodies.removeValue(forKey: slot) else { return }
    mesh.pose(time, .idle, 0, bend)
    let c = cos(yaw)
    let s = sin(yaw)
    reserve(mesh.vertices.count)
    for (index, v) in mesh.vertices.enumerated() {
      points[index] = ReferenceSample(
        p: image.lens.screen(center + rotate(v.p, c, s) * size),
        n: rotate(v.n, c, s), uv: v.uv, pulse: v.light)
    }
    image.triangles(
      points, mesh.indices, ReferenceMaterial(surface: .skin, ink: pigment, hero: true, t: time))
    bodies[slot] = mesh
  }
}
#endif
