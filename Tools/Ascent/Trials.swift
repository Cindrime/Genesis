import Foundation

/// Fork only the last leg. Keep the Survey pilot for the reference run and
/// whenever no suggestion is visible. Always continue rising.
func compare(_ w: World, build: Int, seed: Int, output: URL) throws {
  let snapshot = try Archive.pack(w)
  if build == 2 && seed == 2033 {
    try snapshot.write(to: output.appendingPathComponent("ascent-2033.json"))
  }
  for lag in [-1, 0, 18, 36] {
    var copy = Archive.restore(snapshot)!
    let origin = copy.player.pos
    var samples = [V?]()
    var guided = 0, feeds = 0, empty = 0, available = 0, first = -1, exhausted = -1
    for step in 0..<1400 {
      let a = copy.player
      var aim = (origin - a.pos) * 0.18 - copy.current(a.pos) / a.dna.speed
      for p in World.vents where (p - a.pos).length < 2 { aim += (a.pos - p).unit }
      if let g = copy.ocean.giant, g.kind.hostile {
        let delta = a.pos - g.pos
        if delta.length < g.radius * 1.18 { aim += delta.unit * 0.9 }
      }
      if step % 3 == 0 { samples.append(copy.seedGuide?.bearing) }
      if samples.last! != nil {
        if first < 0 { first = step }
        available += 1
      }
      if lag >= 0, step >= lag, let heading = samples[(step - lag) / 3] {
        aim = heading
        guided += 1
      }
      if a.energy == 0 {
        if exhausted < 0 { exhausted = step }
        empty += 1
      }
      let attack = copy.animals.dropFirst().contains { $0.hp > 0 && ($0.pos - a.pos).length < 1.8 }
      let events = copy.step(Input(move: aim, attack: attack, dive: -1))
      if events.contains(.feed) { feeds += 1 }
      if copy.dead || copy.homecoming != nil { break }
      if step % 480 == 0 { copy = try Archive.restore(Archive.pack(copy))! }
    }
    let status = copy.homecoming == nil ? "lost" : "returned"
    let end = "\(copy.tick),\(copy.player.energy),\(copy.player.hp),\(status)"
    _ = try freeSwim(&copy)
    print("trial,\(build),\(seed),\(lag),\(first),\(exhausted),\(available),\(guided),\(empty),\(feeds),\(end),\(copy.tick),\(copy.defeat?.label ?? "alive")")
  }
}
