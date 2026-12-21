import Foundation

/// Apply controls through the same simulation boundary as a device session.
/// Do not award extra energy or health. Failure to survive is a valid outcome.
func voyage(_ w: inout World) throws {
  for target: Float in [44, 85, 123, 164, 0] {
    var observed = 0
    let origin = w.player.pos
    for step in 0..<1400 {
      let a = w.player
      let dive: Float = target == 0 ? -1 : (w.ocean.depth < target ? 1 : 0)
      var aim = (origin - a.pos) * 0.18 - w.current(a.pos) / a.dna.speed
      for p in World.vents where (p - a.pos).length < 2 { aim += (a.pos - p).unit }
      if let g = w.ocean.giant, g.kind.hostile {
        let delta = a.pos - g.pos
        if delta.length < g.radius * 1.18 { aim += delta.unit * 0.9 }
      }
      let attack = w.animals.dropFirst().contains { $0.hp > 0 && ($0.pos - a.pos).length < 1.8 }
      _ = w.step(Input(move: aim, attack: attack, dive: dive))
      if w.dead || w.homecoming != nil { return }
      if w.ocean.giant != nil && w.ocean.biome == Biome(depth: target) { observed += 1 }
      if step % 480 == 0 {
        let saved = try Archive.pack(w)
        guard let reloaded = Archive.restore(saved), try Archive.pack(reloaded) == saved else {
          fatalError("Divergence at depth \(w.ocean.depth), tick \(w.tick)")
        }
        w = reloaded
      }
      if observed >= 510 { break }
    }
  }
}
