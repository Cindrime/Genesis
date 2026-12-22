import AVFoundation
import UIKit

@MainActor
final class Synth: NSObject {
  private let engine = AVAudioEngine()
  private var voices = [AVAudioPlayerNode]()
  private var samples = [AVAudioPCMBuffer]()
  private var stems = [AVAudioPlayerNode]()
  private var score = [AVAudioPCMBuffer]()
  private let feedback = UIImpactFeedbackGenerator(style: .medium)
  private let heartbeat = UIImpactFeedbackGenerator(style: .soft)
  private let warningTap = UIImpactFeedbackGenerator(style: .rigid)
  private let warningThump = UIImpactFeedbackGenerator(style: .heavy)
  private var warning: AlarmSequence?
  private var output = AudioOutput()
  var onOutputSuspended: (@MainActor () -> Void)?
  private var mix = Soundscape()
  private var acoustics = AcousticMix()
  private var fieldNodes: [AVAudioPlayerNode] = []
  private var fieldBuffers: [AVAudioPCMBuffer] = []
  #if DEBUG && targetEnvironment(simulator)
    var hydrophoneForCheck: (AcousticMix, Int, Int) {
      (acoustics, fieldBuffers.count, fieldNodes.filter { $0.isPlaying }.count)
    }
  #endif
  private var canStart = false
  private var retryAfter: TimeInterval = 0

