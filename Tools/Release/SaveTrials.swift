import Foundation

// Local microbenchmark and real-file round trips. No Documents directory access.
@main
struct SaveTrials {
  static func main() throws {
    let fs = FileManager.default
    let dir = fs.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try fs.createDirectory(at: dir, withIntermediateDirectories: false)
    defer { try? fs.removeItem(at: dir) }
    let file = dir.appendingPathComponent("ocean-v1.json")
    let mirror = dir.appendingPathComponent("ocean-v1.backup.json")
    let slot = SaveSlot(directory: dir)
    print("seed,tick,mutations,dead,bytes,save_us")
    for seed in 2026..<2042 {
      var world = World(seed: UInt64(seed))
      guard try slot.save(world, fresh: true) else { fatalError("Missing new life backup") }
      for tick in 1...3600 {
        let p = world.player
        let closest = world.food.min { ($0 - p.pos).length < ($1 - p.pos).length }!
        _ = world.step(Input(move: (closest - p.pos).unit, attack: world.threats,
                             dash: world.threats && p.energy > 65, dive: tick > 1800 ? 1 : 0))
        let gene = Gene.allCases[(seed + world.history.count) % Gene.allCases.count]
        let evolved = !world.dead && world.evolve(gene)
        if tick == 3600 && !world.dead {
          // A forced hit tests the exact lethal frame, not survival balance.
          world.hurt(0, 1000, .zero, cause: .exhaustion)
        }
        guard evolved || tick.isMultiple(of: 120) || world.dead else { continue }
        let start = DispatchTime.now().uptimeNanoseconds
        guard try slot.save(world) else { fatalError("Lost mirror") }
        let elapsed = (DispatchTime.now().uptimeNanoseconds - start) / 1000
        let expected = try Archive.pack(world)
        guard try Data(contentsOf: file) == expected, try Data(contentsOf: mirror) == expected else {
          fatalError("Divergent copies")
        }
        print("\(seed),\(tick),\(world.history.count),\(world.dead),\(expected.count),\(elapsed)")
        if world.dead {
          guard case .ended = slot.load() else { fatalError("Lethal frame lost") }
          try fs.removeItem(at: file)
          guard case .ended = slot.load() else { fatalError("Lethal backup lost") }
          break
        }
        guard case .ready(let loaded) = slot.load(), try Archive.pack(loaded) == expected else {
          fatalError("Failed to load the previous frame")
        }
        world = loaded
      }
      precondition(world.dead)
    }
  }
}
