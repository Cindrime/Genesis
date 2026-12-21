import AVFoundation
import UIKit

@MainActor
final class Synth {
  private let engine = AVAudioEngine()
  private var voices = [AVAudioPlayerNode]()
  private var samples = [AVAudioPCMBuffer]()
  private var stems = [AVAudioPlayerNode]()
  private var score = [AVAudioPCMBuffer]()
  private let feedback = UIImpactFeedbackGenerator(style: .medium)
  private let heartbeat = UIImpactFeedbackGenerator(style: .soft)
  private var mix = Soundscape()
  private var canStart = false
  private var retryAfter: TimeInterval = 0

  init() {
    guard let effectsFormat = AVAudioFormat(standardFormatWithSampleRate: 44100, channels: 1),
      let scoreFormat = AVAudioFormat(
        standardFormatWithSampleRate: Double(ScoreLayer.rate), channels: 1)
    else { return }
    for sound in Sound.allCases {
      guard let buffer = Self.makeBuffer(sound.render(), format: effectsFormat) else { return }
      let player = connect(effectsFormat)
      player.volume = Soundscape.effectGain
      voices.append(player)
      samples.append(buffer)
    }
    for layer in ScoreLayer.allCases {
      let player = connect(scoreFormat)
      player.pan = layer.pan
      player.volume = 0
      stems.append(player)
    }
    canStart = true
    // Build samples away from the render thread. All audio graph mutations stay on MainActor.
    let generation = Task.detached(priority: .utility) { ScoreLayer.allCases.map { $0.render() } }
    Task { @MainActor [weak self] in
      let waves = await generation.value
      guard let self else { return }
      self.score = waves.compactMap { Self.makeBuffer($0, format: scoreFormat) }
    }
  }

  private func connect(_ format: AVAudioFormat) -> AVAudioPlayerNode {
    let player = AVAudioPlayerNode()
    engine.attach(player)
    engine.connect(player, to: engine.mainMixerNode, format: format)
    return player
  }

  private static func makeBuffer(_ values: [Float], format: AVAudioFormat) -> AVAudioPCMBuffer? {
    let n = AVAudioFrameCount(values.count)
    guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: n),
      let data = buffer.floatChannelData?[0]
    else { return nil }
    buffer.frameLength = n
    values.withUnsafeBufferPointer { source in
      if let base = source.baseAddress { data.update(from: base, count: source.count) }
    }
    return buffer
  }

  private func startIfNeeded() -> Bool {
    guard canStart else { return false }
    if engine.isRunning { return true }
    let now = ProcessInfo.processInfo.systemUptime
    guard now >= retryAfter else { return false }
    do {
      try engine.start()
      return engine.isRunning
    } catch {
      retryAfter = now + 2
      return false
    }
  }

  func play(_ s: Sound, audio: Bool, haptic: Bool) {
    if haptic && [.hit, .bite, .molt, .feed].contains(s) {
      feedback.impactOccurred(intensity: s == .feed ? 0.32 : 0.86)
    }
    guard audio, startIfNeeded() else { return }
    let voice = voices[s.rawValue]
    voice.scheduleBuffer(samples[s.rawValue], at: nil, options: .interrupts)
    if !voice.isPlaying { voice.play() }
  }

  func update(_ world: World, dt: Float, audio: Bool, haptic: Bool, volume: Float) {
    let sea = world.ocean
    let response = mix.update(
      dt: dt, health: world.player.hp, danger: world.threats,
      depth: sea.depth, giant: sea.giant?.pulse ?? 0, stage: world.player.dna.stage,
      transforming: world.player.action == .molt, volume: volume)
    if haptic && response.pulse > 0 {
      heartbeat.impactOccurred(intensity: CGFloat(response.pulse * 0.68))
    }
    guard audio, score.count == ScoreLayer.allCases.count, startIfNeeded() else { return }
    for layer in ScoreLayer.allCases {
      let i = layer.rawValue
      let player = stems[i]
      if layer == .heart {
        if response.pulse > 0 {
          player.volume = response.pulse * Soundscape.scoreGain
          player.scheduleBuffer(score[i], at: nil, options: .interrupts)
          if !player.isPlaying { player.play() }
        }
      } else {
        player.volume = response.levels[i] * Soundscape.scoreGain
        if !player.isPlaying {
          player.scheduleBuffer(score[i], at: nil, options: .loops)
          player.play()
        }
      }
    }
  }

  func stop() {
    for node in voices { node.stop() }
    // Pausing the engine preserves the musical phrase between visits to the lab.
    // Drop any pulse that would otherwise resume after the danger has passed.
    for (i, node) in stems.enumerated() {
      node.volume = 0
      if i == ScoreLayer.heart.rawValue { node.stop() }
    }
    engine.pause()
    mix = Soundscape()
  }
}
