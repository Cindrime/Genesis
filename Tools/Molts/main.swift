import Foundation

// Verify every single-rank transition, including both branches of the second fin.
// The order of organs is immaterial for inheritance. Multiplicity still matters.
var bodies = [DNA: [Tissue]]()
for number in 0..<6561 {
  var dna = DNA()
  var code = number
  for gene in Gene.allCases {
    dna.ranks[gene.rawValue] = code % 3
    code /= 3
  }
  if dna[.fin] == 2 {
    for fin in FinPath.allCases {
      dna.finPath = fin
      bodies[dna] = dna.anatomy()
    }
  } else {
    bodies[dna] = dna.anatomy()
  }
}
precondition(bodies.count == 8748)

var unique = [Tissue]()
var transitions = [Int](repeating: 0, count: 16)
var additions = transitions
func include(_ part: Tissue) {
  if !unique.contains(part) { unique.append(part) }
}
for (old, before) in bodies {
  for gene in Gene.allCases where old[gene] < 2 {
    let branching = gene == .fin && old[.fin] == 1
    for fin in branching ? FinPath.allCases : [.jet] {
      var new = old
      new.ranks[gene.rawValue] += 1
      if branching { new.finPath = fin }
      guard let after = bodies[new] else { fatalError("Unknown genome") }
      var inherited = after
      for part in before {
        guard let i = inherited.firstIndex(of: part) else { fatalError("Lost \(part) in \(new)") }
        inherited.remove(at: i)
      }
      precondition(!inherited.isEmpty, "Unchanged shape on \(gene)")
      precondition(inherited == after.filter { !before.contains($0) }, "Ambiguous graft")
      inherited.forEach(include)
      transitions[old.total] += 1
      additions[old.total] += inherited.count
    }
  }
}
for gene in Gene.allCases { gene.crown.forEach(include) }
precondition(transitions.reduce(0, +) == 47385)
print("rank,transitions,addedTissues")
for i in transitions.indices { print("\(i + 1),\(transitions[i]),\(additions[i])") }

// Sweep the whole animation for each distinct graft. Compare against a fully
// grown reference at the same time and action, isolating growth from breathing.
var poses = 0
for part in unique {
  for high in [false, true] {
    var bud = Anatomy(parts: [part], detailed: high)
    var grown = bud
    bud.budding = [0]
    for i in 0...96 {
      let u = Float(i) / 96
      let time = Float(i) / 60
      bud.pose(time, .molt, u, 0)
      grown.pose(time, .molt, u, 0)
      poses += 1
      precondition(bud.vertices[0].p == grown.vertices[0].p, "Moving root of \(part)")
      var span: Float = 0
      for (a, b) in zip(bud.vertices, grown.vertices) {
        let d = a.p - bud.vertices[0].p
        span = max(span, (d * d).sum())
        precondition((a.p * a.p).sum().isFinite && abs((a.n * a.n).sum() - 1) < 0.001)
        if u >= 0.8 { precondition(a.p == b.p, "Incomplete growth") }
      }
      if i == 0 { precondition(span < 0.05 * 0.05, "Detached bud \(part)") }
    }
  }
}
FileHandle.standardError.write(Data("\(unique.count) grafts, \(poses) sampled poses passed.\n".utf8))
