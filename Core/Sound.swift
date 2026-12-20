import Foundation

extension Sound {
  func render() -> [Float] {
    let i = rawValue
    let duration: Double = [0.24, 0.44, 0.22, 0.36, 1.58, 0.9, 2.7][i]
    let f: Double = [530, 135, 190, 88, 215, 132, 76][i]
    let sweep: Double = [1.4, -0.6, -0.75, -0.49, 2.1, 0.28, 0.13][i]
    let n = Int(duration * 44100)
    var data = [Float](repeating: 0, count: n)
    var phase = 0.0
    for k in 0..<Int(n) {
      let t = Double(k) / Double(n)
      phase += 2 * Double.pi * f * (1 + sweep * t) / 44100
      let envelope = sin(t * Double.pi) * (1 - t)
      var sample = sin(phase + 0.38 * sin(phase * 1.52)) + 0.32 * sin(phase * 2.01)
      if self == .hit || self == .dash || self == .bite {
        sample += Double.random(in: -0.32...0.32)
      }
      if self == .molt { sample += sin(phase * 1.5) * 0.45 + sin(phase * 1.25) * 0.5 }
      data[k] = Float(sample * envelope * 0.23)
    }
    return data
  }
}
