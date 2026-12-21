import Foundation

/// CPU reference mix for the 20 fps diagnostic export. The app pans each stem on device.
struct ReplayMix {
  private let waves = ScoreLayer.allCases.map { $0.render() }
  private var controller = Soundscape()
  private var last = SIMD3<Float>.zero
  private var beatOrigin = -44100
  private var beatAmplitude: Float = 0

  private func upsample(_ k: Int, _ frame: Int) -> Float {
    let source = waves[k]
    let i = (frame / 2) % source.count
    if frame % 2 == 0 { return source[i] }
    return (source[i] + source[(i + 1) % source.count]) * 0.5
  }

  mutating func mix(_ world: World, _ frame: Int, _ molt: Bool, _ audio: inout [Float]) {
    let block = 2205
    let start = frame * block
    let end = start + block
    if end > audio.count {
      audio.append(contentsOf: repeatElement(Float(0), count: end - audio.count))
    }
    let sea = world.ocean
    let mix = controller.update(
      dt: 0.05, health: world.player.hp, danger: world.threats,
      depth: sea.depth, giant: sea.giant?.pulse ?? 0, stage: world.player.dna.stage,
      transforming: molt, volume: 0.75)
    if mix.pulse > 0 {
      beatOrigin = start
      beatAmplitude = mix.pulse
    }
    let heart = ScoreLayer.heart.rawValue
    for pos in start..<end {
      let gain = last + (mix.levels - last) * (Float(pos - start + 1) / Float(block))
      var music: Float = 0
      for k in 0..<3 { music += gain[k] * upsample(k, pos) }
      if pos - beatOrigin < waves[heart].count * 2 {
        music += beatAmplitude * upsample(heart, pos - beatOrigin)
      }
      let signal = (audio[pos] + music * Soundscape.scoreGain) * 1.6
      audio[pos] = 0.96 * tanh(signal)
    }
    last = mix.levels
  }
}
