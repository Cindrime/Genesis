import Foundation
@testable import GenesisCore

/// Count cyan tissue at the simulator reference resolution before UIKit
/// resampling. A healthy mantle should stay visible after metabolism starts.
@main enum VerifyTissue {
  static func main() {
    var w = World(seed: 2026)
    w.animals = [w.player]
    w.food = []
    let scene = ReferenceScene(640, 296)
    for tick in 1...150 {
      _ = w.step(Input())
      if tick % 15 != 0 { continue }
      scene.render(w, Shot(8.6, 1.03, 0), w.clock)
      let frame = scene.image
      var cyan = 0
      for y in 115..<181 {
        for x in 297..<343 {
          let i = (y * frame.w + x) * 3
          let r = Int(frame.output[i])
          let g = Int(frame.output[i+1])
          let b = Int(frame.output[i+2])
          if r < 94 && g >= 132 && b >= 119 && -8 < g-b && g-b < 51 { cyan += 1 }
        }
      }
      print("Tick", tick, "cyan pixels", cyan)
      precondition(cyan >= 60)
    }
  }
}
