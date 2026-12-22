import Foundation

// Reproducible listening edit. Scripted positions and times make every source
// audible without simulating an entire life. This is not a device recording.
let rate = 44100
let length = 30
let hz = 50
let block = rate / hz
let soundtrack = ScoreLayer.allCases.map { $0.render() }
let water = WaterVoice.allCases.map { $0.render() }
let cues: [(Int, Sound)] = [
  (144, .feed), (316, .danger), (425, .bite), (588, .dash), (850, .lungeWarning), (1068, .molt),
]
let cueSamples = cues.map { $0.1.render() }
var sound = Soundscape()
var mix = AcousticMix()
var world = World(seed: 1291)
world.animals = [world.player]
var heartStart = -rate
var pulse: Float = 0
var cueIndex = -1
var cueStart = -rate
var cuePan: Float = 0
var voiceStarts = Array(repeating: -1, count: WaterVoice.allCases.count)
var stereo = [Int16]()
stereo.reserveCapacity(length * rate * 2)
var highest: Float = 0

func pair(_ pan: Float) -> SIMD2<Float> {
  let a = (pan + 1) * (Float.pi / 4)
  return [cos(a), sin(a)]
}

func upsample(_ samples: [Float], frame: Int) -> Float {
  let i = (frame / 2) % samples.count
  if frame.isMultiple(of: 2) { return samples[i] }
  return (samples[i] + samples[(i+1) % samples.count]) * 0.5
}

var lastBed = Array(repeating: SIMD2<Float>.zero, count: 3)
var lastVoices = Array(repeating: SIMD2<Float>.zero, count: water.count)

for frame in 0..<(hz * length) {
  let second = Float(frame) / Float(hz)
  let dt = 1 / Float(hz)
  let n = frame * block
  var sea = Abyss()
  world.clock = 1
  world.animals = [world.player]
  world.animals[0].pos = .zero
  switch second {
  case ..<6:
    sea.depth = 4
    world.clock = 17 + second
  case ..<11:
    sea.depth = 47
    let x = 6 - (second - 6) * 2.4
    world.animals.append(Animal(.stalker, [x, -1.7]))
  case ..<16:
    sea.depth = 87
    world.clock = 52 + second - 13.5
    world.animals[0].pos = [3,0]
  case ..<20.5: sea.depth = 128
  default: sea.depth = 168
  }
  world.abyss = sea
  var scene = Hydrophone(world)
  if (17..<18.5).contains(second) {
    scene.calling = true
    scene.alarm = 1
    scene.titanPan = -0.54
    scene.hazardPan = scene.titanPan
  }
  if second >= 25 {
    scene.onLand = true
    scene.flow = 0.33 * sin((second - 25) * 0.41)
  }
  mix.advance(scene, dt: dt)
  let base = sound.update(dt: dt, health: 100, danger: scene.alarm > 0.35,
    depth: sea.depth, giant: scene.calling ? 1 : 0, stage: 2,
    transforming: false, volume: 1)
  let beds = [ScoreLayer.tide, .glass, .hunt].map {
    pair($0 == .hunt ? mix.huntPan : $0.pan) * (Soundscape.scoreGain * mix.duck * base.levels[$0.rawValue])
  }
  let voices = WaterVoice.allCases.map {
    pair(mix.bearing[$0.rawValue]) * mix.level($0, volume: 1)
  }
  for i in water.indices {
    if mix.gains[i] < 0.001 { voiceStarts[i] = -1 }
    else if voiceStarts[i] == -1 { voiceStarts[i] = n }
  }
  if base.pulse > 0 && !scene.calling {
    pulse = base.pulse * Soundscape.scoreGain
    heartStart = n
  }
  if let j = cues.firstIndex(where: { $0.0 == frame }) {
    cueIndex = j
    cueStart = n
    cuePan = scene.pan(for: cues[j].1)
  }
  for k in 0..<block {
    let fraction = Float(k) / Float(block)
    let tick = n+k
    var sample = SIMD2<Float>.zero
    for i in beds.indices {
      let gain = lastBed[i] + (beds[i] - lastBed[i]) * fraction
      sample += gain * upsample(soundtrack[i], frame: tick)
    }
    for i in water.indices where voiceStarts[i] >= 0 {
      let gain = lastVoices[i] + (voices[i] - lastVoices[i]) * fraction
      sample += gain * upsample(water[i], frame: tick - voiceStarts[i])
    }
    let h = soundtrack[ScoreLayer.heart.rawValue]
    if tick - heartStart < h.count * 2 {
      sample += pair(0) * (pulse * upsample(h, frame: tick-heartStart))
    }
    if cueIndex >= 0 && tick-cueStart < cueSamples[cueIndex].count {
      sample += pair(cuePan) * (cueSamples[cueIndex][tick-cueStart] * Soundscape.effectGain)
    }
    let fade = Float(min(tick, length * rate - tick, rate/4)) / Float(rate/4)
    // Constant +12.04 dB audition trim, identical for every scene.
    sample *= fade * 4
    highest = max(highest, abs(sample.x), abs(sample.y))
    precondition(highest < 1)
    stereo.append(Int16((sample.x * 32767).rounded()).littleEndian)
    stereo.append(Int16((sample.y * 32767).rounded()).littleEndian)
  }
  lastBed = beds
  lastVoices = voices
}

var file = Data()
func tag(_ text: String) { file.append(contentsOf: text.utf8) }
func number<T: FixedWidthInteger>(_ x: T) {
  var bits = x.littleEndian
  withUnsafeBytes(of: &bits) { file.append(contentsOf: $0) }
}
let payload = UInt32(stereo.count * 2)
tag("RIFF"); number(UInt32(36) + payload); tag("WAVEfmt "); number(UInt32(16))
number(UInt16(1)); number(UInt16(2)); number(UInt32(rate)); number(UInt32(rate * 4))
number(UInt16(4)); number(UInt16(16)); tag("data"); number(payload)
stereo.withUnsafeBytes { file.append(contentsOf: $0) }
let destination = CommandLine.arguments.dropFirst().first ?? "Genesis-Hydrophone.wav"
try file.write(to: URL(fileURLWithPath: destination), options: .atomic)
print("PCM stereo \(rate) Hz, \(stereo.count / 2) frames, peak \(highest), \(file.count) bytes")
