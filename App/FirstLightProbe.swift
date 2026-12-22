import RealityKit
import UIKit

@MainActor final class FirstLightProbe {
  private var ticket = UUID()
  private var next: CFTimeInterval = 0
  private var deadline: CFTimeInterval?
  private var busy = false

  func reset() {
    ticket = UUID()
    deadline = nil
    busy = false
    next = 0
  }

  /// Read the non-AR scene alone. The result is discarded immediately, never saved.
  func check(_ view: ARView, now: CFTimeInterval, finish: @escaping @MainActor (Bool) -> Void) {
    guard view.window != nil, view.bounds.width > view.bounds.height else { return }
    guard let deadline else {
      self.deadline = now + 18
      next = now + 0.3
      return
    }
    if now >= deadline {
      reset()
      finish(false)
      return
    }
    guard !busy, now >= next else { return }
    next = now + 0.6
    busy = true
    let token = ticket
    #if DEBUG && targetEnvironment(simulator)
      LaunchTrace.report("First snapshot requested")
    #endif
    view.snapshot(saveToHDR: false) { [weak self] image in
      Task { @MainActor in
        guard let self, self.ticket == token else { return }
        #if DEBUG && targetEnvironment(simulator)
          LaunchTrace.report("First snapshot callback")
        #endif
        self.busy = false
        guard let source = image?.cgImage else { return }
        let w = FirstLight.width, h = FirstLight.height
        var rgba = [UInt8](repeating: 0, count: w * h * 4)
        let rendered = rgba.withUnsafeMutableBytes { bytes -> Bool in
          guard let context = CGContext(
            data: bytes.baseAddress, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4,
            space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
          else { return false }
          context.interpolationQuality = .medium
          context.draw(source, in: CGRect(x: 0, y: 0, width: CGFloat(w), height: CGFloat(h)))
          return true
        }
        if rendered && FirstLight.visible(in: rgba) { finish(true) }
      }
    }
  }
}
