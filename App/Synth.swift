import AVFoundation
import UIKit

@MainActor
final class Synth {
  private let engine = AVAudioEngine()
  private var voices = [AVAudioPlayerNode]()
  private var samples = [AVAudioPCMBuffer]()
  private let feedback = UIImpactFeedbackGenerator(style: .medium)
  init() {
    guard let format = AVAudioFormat(standardFormatWithSampleRate: 44100, channels: 1) else {
      return
    }
    for sound in Sound.allCases {
      let voice = AVAudioPlayerNode()
      engine.attach(voice)
      engine.connect(voice, to: engine.mainMixerNode, format: format)
      let waveform = sound.render()
      let n = AVAudioFrameCount(waveform.count)
      guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: n),
        let data = buffer.floatChannelData?[0]
      else { return }
      buffer.frameLength = n
      waveform.withUnsafeBufferPointer { source in
        if let base = source.baseAddress { data.update(from: base, count: source.count) }
      }
      samples.append(buffer)
      voices.append(voice)
    }
  }
  func play(_ s: Sound, audio: Bool, haptic: Bool) {
    if haptic && [.hit, .bite, .molt, .feed].contains(s) {
      feedback.impactOccurred(intensity: s == .feed ? 0.32 : 0.86)
    }
    guard audio, voices.indices.contains(s.rawValue) else { return }
    if !engine.isRunning { try? engine.start() }
    guard engine.isRunning else { return }
    let voice = voices[s.rawValue]
    voice.scheduleBuffer(samples[s.rawValue], at: nil, options: .interrupts)
    voice.play()
  }
  func stop() { engine.pause() }
}
