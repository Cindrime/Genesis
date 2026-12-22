#if DEBUG && targetEnvironment(simulator)
  import Metal
  import RealityKit
  import simd
  import UIKit

  /// One live, animated entity. The same Skin, DNA and material as OceanRenderer.
  /// Wait for every snapshot before mutating that mesh again. This is a sequence
  /// sampled on the simulation clock, never a benchmark of wall-clock frame rate.
  @MainActor enum NativePortrait {
    enum Failure: Error { case image, rank, geometry, clipping(Int) }
    static func capture(_ view: ARView) async throws {
      guard let library = MTLCreateSystemDefaultDevice()?.makeDefaultLibrary() else {
        throw OceanRenderer.Failure.noLibrary
      }
      var pigment = try CustomMaterial(
        surfaceShader: .init(named: "chromatophore", in: library), lightingModel: .unlit)
      pigment.custom.value = [0.08, 0.98, 0.86, 0]
      pigment.blending = .transparent(opacity: 1.0)
      let root = AnchorEntity(world: .zero)
      let camera = PerspectiveCamera()
      camera.camera.fieldOfViewInDegrees = 49
      root.addChild(camera)
      let sightline = simd_normalize(V3(0, 3.65, 1.85))
      let up = V3(0, sightline.z, -sightline.y)
      let halfAngle = tan(Float.pi * 49 / 360)
      let folder = URL.documentsDirectory.appending(path: "Portrait")
      try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
      var world = World(seed: 71)
      world.animals = [world.player]
      world.food = []
      world.mass = 300
      world.kills = 5
      let genes: [Gene] = [.fin, .tendril, .volt, .antenna, .fin, .thorn, .repair, .shell, .tendril]
      var body = try Skin(world.player.dna, true, pigment, nil)
      root.addChild(body.model)
      var ledger = "frame,rank,stage,mass,vertices,action\n"
      for frame in 0..<352 {
        let elapsed = Float(frame) / 16
        let block = frame / 32
        if frame % 32 == 0 && (1...genes.count).contains(block) {
          guard world.evolve(genes[block - 1]) else { throw Failure.rank }
          let next = try Skin(world.player.dna, true, pigment, nil)
          next.surface.budding = world.landBuds(in: next.surface.parts)
          guard !next.surface.budding.isEmpty else { throw Failure.geometry }
          root.addChild(next.model)
          body.model.removeFromParent()
          body = next
        }
        if frame == 322 { world.animals[0].play(.bite, 0.55) }
        let hero = world.player
        let drift = 0.42 * sin(elapsed * 0.85)
        let yaw = hero.transforming ? hero.moltAngle(start: 0, drift: drift) : drift
        body.model.orientation = simd_quatf(angle: yaw, axis: [0, 1, 0])
        // The second fin develops long streamers. Pull the camera back
        // during that molt, before the tips swing towards the lower edge.
        let pull = min(1, max(0, elapsed - 10))
        let distance = 4.10 + 1.66 * pull * pull * (3 - 2 * pull)
        camera.look(at: .zero, from: sightline * distance, relativeTo: nil)
        body.model.scale = V3(repeating: 0.87)
        body.surface.physiology = hero.physiology ?? Physiology()
        let batch = PoseBatch(nil)
        body.update(hero, elapsed, batch)
        batch.finish()
        let orientation = body.model.orientation
        let scale = body.model.scale
        for vertex in body.surface.vertices {
          let q = orientation.act(vertex.p * scale)
          let height = (distance - simd_dot(q, sightline)) * halfAngle
          guard abs(simd_dot(q, up)) < 0.90 * height, abs(q.x) < 1.90 * height else {
            throw Failure.clipping(frame)
          }
        }
        if frame == 0 { view.scene.addAnchor(root) }
        try await Task.sleep(nanoseconds: frame == 0 ? 2_000_000_000 : 65_000_000)
        let bytes: Data? = await withCheckedContinuation { continuation in
          view.snapshot(saveToHDR: false) { image in
            continuation.resume(returning: image?.jpegData(compressionQuality: 0.93))
          }
        }
        guard let bytes else { throw Failure.image }
        let file = String(format: "%04d.jpg", frame)
        try bytes.write(to: folder.appending(path: file), options: .atomic)
        ledger += "\(frame),\(hero.dna.total),\(hero.dna.stage),\(world.mass),\(body.surface.vertices.count),\(hero.action)\n"
        if frame % 16 == 0 || frame == 351 {
          try ledger.write(to: folder.appending(path: "poses.csv"), atomically: true, encoding: .utf8)
        }
        world.animals[0].remaining = max(0, hero.remaining - 1.0 / 16)
        if world.player.remaining == 0 { world.animals[0].action = .swim }
      }
      guard world.player.dna.stage == 3 else { throw Failure.rank }
    }
  }
#endif
