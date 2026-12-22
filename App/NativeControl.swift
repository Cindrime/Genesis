#if DEBUG && targetEnvironment(simulator)
  import Metal
  import RealityKit
  import SwiftUI
  import UIKit

  /// Runs in a separate app launch before the ordinary game. Static frames without the
  /// game controller, save slot, audio engine or StoreKit.
  @MainActor struct NativeControl: UIViewRepresentable {
    let mode: String
    static var selected: String? {
      let args = ProcessInfo.processInfo.arguments
      guard let index = args.firstIndex(of: "--native-control"), args.indices.contains(index + 1)
      else { return nil }
      let value = args[index + 1]
      let cases = ["portrait", "empty", "basic", "unlit", "custom", "skin", "lean", "drift", "flat",
                   "spring", "plume", "paired", "menu", "sea", "noBlit", "noDrift", "both"]
      return cases.contains(value) ? value : nil
    }

    func makeUIView(context: Context) -> ARView {
      let directory = URL.documentsDirectory
      let log = directory.appending(path: mode + ".log")
      func record(_ message: String) {
        var text = (try? String(contentsOf: log, encoding: .utf8)) ?? ""
        text += message + "\n"
        try? Data(text.utf8).write(to: log, options: .atomic)
      }
      record("begin")
      let view = ARView(frame: .zero, cameraMode: .nonAR, automaticallyConfigureSession: false)
      record("view")
      view.environment.background = .color(UIColor(red: 0.01, green: 0.05, blue: 0.12, alpha: 1))
      if mode != "basic" { view.renderOptions.insert(.disableMotionBlur) }
      if mode == "portrait" {
        Task { @MainActor in
          do {
            try await NativePortrait.capture(view)
            record("finished")
          } catch { record("error \(error)") }
        }
        return view
      }
      if mode == "lean" {
        view.renderOptions.insert(.disableHDR)
        view.renderOptions.insert(.disableDepthOfField)
        view.renderOptions.insert(.disableGroundingShadows)
      }
      do {
        var ocean: OceanRenderer?
        if ["menu", "sea", "noBlit", "noDrift", "both"].contains(mode) {
          let renderer = try OceanRenderer(view)
          ocean = renderer
          try renderer.draw(World(seed: 71), mode: mode == "sea" ? .swim : .menu,
                            high: true, dt: 1.0 / 60, orbit: 0)
          record("model")
        } else if mode != "empty" {
          let anchor = AnchorEntity(world: .zero)
          let camera = PerspectiveCamera()
          camera.camera.fieldOfViewInDegrees = 49
          anchor.addChild(camera)
          camera.look(at: .zero, from: [0, 3.4, 1.8], relativeTo: nil)
          let model: ModelEntity
          if mode == "basic" || mode == "unlit" {
            let mesh = MeshResource.generatePlane(width: 2, depth: 2)
            if mode == "basic" {
              model = ModelEntity(mesh: mesh, materials: [SimpleMaterial(color: .cyan, isMetallic: false)])
            } else {
              model = ModelEntity(mesh: mesh, materials: [UnlitMaterial(color: .cyan)])
            }
          } else {
            guard let library = MTLCreateSystemDefaultDevice()?.makeDefaultLibrary() else {
              throw OceanRenderer.Failure.noLibrary
            }
            let plane = mode == "custom" || mode == "spring"
            var material = try CustomMaterial(
              surfaceShader: .init(named: mode == "spring" ? "thermalSpring" :
                (plane ? "benthos" : "chromatophore"), in: library),
              lightingModel: .unlit)
            material.custom.value = [0.08, 0.98, 0.86, 0]
            if mode == "drift" || mode == "flat" {
              let name = "titleFilament"
              if mode == "drift" {
                material = try CustomMaterial(
                  surfaceShader: .init(named: name, in: library),
                  geometryModifier: .init(named: "petalDrift", in: library), lightingModel: .unlit)
              } else {
                material = try CustomMaterial(
                  surfaceShader: .init(named: name, in: library), lightingModel: .unlit)
              }
              material.custom.value = [0.08, 0.98, 0.86, 0.3]
              material.blending = .transparent(opacity: 1.0)
              material.faceCulling = .none
              let rosette = TitleGarden.rosette()
              var descriptor = MeshDescriptor()
              descriptor.positions = .init(rosette.vertices.map(\.p))
              descriptor.normals = .init(rosette.vertices.map(\.n))
              descriptor.textureCoordinates = .init(rosette.vertices.map(\.uv))
              descriptor.primitives = .triangles(rosette.indices)
              model = ModelEntity(mesh: try MeshResource.generate(from: [descriptor]), materials: [material])
            } else if mode == "plume" {
              material = try CustomMaterial(
                surfaceShader: .init(named: "halo", in: library), lightingModel: .unlit)
              material.blending = .transparent(opacity: 1.0)
              material.custom.value = [0.57, 0.94, 1, 0]
              let dust = try Plume(136, material: material)
              let batch = PoseBatch(library.device.makeCommandQueue())
              dust.add(.zero, 0.52)
              dust.submit(batch)
              batch.finish()
              model = dust.model
            } else if plane {
              if mode == "spring" { material.blending = .transparent(opacity: 1.0) }
              model = ModelEntity(mesh: .generatePlane(width: 2, depth: 2), materials: [material])
            } else {
              material.blending = .transparent(opacity: 1.0)
              let skin = try Skin(DNA(), true, material, nil)
              if mode == "paired" {
                let floor = try CustomMaterial(
                  surfaceShader: .init(named: "benthos", in: library), lightingModel: .unlit)
                let ground = ModelEntity(mesh: .generatePlane(width: 20, depth: 20), materials: [floor])
                ground.position.y = -2
                anchor.addChild(ground)
              }
              let batch = PoseBatch(mode == "paired" ? library.device.makeCommandQueue() : nil)
              skin.update(World(seed: 71).player, 0.3, batch)
              batch.finish()
              model = skin.model
            }
          }
          anchor.addChild(model)
          record("model")
          view.scene.addAnchor(anchor)
        }
        record("submitted")
        let shot = directory.appending(path: mode + ".jpg")
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) { [weak view, ocean] in
          _ = ocean?.frame
          view?.snapshot(saveToHDR: false) { image in
            guard let bytes = image?.jpegData(compressionQuality: 0.93) else { return }
            try? bytes.write(to: shot, options: .atomic)
          }
        }
      } catch { record("error \(error)") }
      return view
    }
    func updateUIView(_ uiView: ARView, context: Context) {}
  }
#endif
