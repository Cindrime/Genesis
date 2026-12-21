import Foundation

// A fixed reference independent of the contact solver. Unit distance = sum of
// the directional supports of two 0.50 x 0.835 mantle ellipses, in body scales.
func support(_ animal: Animal, _ normal: V) -> Float {
  let along = (normal * V(sin(animal.yaw), cos(animal.yaw))).sum()
  return animal.size * sqrt(0.25 + (0.835 * 0.835 - 0.25) * along * along)
}

func distance(_ animal: Animal, _ other: Animal) -> Float {
  let delta = other.pos - animal.pos
  let axis = delta.unit
  return delta.length / (support(animal, axis) + support(other, axis))
}

func trial(_ depth: Float, _ seed: UInt64) {
  var w = World(seed: seed)
  var layer = Abyss()
  layer.depth = depth
  layer.descend(0, 0, clock: 0)
  w.abyss = layer
  w.updateEcology(0)
  var touching = 0
  var severe = 0
  var crowded = 0
  var streak = 0
  var longest = 0
  var minimum = Float.infinity
  var last = Float.infinity
  for _ in 1...1800 {
    w.animals[0].hp = 100
    w.animals[0].energy = 100
    _ = w.step(Input())
    precondition(!w.dead && w.animals.count == 33)
    var neighbors = 0
    last = .infinity
    for other in w.animals.dropFirst() where other.hp > 0 {
      let d = distance(w.player, other)
      last = min(last, d)
      if d < 1 { neighbors += 1 }
    }
    minimum = min(minimum, last)
    if neighbors > 0 { touching += 1 }
    if neighbors > 1 { crowded += 1 }
    if last < 0.75 {
      severe += 1
      streak += 1
      longest = max(longest, streak)
    } else {
      streak = 0
    }
  }
  print("\(Int(depth)),\(seed),\(touching),\(severe),\(crowded),\(longest),\(minimum),\(last)")
}

print("depth,seed,contactTicks,deepTicks,multipleTicks,longestDeep,minRatio,endRatio")
for depth: Float in [0, 48, 90, 132, 174] {
  let first = CommandLine.arguments.contains("--holdout") ? 4026 : 2026
  for seed in first..<(first + 12) { trial(depth, UInt64(seed)) }
}
