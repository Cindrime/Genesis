import Foundation

// Hold the stick north for two seconds, then let go to read the first offer.
print("seed,biomass,health,nearestHunter")
for seed in 2026..<2154 {
  var w = World(seed: UInt64(seed))
  for step in 0..<360 {
    _ = w.step(Input(move: step < 120 ? [0, -1] : .zero))
  }
  let nearest = w.animals.dropFirst().filter { $0.hp > 0 && $0.rank >= 2 }
    .map { ($0.pos - w.player.pos).length }.min() ?? 44
  print("\(seed),\(w.mass),\(Int(w.player.hp)),\(nearest)")
}