  override init() {
    super.init()
    NotificationCenter.default.addObserver(
      self, selector: #selector(sessionChanged(_:)),
      name: AVAudioSession.interruptionNotification, object: nil)
    NotificationCenter.default.addObserver(
      self, selector: #selector(routeChanged(_:)),
      name: AVAudioSession.routeChangeNotification, object: nil)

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
    for _ in WaterVoice.allCases {
      let node = connect(scoreFormat)
      node.volume = 0
      fieldNodes.append(node)
    }
    canStart = true
    // Build samples away from the render thread. All audio graph mutations stay on MainActor.
    let generation = Task.detached(priority: .utility) { ScoreLayer.allCases.map { $0.render() } }
    Task { @MainActor [weak self] in
      let waves = await generation.value
      guard let self else { return }
      self.score = waves.compactMap { Self.makeBuffer($0, format: scoreFormat) }
      // Keep the original score's first-use latency independent of the ambience.
      let field = await Task.detached(priority: .utility) {
        WaterVoice.allCases.map { $0.render() }
      }.value
      self.fieldBuffers = field.compactMap { Self.makeBuffer($0, format: scoreFormat) }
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

  @objc private nonisolated func sessionChanged(_ note: Notification) {
    guard let value = note.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt else { return }
    deliver(
      value == AVAudioSession.InterruptionType.began.rawValue
        ? .interruptionBegan : .interruptionEnded)
  }

  @objc private nonisolated func routeChanged(_ note: Notification) {
    guard let raw = note.userInfo?[AVAudioSessionRouteChangeReasonKey] as? UInt else { return }
    let previous =
      note.userInfo?[AVAudioSessionRouteChangePreviousRouteKey]
      as? AVAudioSessionRouteDescription
    let current = AVAudioSession.sharedInstance().currentRoute
    let removed = raw == AVAudioSession.RouteChangeReason.oldDeviceUnavailable.rawValue
    if AudioOutput.lostOutput(
      previous: previous?.outputs.map(\.uid),
      current: current.outputs.map(\.uid), removal: removed)
    {
      deliver(.deviceLost)
    }
  }

  private nonisolated func deliver(_ event: AudioOutput.Event) {
    DispatchQueue.main.async { [weak self] in self?.suspendIfNeeded(event) }
  }

  private func suspendIfNeeded(_ event: AudioOutput.Event) {
    guard output.receive(event) else { return }
    engine.mainMixerNode.outputVolume = 0
    // Discard all scheduled audio. Only a game pause cancels ongoing haptics,
    // so a muted player can still feel the rest of a titan warning.
    for voice in voices { voice.stop() }
    for stem in stems {
      stem.volume = 0
      stem.stop()
    }
    for node in fieldNodes { node.stop(); node.volume = 0 }
    acoustics = AcousticMix()
    engine.stop()
    onOutputSuspended?()
  }

  func resumeByUser() {
    retryAfter = 0
    output.receive(.play)
  }

  private func cancelWarning() {
    guard warning != nil else { return }
    for sound in [Sound.ancientWarning, .lungeWarning] where voices.indices.contains(sound.rawValue)
    {
      voices[sound.rawValue].stop()
    }
    warning = nil
  }

  private func startIfNeeded(audio: Bool) -> Bool {
    guard canStart, output.allowsPlayback(enabled: audio) else { return false }
    if engine.isRunning { return true }
    let now = ProcessInfo.processInfo.systemUptime
    guard now >= retryAfter else { return false }
    do {
      // Respect Ring/Silent and other apps. No override to speaker on route loss.
      let session = AVAudioSession.sharedInstance()
      if session.category != .ambient { try session.setCategory(.ambient) }
      try session.setActive(true)
      try engine.start()
      engine.mainMixerNode.outputVolume = 1
      return engine.isRunning
    } catch {
      // Do not poll activation from the display link during a call. Pause on the next
      // main-queue turn so an in-progress World.step or screen transition can finish.
      retryAfter = now + 2
      deliver(.activationDenied)
      return false
    }
  }

  func play(_ s: Sound, audio: Bool, haptic: Bool, pan: Float = 0) {
    if let alarm = s.titanAlarm {
      cancelWarning()
      warning = AlarmSequence(alarm)
    }
    if haptic && [.hit, .bite, .molt, .feed].contains(s) {
      feedback.impactOccurred(intensity: s == .feed ? 0.32 : 0.86)
    }
    guard startIfNeeded(audio: audio) else { return }
    let voice = voices[s.rawValue]
    voice.pan = pan
    voice.scheduleBuffer(samples[s.rawValue], at: nil, options: .interrupts)
    if !voice.isPlaying { voice.play() }
  }

  func update(_ world: World, dt: Float, audio: Bool, haptic: Bool, volume: Float) {
    let sea = world.ocean
    if let alert = warning {
      if world.dead || sea.giant?.kind != alert.alarm.titan || sea.giant?.warningProgress == nil
        || alert.finished
      {
        cancelWarning()
      } else if let strength = warning?.advance(dt), haptic {
        let generator = alert.alarm == .ancient ? warningThump : warningTap
        generator.impactOccurred(intensity: CGFloat(strength))
      }
    }
    acoustics.advance(Hydrophone(world), dt: dt)
    let response = mix.update(
      dt: dt, health: world.player.hp, danger: world.threats,
      depth: sea.depth, giant: sea.giant?.pulse ?? 0, stage: world.player.dna.stage,
      transforming: world.player.action == .molt, volume: volume)
    if haptic && warning == nil && response.pulse > 0 {
      heartbeat.impactOccurred(intensity: CGFloat(response.pulse * 0.68))
    }
    guard score.count == ScoreLayer.allCases.count, startIfNeeded(audio: audio) else { return }
    weaveField(volume: volume)
    for layer in ScoreLayer.allCases {
      let i = layer.rawValue
      let player = stems[i]
      if layer == .heart {
        if warning == nil && response.pulse > 0 {
          player.volume = response.pulse * Soundscape.scoreGain
          player.scheduleBuffer(score[i], at: nil, options: .interrupts)
          if !player.isPlaying { player.play() }
        }
      } else {
        player.volume = response.levels[i] * Soundscape.scoreGain * acoustics.duck
        if layer == .hunt { player.pan = acoustics.huntPan }
        if !player.isPlaying {
          player.scheduleBuffer(score[i], at: nil, options: .loops)
          player.play()
        }
      }
    }
  }

  private func weaveField(volume: Float) {
    guard fieldBuffers.count == WaterVoice.allCases.count else { return }
    for layer in WaterVoice.allCases {
      let index = layer.rawValue
      let node = fieldNodes[index]
      if acoustics.gains[index] < 0.001 {
        if node.isPlaying { node.volume = 0; node.stop() }
        continue
      }
      node.pan = acoustics.bearing[index]
      node.volume = acoustics.level(layer, volume: volume)
      if !node.isPlaying {
        node.scheduleBuffer(fieldBuffers[index], at: nil, options: .loops)
        node.play()
      }
    }
  }

  func stop() {
    warning = nil
    for node in voices { node.stop() }
    // Pausing the engine preserves the musical phrase between visits to the lab.
    // Drop any pulse that would otherwise resume after the danger has passed.
    for (i, node) in stems.enumerated() {
      node.volume = 0
      if i == ScoreLayer.heart.rawValue { node.stop() }
    }
    // Retain the current phrase under the paused engine.
    for node in fieldNodes { node.volume = 0 }
    acoustics = AcousticMix()
    engine.pause()
    mix = Soundscape()
  }
}
