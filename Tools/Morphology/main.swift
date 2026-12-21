import Foundation

// Exhaust the two fin paths and every allocation of the 16 mutation ranks.
// Exercise the same +/-4 local bounds used for RealityKit LowLevelMesh culling.
struct MorphologyCount {
  var forms = 0, poses = 0, maxVertices = 0, maxTriangles = 0
  var maximum: Float = 0

  mutating func inspect(_ dna: DNA, detailed: Bool) {
    var mesh = Anatomy(parts: dna.anatomy(), detailed: detailed)
    let vertices = mesh.vertices.count
    precondition(mesh.indices.count % 3 == 0 && !mesh.indices.isEmpty)
    precondition(mesh.indices.allSatisfy { Int($0) < vertices })
    maxVertices = max(maxVertices, vertices)
    maxTriangles = max(maxTriangles, mesh.indices.count / 3)
    forms += 1
    mesh.budding = Set(mesh.parts.indices.filter { mesh.parts[$0].organ == .fin })
    for action in Motion.allCases {
      mesh.injury = action == .hit ? 1 : 0
      let time = Float(forms % 97) * 0.13 + Float(action.rawValue) / 30
      mesh.pose(time, action, 0.5, action.rawValue.isMultiple(of: 2) ? -1 : 1)
      poses += 1
      precondition(mesh.vertices.count == vertices)
      for v in mesh.vertices {
        let span = max(abs(v.p.x), abs(v.p.y), abs(v.p.z))
        let square = (v.n * v.n).sum()
        guard v.p.x.isFinite && v.p.y.isFinite && v.p.z.isFinite && span <= 4,
          abs(square - 1) < 0.001, (0...7.39).contains(v.uv.x), (0...1).contains(v.uv.y)
        else { fatalError("Invalid vertex \(v) in \(dna), action \(action), detail \(detailed)") }
        maximum = max(maximum, span)
      }
    }
  }
}

print("detail,genomes,poses,maxVertices,maxTriangles,maxAbsoluteCoordinate")
for detailed in [false, true] {
  var census = MorphologyCount()
  let count = Gene.allCases.reduce(1) { n, _ in n * 3 }
  for code in 0..<count {
    var dna = DNA()
    var state = code
    for g in Gene.allCases {
      dna.ranks[g.rawValue] = state % 3
      state /= 3
    }
    if dna[.fin] == 2 {
      for path in FinPath.allCases {
        dna.finPath = path
        census.inspect(dna, detailed: detailed)
      }
    } else {
      census.inspect(dna, detailed: detailed)
    }
  }
  precondition(census.forms == 8748 && census.poses == census.forms * 9)
  print(
    "\(detailed),\(census.forms),\(census.poses),\(census.maxVertices),\(census.maxTriangles),\(census.maximum)"
  )
}
