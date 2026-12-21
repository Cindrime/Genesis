// Local Swift CPU work only. This executable never submits a GPU command.
import Dispatch
import Foundation

func sample(_ name: String, _ count: Int, vertices: Int = 0, _ operation: (Int) throws -> Int)
  rethrows
{
  var checksum = 0
  var times = [UInt64]()
  times.reserveCapacity(count)
  for i in 0..<(count + 30) {
    let start = DispatchTime.now().uptimeNanoseconds
    let value = try operation(i)
    let end = DispatchTime.now().uptimeNanoseconds
    checksum &+= value
    if i >= 30 { times.append(end - start) }
  }
  times.sort()
  let middle = times[(count - 1) / 2]
  let tail = times[(count * 95 + 99) / 100 - 1]
  print("\(name),\(vertices),\(count),\(middle),\(tail),\(checksum)")
}

print("operation,vertices,samples,medianNanoseconds,p95Nanoseconds,checksum")
var world = World(seed: 2026)
world.mass = 2000
world.kills = 7
for g in Gene.allCases + Gene.allCases { precondition(world.evolve(g, fins: .jet)) }
precondition(world.imprint == .fin)
let full = world.player.dna.anatomy() + Gene.fin.crown
let original = try Archive.pack(world)
try sample("encode", 300) { _ in try Archive.pack(world).count }
sample("decode", 300) { _ in
  guard let w = Archive.restore(original) else { fatalError("Invalid archive") }
  return w.animals.count + w.player.dna.total
}
sample("worldStep", 600) { i in
  precondition(!world.dead)
  let t = Float(i) / 60
  let events = world.step(Input(move: [cos(t), sin(t)], attack: true))
  return world.tick + events.count
}
sample("buildFull", 120) { i in
  let mesh = Anatomy(parts: full, detailed: true)
  return mesh.indices.count + Int(mesh.vertices[i].p.x * 1000)
}
let sets: [(String, [Tissue], Bool)] = [
  ("hatchling", DNA().anatomy(), true),
  ("frenzyFar", Species.frenzy.genome.anatomy(), false),
  ("frenzyNear", Species.frenzy.genome.anatomy(), true),
  ("apex", full, true),
]
for (name, parts, high) in sets {
  var mesh = Anatomy(parts: parts, detailed: high)
  let n = mesh.vertices.count
  sample(name, 600, vertices: n) { i in
    let t = Float(i) / 60
    mesh.pose(t, .swim, 0, sin(t))
    return Int(mesh.vertices[(i * 37) % n].p.x * 10000)
  }
}

if CommandLine.arguments.contains("--presentation") {
  let file = URL(fileURLWithPath: "Tools/Ascent/ascent-2033.json")
  guard let arrival = Archive.restore(try Data(contentsOf: file)), arrival.seedGuide != nil,
        let gallery = Archive.restore(original) else { fatalError("Missing presentation inputs") }
  var route = [World]()
  var w = arrival
  for _ in 0..<120 {
    route.append(w)
    _ = w.step(Input(dive: -1))
  }
  sample("seedGuide", 12000) { i in
    let arrow = route[i % route.count].seedGuide
    return Int((arrow?.distance ?? 0) * 1000)
  }
  sample("ancestor", 1700) { i in
    let model = gallery.ancestor(i % 17)!
    return model.player.dna.total + (model.imprint?.rawValue ?? 42)
  }
  sample("galleryMesh", 170) { i in
    let model = gallery.ancestor(i % 17)!
    let surface = Anatomy(parts: model.player.dna.anatomy() + (model.imprint?.crown ?? []), detailed: true)
    return surface.indices.count + Int(surface.vertices[i].p.x * 1000)
  }
}
