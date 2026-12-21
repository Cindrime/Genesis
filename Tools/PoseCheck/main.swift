import Foundation

// Each record describes a single mesh. Serialize Float.bitPattern rather than
// the raw Vertex stride, which includes undefined padding for SIMD3<Float>.
private func emit(_ mesh: Anatomy, _ initialIndices: [UInt32], _ name: String, first: Bool) {
  precondition(mesh.indices == initialIndices, "Topology changed during \(name)")
  let count = mesh.vertices.count
  let header = "\(name) \(count) \(first ? initialIndices.count : 0)\n"
  let output = FileHandle.standardOutput
  output.write(Data(header.utf8))
  var words = [UInt32]()
  words.reserveCapacity(count * 8)
  for v in mesh.vertices {
    for f in [v.p.x, v.p.y, v.p.z, v.n.x, v.n.y, v.n.z, v.uv.x, v.uv.y] {
      precondition(f.isFinite, "Nonfinite component during \(name)")
      words.append(f.bitPattern.littleEndian)
    }
  }
  words.withUnsafeBytes { output.write(Data($0)) }
  if first {
    precondition(!initialIndices.isEmpty && initialIndices.count % 3 == 0)
    precondition(initialIndices.allSatisfy { Int($0) < count })
    initialIndices.map { $0.littleEndian }.withUnsafeBytes { output.write(Data($0)) }
  }
}

/// Anatomy stores spring state between samples. A single body experiences
/// all nine motions without resetting the arrays between calls.
private struct Sample {
  let motion: Motion
  let progress, dt, bend, injury: Float
  let reach: Float?

  init(
    _ motion: Motion, _ progress: Float, _ dt: Float, _ bend: Float,
    injury: Float = 0, reach: Float? = nil
  ) {
    self.motion = motion
    self.progress = progress
    self.dt = dt
    self.bend = bend
    self.injury = injury
    self.reach = reach
  }
}

private let script: [Sample] = [
  Sample(.molt, 0, 0, 0), Sample(.molt, 0.41, 0.656, 0.1),
  Sample(.molt, 0.8, 0.624, 0), Sample(.molt, 1, 0.32, 0),
  Sample(.idle, 0, 1 / 60, 0), Sample(.idle, 0.78, 1 / 60, 0.1),
  Sample(.swim, 0, 1 / 120, 0.14), Sample(.swim, 0.15, 1 / 60, 0.35),
  Sample(.swim, 0.65, 1 / 30, 0.81), Sample(.swim, 1, 1 / 15, 1),
  Sample(.dash, 0.5, 1 / 60, -1), Sample(.escape, 0.6, 1 / 30, -0.23),
  Sample(.bite, 0.12, 1 / 60, -0.8, reach: 0.24),
  Sample(.bite, 0.49, 1 / 15, 0.6, reach: 0.16),
  Sample(.bite, 0.75, 1 / 15, 0.02, reach: 0.08),
  Sample(.bite, 0.9, 1 / 20, 0, reach: 0.03),
  Sample(.feed, 0.35, 1 / 60, 0.3), Sample(.feed, 0.75, 1 / 30, -0.4),
  Sample(.hit, 0.1, 1 / 60, 1, injury: 0.25), Sample(.hit, 0.5, 1 / 15, -1, injury: 1),
  Sample(.escape, 0.4, 1 / 30, 0.7, injury: 1), Sample(.swim, 0.6, 1 / 60, 0.28, injury: 0.52),
  // Duplicate render, rewind and a long gap must settle the spring state.
  Sample(.swim, 0.6, 0, 0.28, injury: 0.52), Sample(.swim, 0.48, -0.05, 0.27, injury: 0.42),
  Sample(.idle, 1, 0.18, 0), Sample(.death, 0.2, 1 / 60, 0),
  Sample(.death, 0.74, 1 / 30, 0), Sample(.death, 1, 1 / 60, 0),
]

private func exercise(_ w: World, label: String) {
  let a = w.player
  let tissues = a.dna.anatomy() + (w.imprint?.crown ?? [])
  let buds = w.growingParts(in: tissues)
  if !w.history.isEmpty { precondition(!buds.isEmpty) }
  for detail in [false, true] {
    var mesh = Anatomy(parts: tissues, detailed: detail)
    let id = "\(label)/stage\(a.dna.stage)/rank\(a.dna.total)/\(detail ? "high" : "low")"
    let indices = mesh.indices
    emit(mesh, indices, id + "/initial", first: true)
    mesh.budding = buds
    var time: Float = 0.125
    for (i, s) in script.enumerated() {
      time += s.dt
      mesh.injury = s.injury
      mesh.grasp = nil
      if let remaining = s.reach, a.dna[.tendril] > 0 {
        // Switch side, front/back and the near/far arm. The last sample
        // also exercises slack at the limit of reach.
        let side: Float = i.isMultiple(of: 2) ? 1 : -1
        let z: Float = detail ? 1.18 : -1.18
        let x: Float = remaining < 0.04 ? 2.45 : 0.62
        var prey = Animal(.stalker, a.pos + a.size * V(side * x, z))
        prey.yaw = side * 0.49
        mesh.grasp = Grasp(
          index: 1, hunter: a, prey: prey, height: side * 0.12, remaining: remaining)
      }
      mesh.pose(time, s.motion, s.progress, s.bend)
      emit(mesh, indices, id + "/\(i)-\(s.motion)", first: false)
    }
  }
}

precondition(Set(script.map(\.motion)) == Set(Motion.allCases))
func specimen() -> World {
  var w = World(seed: 2026)
  w.mass = 10000
  w.kills = 10
  return w
}
exercise(specimen(), label: "origin")
let order: [Gene] = [
  .tendril, .fin, .fin, .shell, .volt, .veil, .antenna, .repair, .thorn,
  .tendril, .shell, .volt, .veil, .antenna, .repair, .thorn,
]
for path in FinPath.allCases {
  var w = specimen()
  for gene in order.dropLast() {
    precondition(w.evolve(gene, fins: path))
    exercise(w, label: "line-\(path)")
  }
}
for gene in Gene.allCases {
  var w = specimen()
  for next in [gene] + Gene.allCases.filter({ $0 != gene }) + Gene.allCases {
    precondition(w.evolve(next, fins: gene.rawValue.isMultiple(of: 2) ? .jet : .sail))
  }
  precondition(w.imprint == gene)
  exercise(w, label: "crown-\(gene)")
}
for species in Species.allCases where species != .genesis {
  var w = specimen()
  w.animals[0] = Animal(species, .zero)
  exercise(w, label: "fauna-\(species)")
}
