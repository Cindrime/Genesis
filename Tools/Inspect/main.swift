// Orthographic diagnostic rasterizer. Outputs raw RGB24, 1280x480 at 30 Hz.
import Foundation

let width = 1280
let crowns = CommandLine.arguments.contains("--crowns")
let atlas = crowns || CommandLine.arguments.contains("--lineage")
let sequence = CommandLine.arguments.contains("--grasp")
let height = sequence ? 720 : atlas ? 680 : 480
var dna = DNA()
var forms = [Anatomy]()
for level in 0...9 {
  if [0, 1, 5, 9].contains(level) { forms.append(Anatomy(parts: dna.anatomy(), detailed: true)) }
  if level < 9 {
    let g: [Gene] = [.fin, .tendril, .shell, .volt, .antenna, .veil, .repair, .thorn, .fin]
    dna.ranks[g[level].rawValue] += 1
  }
}
if atlas {
  dna.ranks = Array(repeating: 2, count: 8)
  dna.finPath = .jet
  forms = Gene.allCases.map { Anatomy(parts: dna.anatomy() + $0.crown, detailed: true) }
}
if crowns {
  // Eight otherwise identical organisms progress from rank fifteen to sixteen.
  for (i, founding) in Gene.allCases.enumerated() {
    var world = World(seed: 2026)
    world.mass = 2000
    world.kills = 7
    let plan = [founding] + Gene.allCases.filter { $0 != founding } + Gene.allCases
    for g in plan.dropLast() { precondition(world.evolve(g)) }
    let old = world.player.dna.anatomy()
    precondition(world.evolve(.repair))
    precondition(world.imprint == founding && world.player.dna == dna)
    for (index, tissue) in forms[i].parts.enumerated() where !old.contains(tissue) {
      forms[i].budding.insert(index)
    }
  }
}
var scenarios = [World]()
if sequence {
  forms.removeAll()
  for d: V in [[0.08, -1.89], [1.84, -0.23], [0.44, 1.8]] {
    var w = World(seed: 6)
    w.animals = [w.player, Animal(.stalker, d)]
    w.food = []
    w.animals[0].dna.ranks = [0, 2, 0, 0, 0, 0, 0, 0]
    w.animals[1].yaw = -0.75
    w.animals[1].cooldown = 1
    w.attack(0)
    precondition(w.heldPrey?.index == 1)
    scenarios.append(w)
    for _ in 0..<2 {
      for a in w.animals { forms.append(Anatomy(parts: a.dna.anatomy(), detailed: true)) }
    }
  }
}
let palette: [V3] = [
  [15, 170, 182], [255, 238, 140], [50, 118, 219], [37, 96, 132], [241, 112, 71], [160, 95, 255],
  [78, 145, 164], [103, 244, 152],
]
func project(_ p: V3, _ yaw: Float) -> V3 {
  let x = cos(yaw) * p.x + sin(yaw) * p.z
  let z = -sin(yaw) * p.x + cos(yaw) * p.z
  return V3(x, z * 0.91 - p.y * 0.415, p.y * 0.91 + z * 0.415)
}
func edge(_ a: V3, _ b: V3) -> Float { a.x * b.y - a.y * b.x }
for frame in 0..<(sequence ? 24 : crowns ? 210 : atlas ? 1 : 180) {
  let time = Float(frame) / (sequence || crowns ? 60 : 30)
  var colors = Array(repeating: V3(4, 17, 33), count: width * height)
  var depth = Array(repeating: Float(-1000), count: width * height)
  for k in forms.indices {
    var yaw = 0.28 * sin(time * 1.6)
    var center =
      atlas
      ? V3(Float(k % 4 * 320 + 160), Float(k / 4 * 340 + 170), 0)
      : V3(Float(k * 320 + 160), 221, 0)
    var scale: Float = atlas ? 60 : Float(70 + k)
    if sequence {
      let w = scenarios[k / 4]
      let a = w.animals[k % 2]
      yaw = a.yaw
      let p = a.pos - (w.player.pos + w.animals[1].pos) * 0.5
      let y = 0.09 * sin(2 * time + Float(k % 2))
      center =
        V3(Float(k / 4) * 426 + 213, k % 4 >= 2 ? 540 : 180, 0) + project([p.x, y, p.y], 0) * 69
      scale = a.size * 69
      forms[k].grasp = k % 4 == 2 ? w.grasp(at: time) : nil
      forms[k].pose(time + Float(k % 2), a.action, a.progress, a.bend)
    } else if crowns {
      let progress = min(1, time / 1.6)
      yaw = 0.21 * sin(time * 2.4)
      scale = 55
      forms[k].pose(time, progress < 1 ? .molt : .swim, progress, 0)
    } else {
      forms[k].pose(time, .swim, 0, 0.5 * sin(time * 2))
    }
    let mesh = forms[k]
    let points = mesh.vertices.map {
      let p = project($0.p, yaw) * scale + center
      if crowns {
        precondition(abs(p.x - center.x) < 160 && abs(p.y - center.y) < 170)
      }
      return p
    }
    let normals = mesh.vertices.map { project($0.n, yaw) }
    for i in stride(from: 0, to: mesh.indices.count, by: 3) {
      let ia = Int(mesh.indices[i])
      let ib = Int(mesh.indices[i + 1])
      let ic = Int(mesh.indices[i + 2])
      let a = points[ia]
      let b = points[ib]
      let c = points[ic]
      let ab = b - a
      let ac = c - a
      let area = edge(ab, ac)
      if abs(area) < 0.001 { continue }
      let pigment = Int(mesh.vertices[ia].uv.x)
      var ink = atlas && pigment == 0 ? Gene.allCases[k].pigment * 210 : palette[pigment]
      if sequence && k % 2 == 1 { ink = ink * 0.35 + V3(180, 58, 18) }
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
          let tex = 0.1 * sin(z * 0.33 + time * 3)
          colors[idx] = ink * (lum + tex) + V3(repeating: ring * 78)
        }
      }
    }
  }
  if sequence {
    for index in scenarios.indices { _ = scenarios[index].step(Input()) }
  }
  var data = [UInt8]()
  data.reserveCapacity(width * height * 3)
  for p in colors {
    for j in 0..<3 { data.append(UInt8(clamping: Int(p[j]))) }
  }
  try FileHandle.standardOutput.write(contentsOf: Data(data))
}
