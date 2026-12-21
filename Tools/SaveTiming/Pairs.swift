import Foundation

/// Paired measurement of admission on MainActor and completion after durable API calls.
/// Alternate order to distribute cache effects. Do not mix in render or simulator work.
@main
struct Pairs {
  static func now() -> UInt64 { DispatchTime.now().uptimeNanoseconds }

  @MainActor static func main() async throws {
    let fs = FileManager.default
    let base = fs.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? fs.removeItem(at: base) }
    var writers: [SaveWriter] = []
    for name in ["foreground", "queued"] {
      let url = base.appendingPathComponent(name)
      try fs.createDirectory(at: url, withIntermediateDirectories: true)
      writers.append(SaveWriter(SaveSlot(directory: url)))
    }
    print("seed,tick,bytes,foreground_ns,schedule_ns,completion_ns")
    for seed in 2026..<2034 {
      var world = World(seed: UInt64(seed))
      for writer in writers {
        guard try writer.save(world, fresh: true) else { fatalError("First backup failed") }
      }
      for tick in 1...2400 {
        let p = world.player
        let goal = world.food.min { ($0 - p.pos).length < ($1 - p.pos).length }!
        _ = world.step(Input(move: (goal - p.pos).unit, attack: world.threats))
        if world.dead { break }
        _ = world.evolve(Gene.allCases[(seed + world.history.count) % Gene.allCases.count])
        guard tick.isMultiple(of: 60) else { continue }
        let expected = try Archive.pack(world)
        var elapsed: UInt64 = 0, admission: UInt64 = 0, end: UInt64 = 0
        for index in (tick / 60).isMultiple(of: 2) ? [0, 1] : [1, 0] {
          let writer = writers[index]
          if index == 0 {
            let start = now()
            guard try writer.save(world) else { fatalError("Synchronous backup failed") }
            elapsed = now() - start
          } else {
            end = await withCheckedContinuation { completed in
              let start = now()
              let accepted = writer.schedule(world) { result in
                guard (try? result.get()) == true else { fatalError("Async backup failed") }
                completed.resume(returning: now() - start)
              }
              admission = now() - start
              precondition(accepted)
            }
          }
        }
        for writer in writers {
          guard case .ready(let copy) = writer.load(), try Archive.pack(copy) == expected
          else { fatalError("Frame mismatch") }
        }
        print("\(seed),\(tick),\(expected.count),\(elapsed),\(admission),\(end)")
      }
    }
  }
}
