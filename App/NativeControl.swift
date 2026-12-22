#if DEBUG && targetEnvironment(simulator)
  import Metal
  import RealityKit
  import SwiftUI
  import UIKit

  /// Runs in a separate app launch before the ordinary game. No save slot,
  /// audio engine, StoreKit, controller or moving mesh in these controls.
  @MainActor struct NativeControl: UIViewRepresentable {
    let mode: String
    static var selected: String? {
      let args = ProcessInfo.processInfo.arguments
      guard let index = args.firstIndex(of: "--native-control"), args.indices.contains(index + 1)
      else { return nil }
      let value = args[index + 1]
      return ["empty", "basic", "unlit", "custom", "skin", "lean"].contains(value) ? value : nil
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
      if mode == "lean" {
        view.renderOptions.insert(.disableHDR)
        view.renderOptions.insert(.disableDepthOfField)
        view.renderOptions.insert(.disableGroundingShadows)
      }
      do {
        if mode != "empty" {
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
            let plane = mode == "custom"
            var material = try CustomMaterial(
              surfaceShader: .init(named: plane ? "benthos" : "chromatophore", in: library),
              lightingModel: .unlit)
            material.custom.value = [0.08, 0.98, 0.86, 0]
            if plane {
              model = ModelEntity(mesh: .generatePlane(width: 2, depth: 2), materials: [material])
            } else {
              material.blending = .transparent(opacity: 1.0)
              let skin = try Skin(DNA(), true, material, nil)
              let batch = PoseBatch(nil)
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
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) { [weak view] in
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
