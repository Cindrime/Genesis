import Foundation

let width = 960
let height = 540
let fps = 20
let palette: [V3] = [
  [15, 195, 176], [255, 238, 140], [50, 148, 230], [37, 96, 132], [241, 135, 85], [160, 95, 255],
  [78, 145, 164], [103, 244, 152],
]
let species: [V3] = [
  .zero, [119, 197, 68], [80, 136, 250], [250, 77, 49], [241, 147, 43], [252, 36, 93],
  [180, 61, 237],
]
var hud = """
  [Script Info]
  ScriptType: v4.00+
  PlayResX: 960
  PlayResY: 540
  ScaledBorderAndShadow: yes
  [V4+ Styles]
  Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding
  Style: HUD,DejaVu Sans,20,&H00FFFFFF,&H000000FF,&H900A0802,&H00000000,1,0,0,0,100,100,0,0,1,1,0,7,0,0,0,1
  [Events]
  Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text

  """
var frame = 0
func stamp(_ f: Int) -> String {
  String(format: "0:%02d:%02d.%02d", f / 1200, f / 20 % 60, f % 20 * 5)
}
func label(
  _ str: String, _ x: Int, _ y: Int, _ size: Int, _ align: Int = 7, _ color: String = "FFFFFF"
) {
  hud +=
    "Dialogue: 0,\(stamp(frame)),\(stamp(frame+1)),HUD,,0,0,0,,{\\an\(align)\\pos(\(x),\(y))\\fs\(size)\\c&H\(color)&}\(str)\n"
}
var audio = [Float](repeating: 0, count: 44100 * 90)
let bank = Sound.allCases.map { $0.render() }
func cue(_ s: Sound) {
  let start = frame * 2205
  if start + bank[s.rawValue].count > audio.count {
    audio.append(contentsOf: repeatElement(0, count: 44100 * 30))
  }
  for (j, v) in bank[s.rawValue].enumerated() { audio[start + j] += v * 0.68 }
}
var mix = ReplayMix()
let reefs = Biome.allCases.map(Seascape.colony)
let giants = Titan.allCases.map(Seascape.giant)
let accents: [V3] = [
  [15, 96, 110], [96, 50, 165], [194, 47, 18], [32, 51, 120], [16, 112, 125],
]
let tints: [V3] = [[250, 108, 36], [200, 108, 255], [43, 126, 255], [242, 176, 47]]
var background = [V3]()
for y in 0..<height {
  for x in 0..<width {
    let a = Float(x) * 0.012
    let b = Float(y) * 0.013
    let wave = sin(a * 1.3 + b + 0.9 * sin(a - b * 2) + 0.4 * cos(2 * a + 3 * b))
    let haze = max(0, 1 - abs(a - 5.8) * 0.09 - abs(b - 3.4) * 0.16)
    let light = haze * (0.6 + 0.26 * wave + 0.17 * pow(max(0, cos(a * 3 + b)), 7))
    background.append(V3(3, 10, 26) + V3(2, 62, 68) * light)
  }
}
let backgrounds = accents.map { c in
  background.map { p in V3(2, 7, 19) + c * ((p.y - 7) * 0.008) }
}
var colors = background
var depth = [Float](repeating: -1000, count: width * height)
func disk(_ p: V, _ r: Float, _ ink: V3, _ ring: Bool = false) {
  let lo = max(0, Int(p.x - r))
  let hi = min(width, Int(p.x + r) + 1)
  let top = max(0, Int(p.y - r))
  let bottom = min(height, Int(p.y + r) + 1)
  if lo >= hi || top >= bottom || r < 0.5 { return }
  for y in top..<bottom {
    for x in lo..<hi {
      let d = (V(Float(x), Float(y)) - p).length / r
      if d < 1 {
        let intensity = ring ? max(0, 1 - abs(d - 0.91) * 30) : (1 - d) * (1 - d)
        colors[y * width + x] += ink * intensity
      }
    }
  }
}
func rect(_ x: Int, _ y: Int, _ w: Int, _ h: Int, _ col: V3) {
  for row in y..<y + h { for i in x..<x + w { colors[row * width + i] = col } }
}
func project(_ p: V3, _ yaw: Float) -> V3 {
  let x = cos(yaw) * p.x + sin(yaw) * p.z
  let z = -sin(yaw) * p.x + cos(yaw) * p.z
  return V3(x, z * 0.91 - p.y * 0.415, p.y * 0.91 + z * 0.415)
}
func edge(_ a: V3, _ b: V3) -> Float { a.x * b.y - a.y * b.x }
func draw(
  _ vertices: [Vertex], _ indices: [UInt32], _ yaw: Float, _ scale: Float, _ screen: V, _ kind: Int,
  _ flash: Float,
  _ time: Float, tint: V3? = nil, layer: Float = 0
) {
  let points = vertices.map {
    var p = $0.p
    if layer < 0 {
      p.x += 0.073 * sin(p.z * 4 + time * 3) * p.z
      p.y *= 0.67
    }
    return project(p, yaw) * scale + V3(screen, layer)
  }
  let normals = vertices.map { project($0.n, yaw) }
  for i in stride(from: 0, to: indices.count, by: 3) {
    let ia = Int(indices[i])
    let ib = Int(indices[i + 1])
    let ic = Int(indices[i + 2])
    let a = points[ia]
    let b = points[ib]
    let c = points[ic]
    let ab = b - a
    let ac = c - a
    let area = edge(ab, ac)
    if abs(area) < 0.001 { continue }
    let pigment = Int(vertices[ia].uv.x)
    let texture = vertices[ia].uv
    var base = tint ?? palette[pigment]
    if tint != nil {
      base *= (0.50 + 0.38 * texture.y + 0.42 * pow(abs(sin(texture.y * 9.4 + time * 2)), 8))
    }
    if kind > 0 && pigment != 1 { base = species[kind] * 0.79 + base * 0.21 }
    base += V3(repeating: flash * 80)
    for y in Int(min(a.y, b.y, c.y))...Int(max(a.y, b.y, c.y)) where y >= 0 && y < height {
      for x in Int(min(a.x, b.x, c.x))...Int(max(a.x, b.x, c.x)) where x >= 0 && x < width {
        let diff = V3(Float(x) + 0.5, Float(y) + 0.5, 0) - a
        let u = edge(diff, ac) / area
        let v = edge(ab, diff) / area
        if u < 0 || v < 0 || u + v > 1 { continue }
        let idx = y * width + x
        let z = a.z + u * ab.z + v * ac.z
        if z <= depth[idx] { continue }
        depth[idx] = z
        let n = normals[ia] * (1 - u - v) + normals[ib] * u + normals[ic] * v
        let ring = pow(max(0, 1 - abs(n.z)), 2)
        let lum = 0.46 + 0.4 * abs(n.z) - 0.25 * n.x - 0.18 * n.y + ring
        let uv = vertices[ia].uv * (1 - u - v) + vertices[ib].uv * u + vertices[ic].uv * v
        let rib = cos(uv.y * 34 + sin(uv.x * 22) * 3 + time * 2)
        let tex = 0.23 * pow(max(0, rib), 6) + 0.11 * sin(z * 0.095 + time * 3)
        colors[idx] = base * (lum + tex) + V3(repeating: ring * (layer < 0 ? 14 : 78))
      }
    }
  }
}
var w = World(seed: 2026)
let plan: [Gene] = [.fin, .thorn, .shell, .repair, .tendril, .fin, .volt, .antenna, .veil]
var reached = 0
var meshes = w.animals.map { Anatomy(parts: $0.dna.anatomy(), detailed: $0.kind == .genesis) }
var camera = w.player.pos
var field: Float = 59
var genomes = w.animals.map { $0.dna }
var wake = [V]()
var lastKill = -40
var lastFood = -40
func render(_ molt: Float? = nil) {
  let time = Float(frame) / 20
  let hero = w.player
  camera += (hero.pos - camera) * 0.46
  let z = molt.map { sin(Float.pi * $0) } ?? 0
  let sea = w.ocean
  let zone = sea.biome.rawValue
  field += ((sea.giant == nil ? 59 : 44) - field) * 0.18
  let scale: Float = field + z * 48
  func screen(_ pos: V) -> V {
    let d = (pos - camera) * scale
    return V(480 + d.x, 270 + d.y * 0.87)
  }
  colors = backgrounds[zone]
  depth = Array(repeating: -10000, count: width * height)
  let reef = reefs[zone]
  for i in 0..<62 {
    let a = Float(i) * 2.39996
    let r = sqrt(Float(i) + 0.4) * 3
    let pos = screen(V(cos(a), sin(a)) * r) + V(0, scale * 0.87)
    if pos.x < -160 || pos.x > 1120 || pos.y < -100 || pos.y > 770 { continue }
    draw(
      reef.vertices, reef.indices, a, scale * 0.79, pos, 0, 0, time, tint: accents[zone] * 0.64,
      layer: -8000)
  }
  if let g = sea.giant {
    let titan = giants[g.kind.rawValue]
    let p = screen(g.pos)
    let ink = tints[g.kind.rawValue]
    disk(p, g.radius * scale * 1.65, ink * 0.43)
    draw(
      titan.vertices, titan.indices, g.yaw, scale * g.radius, p, 0, 0, time,
      tint: ink * (0.6 + 0.25 * g.pulse), layer: -2500)
  }
  if molt == nil {
    wake.append(hero.pos)
    if wake.count > 16 { wake.removeFirst() }
  }
  for (j, p) in wake.enumerated() {
    disk(screen(p), scale * 0.53, V3(0, 14, 16) * (Float(j) / 16))
  }
  if let m = molt {
    for k in 0..<92 {
      let angle = Float(k) * 2.399 + m * 4.5
      let r = scale * (1.9 + 0.35 * sin(16 * angle) + max(0, m - 0.65) * 5)
      let delta = V(cos(angle), sin(angle) * 0.87) * r
      disk(screen(hero.pos) + delta, 3 + Float(k % 11), V3(50, 213, 239) * z)
    }
  }
  for k in 0..<330 {
    let t = Float(k)
    let p = V(sin(72 * t) * 25, cos(39 * t) * 25) + w.current(hero.pos) * sin(t + time * 0.4)
    disk(screen(p), 4 + 2 * sin(t), [23, 94, 105])
  }
  for p in World.vents {
    disk(screen(p), scale * 1.66, [183, 9, 36])
    disk(screen(p), scale * 1.6, [145, 30, 51], true)
  }
  for p in w.food where (p - hero.pos).length < sea.sight(for: hero.dna) {
    let loc = screen(p)
    disk(loc, scale * 0.38, [62, 145, 41])
    disk(loc, scale * 0.13, [235, 255, 86])
  }
  for i in w.animals.indices.reversed() {
    var a = w.animals[i]
    if (hero.pos - a.pos).length > sea.sight(for: hero.dna) + 2 { continue }
    let pos = screen(a.pos)
    if pos.x < -190 || pos.x > 1150 || pos.y < -200 || pos.y > 740 { continue }
    let size = a.size * scale
    if i == 0 {
      disk(pos, size * 2.35, [4, 74, 89])
      if let m = molt {
        a.remaining = (1 - m) * a.duration
        a.yaw += 2 * Float.pi * m
      }
      if a.action == .bite || molt != nil {
        disk(pos, scale * a.progress * (a.dna.reach + a.dna[.volt] * 0.81), [72, 152, 224], true)
      }
    }
    if genomes[i] != a.dna {
      genomes[i] = a.dna
      if i != 0 { meshes[i] = Anatomy(parts: a.dna.anatomy(), detailed: false) }
    }
    if i == 0 { meshes[i].grasp = molt == nil ? w.grasp(at: time) : nil }
    meshes[i].injury = a.injury
    meshes[i].pose(time + Float(i), a.action, a.progress, a.bend)
    draw(
      meshes[i].vertices, meshes[i].indices, a.yaw, size, pos, a.kind.rawValue,
      a.action == .hit ? 1 : 0, time)
  }
  label("\(sea.biome.name.uppercased())  ·  \(Int(sea.depth)) M", 480, 52, 15, 8, "F0D8A5")
  if let g = sea.giant { label(g.kind.name.uppercased(), 480, 464, 21, 8, "A9DFFF") }
  rect(26, 41, 151, 6, [15, 42, 63])
  rect(26, 41, Int(hero.hp * 1.5), 6, [255, 85, 127])
  rect(26, 55, 151, 6, [15, 42, 63])
  rect(26, 55, Int(hero.energy * 1.5), 6, [39, 221, 199])
  label("VITA  ·  ENERGIA", 26, 17, 15)
  label(hero.dna.title.uppercased(), 480, 19, 24, 8, "D4FFE1")
  label("BIOMASSA  \(w.mass)     PREDE  \(w.kills)", 933, 20, 19, 9)
  label("G E N E S I S    /    SIMULAZIONE SWIFT", 26, 500, 14, 7, "D1D8A5")
  label(molt != nil ? "MUTAZIONE" : "AUTO   2×", 934, 500, 16, 9)
  if molt != nil {
    label(plan[reached - 1].name.uppercased(), 480, 423, 34, 8, "BBFFC3")
  } else if frame - lastKill < 16 {
    label("PREDA ASSIMILATA", 480, 439, 21, 8, "9AFFEA")
  } else if hero.action == .bite {
    label(hero.dna[.volt] > 0 ? "SCARICA" : "MORSO", 480, 439, 20, 8)
  } else if frame - lastFood < 6 {
    label("+1   BIOMASSA", 480, 439, 18, 8, "8EFFBB")
  }
  var out = [UInt8](repeating: 0, count: colors.count * 3)
  for i in colors.indices {
    let c = colors[i]
    out[i * 3] = UInt8(clamping: Int(c.x))
    out[i * 3 + 1] = UInt8(clamping: Int(c.y))
    out[i * 3 + 2] = UInt8(clamping: Int(c.z))
  }
  out.withUnsafeBytes { FileHandle.standardOutput.write(Data($0)) }
  mix.mix(w, frame, molt != nil, &audio)
  frame += 1
}
for step in 0..<14400 {
  let me = w.player
  var closest = w.food.min { ($0 - me.pos).length < ($1 - me.pos).length }!
  if w.kills < w.requiredKills,
    let prey = w.animals.dropFirst().filter({ $0.hp > 0 && $0.rank < me.rank }).min(by: {
      ($0.pos - me.pos).length < ($1.pos - me.pos).length
    })
  {
    closest = prey.pos
  }
  if me.energy < 10 { closest = w.food.min { ($0 - me.pos).length < ($1 - me.pos).length }! }
  let enemy = w.animals.dropFirst().contains {
    $0.hp > 0 && ($0.pos - me.pos).length < me.dna.reach
  }
  let kills = w.kills
  let events = w.step(
    Input(move: (closest - me.pos).unit, attack: enemy, dash: w.threats && me.energy > 45))
  for sound in events {
    cue(sound)
    if sound == .feed { lastFood = frame }
  }
  if w.kills > kills {
    lastKill = frame
    FileHandle.standardError.write(Data("cattura \(w.kills) @ \(frame)\n".utf8))
  }
  if w.evolve(plan[reached]) {
    reached += 1
    let old = meshes[0].parts
    meshes[0] = Anatomy(parts: w.player.dna.anatomy(), detailed: true)
    for (i, p) in meshes[0].parts.enumerated() where !old.contains(p) {
      meshes[0].budding.insert(i)
    }
    cue(.molt)
    FileHandle.standardError.write(Data("grado \(reached) @ \(frame), passo \(step)\n".utf8))
    let duration = reached == 9 ? 60 : 30
    for j in 0..<duration { render(Float(j) / Float(duration - 1)) }
    if reached == 9 { break }
  }
  if step % 6 == 0 { render() }
  if w.dead { break }
}
precondition(reached == 9 && (w.kills >= 5 || w.mastery.total >= 4))
// Travel with the local current. Stay in each band until its guardian passes.
for target: Float in [44, 85, 123, 164] {
  var observed = 0
  let origin = w.player.pos
  for step in 0..<1300 {
    let a = w.player
    let dive: Float = w.ocean.depth < target ? 1 : 0
    var aim = (origin - a.pos) * 0.18 - w.current(a.pos) / a.dna.speed
    for p in World.vents where (p - a.pos).length < 2 { aim += (a.pos - p).unit }
    if let g = w.ocean.giant, g.kind.hostile {
      let delta = a.pos - g.pos
      if delta.length < g.radius * 1.18 { aim += delta.unit * 0.9 }
    }
    let attack = w.animals.dropFirst().contains { $0.hp > 0 && ($0.pos - a.pos).length < 1.8 }
    let events = w.step(Input(move: aim, attack: attack, dive: dive))
    for sound in events { cue(sound) }
    if w.ocean.giant != nil && w.ocean.biome == Biome(depth: target) {
      if observed == 0 {
        FileHandle.standardError.write(Data("\(w.ocean.biome.name) @ \(frame)\n".utf8))
      }
      observed += 1
    }
    if step % 6 == 0 { render() }
    if observed >= 510 || w.dead { break }
  }
  if w.dead { break }
}
FileHandle.standardError.write(
  Data("Titani \(w.ocean.encounters.count), salute \(w.player.hp), fotogrammi \(frame)\n".utf8))
precondition(w.ocean.encounters.count == 4 && !w.dead)
try hud.write(toFile: "replay.ass", atomically: true, encoding: .utf8)
try audio.prefix(frame * 2205).withUnsafeBytes {
  try Data($0).write(to: URL(fileURLWithPath: "replay.pcm"))
}
