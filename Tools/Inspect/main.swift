// Orthographic diagnostic rasterizer. Outputs raw RGB24, 1280x480 at 30 Hz.
import Foundation

let width = 1280
let atlas = CommandLine.arguments.contains("--lineage")
let height = atlas ? 680 : 480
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
for frame in 0..<(atlas ? 1 : 180) {
  let time = Float(frame) / 30
  var colors = Array(repeating: V3(4, 17, 33), count: width * height)
  var depth = Array(repeating: Float(-1000), count: width * height)
  for k in forms.indices {
    forms[k].pose(time, .swim, 0, 0.5 * sin(time * 2))
    let mesh = forms[k]
    let yaw = 0.28 * sin(time * 1.6)
    let center =
      atlas
      ? V3(Float(k % 4 * 320 + 160), Float(k / 4 * 340 + 170), 0)
      : V3(Float(k * 320 + 160), 221, 0)
    let scale: Float = atlas ? 60 : Float(70 + k)
    let points = mesh.vertices.map {
      project($0.p, yaw) * scale + center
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
      let ink = atlas && pigment == 0 ? Gene.allCases[k].pigment * 210 : palette[pigment]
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
  var data = [UInt8]()
  data.reserveCapacity(width * height * 3)
  for p in colors {
    for j in 0..<3 { data.append(UInt8(clamping: Int(p[j]))) }
  }
  FileHandle.standardOutput.write(Data(data))
}
