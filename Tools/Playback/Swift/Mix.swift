import Foundation

@testable import GenesisCore

/// Stereo reference mix. All oscillators, effects, stems and pan controls
/// originate from Core. This offline mix has no dependency on AVAudioEngine.
func soundtrack(_ cuts: [Moment]) throws {
  let block = 44100 / Route.rate
  let count = block * cuts.count
  let score = ScoreLayer.allCases.map { $0.render() }
  let voices = WaterVoice.allCases.map { $0.render() }
  let effects = Sound.allCases.map { $0.render() }
  var track = [V](repeating: .zero, count: count)
  var music = Soundscape()
  var ambience = AcousticMix()
  var gains = [V](repeating: .zero, count: score.count + voices.count)
  var pulse = -44100
  var amplitude: Float = 0
  let dt = 1 / Float(Route.rate)
  func pair(_ value: Float, _ bias: Float) -> V {
    V(sqrt(1 - bias), sqrt(1 + bias)) * value
  }
  func value(_ samples: [Float], _ position: Int) -> Float {
    let i = (position / 2) % samples.count
    return position % 2 == 0 ? samples[i] : (samples[i] + samples[(i + 1) % samples.count]) * 0.5
  }
  for (i, c) in cuts.enumerated() {
    let start = i * block
    let w = c.world
    let sea = w.ocean
    let field = Hydrophone(w)
    let mix = music.update(
      dt: dt, health: w.player.hp, danger: w.threats, depth: sea.depth,
      giant: sea.giant?.pulse ?? 0, stage: w.player.dna.stage,
      transforming: w.player.transforming, volume: 0.94)
    ambience.advance(field, dt: dt)
    if mix.pulse > 0 {
      pulse = start
      amplitude = mix.pulse
    }
    for sound in c.cues {
      let pan = pair(0.69, field.pan(for: sound))
      let source = effects[sound.rawValue]
      for j in 0..<min(count - start, source.count) { track[start + j] += pan * source[j] }
    }
    let old = gains
    for layer in ScoreLayer.allCases where layer != .heart {
      let k = layer.rawValue
      let pan = layer == .hunt ? ambience.huntPan : layer.pan
      gains[k] = pair(mix.levels[k] * ambience.duck * Soundscape.scoreGain, pan)
    }
    for layer in WaterVoice.allCases {
      let k = layer.rawValue
      gains[score.count + k] = pair(ambience.level(layer, volume: 0.88), ambience.bearing[k])
    }
    for j in 0..<block {
      let pos = start + j
      let u = Float(j + 1) / Float(block)
      var sound = track[pos]
      for k in gains.indices where k != ScoreLayer.heart.rawValue {
        let volume = old[k] + (gains[k] - old[k]) * u
        if volume.x + volume.y < 0.00002 { continue }
        let samples = k < score.count ? score[k] : voices[k - score.count]
        sound += volume * value(samples, pos)
      }
      let heart = score[ScoreLayer.heart.rawValue]
      if pos - pulse < 2 * heart.count {
        sound += V(repeating: amplitude * value(heart, pos - pulse) * 0.55)
      }
      let envelope = min(sat(Float(pos) / 3900), sat(Float(count - pos) / 25100))
      track[pos] = V(tanh(2.1 * sound.x), tanh(2.1 * sound.y)) * (0.95 * envelope)
    }
  }
  try track.withUnsafeBytes { try Data($0).write(to: URL(fileURLWithPath: "score.pcm")) }
}
/// The text track is built from recorded values and control events. Fixed
/// editorial labels stay distinct from the native HUD on the phone.
func titles(_ cuts: [Moment]) throws {
  var track = """
    [Script Info]
    ScriptType: v4.00+
    PlayResX: 1280
    PlayResY: 720
    ScaledBorderAndShadow: yes
    [V4+ Styles]
    Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding
    Style: UI,DejaVu Sans,24,&H00FFFFFF,&H000000FF,&H900A0802,&H88050000,0,0,0,0,100,100,0,0,1,1.1,0,7,0,0,0,1
    [Events]
    Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text

    """
  let total = cuts.count
  let teal = "C9FF78"
  let amber = "67D9FF"
  let frost = "FFF7EC"
  func stamp(_ frame: Int) -> String {
    let cs = (frame * 100 + Route.rate / 2) / Route.rate
    return String(format: "0:%02d:%02d.%02d", cs / 6000, cs / 100 % 60, cs % 100)
  }
  func line(
    _ a: Int, _ b: Int, _ x: Int, _ y: Int, _ string: String, _ size: Int, _ ink: String,
    align: Int = 7, heavy: Bool = false, space: Float = 0, layer: Int = 1, style: String = ""
  ) {
    let weight = heavy ? 1 : 0
    let override =
      "\\an\(align)\\pos(\(x),\(y))\\fs\(size)\\b\(weight)\\fsp\(space)\\c&H\(ink)&\(style)"
    track += "Dialogue: \(layer),\(stamp(a)),\(stamp(b)),UI,,0,0,0,,{\(override)}\(string)\n"
  }
  func bar(
    _ a: Int, _ b: Int, _ x: Int, _ y: Int, _ width: Int, _ height: Int, _ ink: String,
    _ layer: Int = 0
  ) {
    guard width > 0 else { return }
    let path = "m 0 0 l \(width) 0 \(width) \(height) 0 \(height)"
    line(a, b, x, y, path, 12, ink, layer: layer, style: "\\bord0\\p1")
  }
  line(
    0, total, 1234, 679, "REPLAY CPU    /    SWIFT CORE", 18, "FFF0CF", align: 3, heavy: true,
    space: 1.75)
  line(3, 104, 75, 279, "GENESIS", 82, frost, heavy: true, space: 9.8, style: "\\fad(550,500)")
  line(
    10, 104, 81, 372, "ARTIFICIAL EVOLUTION", 23, teal, heavy: true, space: 5.7,
    style: "\\fad(420,500)")
  line(104, total - 72, 46, 34, "GENESIS", 25, frost, heavy: true, space: 4)
  line(104, total - 72, 47, 63, "ARTIFICIAL EVOLUTION", 13, teal, space: 1.8)
  for i in stride(from: 104, to: total - 72, by: 4) {
    let c = cuts[i]
    let w = c.world
    let j = min(total - 72, i + 4)
    let ink = w.onLand ? amber : teal
    let health = max(0, min(100, Int(w.player.hp.rounded())))
    let energy = max(0, min(100, Int(w.player.energy.rounded())))
    let readout =
      w.shore.map { "OSSIGENO   \(Int($0.oxygen))%" }
      ?? "\(w.ocean.biome.name.uppercased())    /    \(Int(w.ocean.depth)) m"
    line(i, j, 640, 35, readout, 20, ink, align: 8, heavy: true, space: 1.1)
    line(
      i, j, 640, 62, "BIOMASSA   \(w.mass)      PREDE   \(w.kills)", 16, frost, align: 8, space: 0.6
    )
    line(i, j, 1030, 34, "VITA", 17, frost, heavy: true)
    line(i, j, 1030, 60, "ENERGIA", 17, frost, heavy: true)
    bar(i, j, 1130, 41, 104, 5, "443323")
    bar(i, j, 1130, 67, 104, 5, "443323")
    bar(i, j, 1130, 41, 104 * health / 100, 5, "9055FF", 1)
    bar(i, j, 1130, 67, 104 * energy / 100, 5, teal, 1)
  }

  func caption(_ first: Int, _ end: Int, _ context: String, _ title: String, _ land: Bool = false) {
    guard end > first else { return }
    let fade = "\\fad(130,150)"
    line(
      first, end, 46, 604, context, 19, land ? amber : teal, heavy: true, space: 2.5, style: fade)
    line(first, end, 44, 632, title, 38, frost, heavy: true, style: fade)
  }
  func start(_ n: Int) -> Int { cuts.firstIndex(where: { $0.chapter == n })! }
  caption(104, 183, "01   /   ADATTAMENTO", "Le prime pinne")
  caption(183, start(1), "02   /   CATTURA", "La presa dei tentacoli")
  caption(start(1), start(2), "03   /   PREDOMINIO", "Scarica bioelettrica")
  caption(start(2), start(3), "04   /   APICE", "Nuovi organi sensoriali")
  caption(start(3), start(4), "05   /   SIMBIOSI", "Madre delle Spore")
  caption(start(4), start(5), "06   /   VORTICE", "Leviatano")
  caption(start(5), start(6), "07   /   AGGUATO", "Divoratore Abissale")
  caption(start(6), start(7), "08   /   QUARTO INNESTO", "L’Antico")
  caption(start(7), start(8), "09   /   RISALITA", "Ritorno alla Culla")
  let lungs = cuts.firstIndex(where: { $0.world.shore?.adaptation == 1 })!
  let legs = cuts.firstIndex(where: { $0.world.shore?.adaptation == 2 })!
  let bones = cuts.firstIndex(where: { $0.world.shore?.adaptation == 3 })!
  let won = cuts.firstIndex(where: { $0.world.shore?.alphaDefeated == true })!
  caption(start(8), lungs, "10   /   EMERSIONE", "Oltre la superficie", true)
  caption(lungs, legs, "11   /   POLMONI", "Il primo respiro", true)
  caption(legs, bones, "12   /   ARTI", "I primi passi", true)
  caption(bones, won, "13   /   SCHELETRO", "La sfida del nido", true)
  caption(won, total - 72, "14   /   TERRITORIO", "Difesa del nido", true)
  line(
    total - 69, total - 4, 70, 275, "GENESIS", 74, frost, heavy: true, space: 8,
    style: "\\fad(240,360)")
  line(
    total - 67, total - 4, 74, 360, "NUOVA COLONIA", 26, amber, heavy: true, space: 5.7,
    style: "\\fad(270,350)")
  line(
    total - 63, total - 4, 75, 414, "4 INNESTI    /    3 ADATTAMENTI TERRESTRI", 16, frost,
    space: 1.55, style: "\\fad(270,350)")
  try track.write(toFile: "story.ass", atomically: true, encoding: .utf8)
}
