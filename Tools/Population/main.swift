import Foundation

// Fixed water layer, no player attacks. Replenish the observer to finish every trial.
// The observer can still drift, draw attention and eat. This is not a survival run.
let depths: [Float] = [0, 48, 90, 132, 174]
let genes: [Gene] = [.fin, .veil, .antenna, .shell]
let baseline = Species.allCases.map(\.genome)
func run(_ depth: Float, _ seed: UInt64) throws {
  var w = World(seed: seed)
  var layer = Abyss()
  layer.depth = depth
  layer.descend(0, 0, clock: 0)
  w.abyss = layer
  w.updateEcology(0)
  for step in 0...7200 {
    if step > 0 {
      w.animals[0].hp = 100
      w.animals[0].energy = 100
      _ = w.step(Input())
      precondition(!w.dead && w.tick == step)
    }
    guard step % 1800 == 0 else { continue }
    let live = w.animals.dropFirst().filter { $0.hp > 0 }
    let groups = Dictionary(grouping: live) { $0.temperament!.lineage }
    let maxGen = live.map { $0.temperament!.generation }.max() ?? 0
    let copies = groups.values.reduce(0) { $0 + $1.count * $1.count }
    let extras = genes.map { gene in
      live.reduce(0) { $0 + Int($1.dna[gene] - baseline[$1.kind.rawValue][gene]) }
    }
    let state = w.ecology!
    let births = state.births
    let row =
      [
        Int(depth), Int(seed), step / 60, live.count, groups.count, copies,
        maxGen, births, state.founders - 32,
      ] + extras
    print(row.map(String.init).joined(separator: ","))
    let data = try Archive.pack(w)
    guard let loaded = Archive.restore(data) else { fatalError("Lost census") }
    let restored = try Archive.pack(loaded)
    precondition(restored == data)
    w = loaded
  }
}

print(
  "depth,seed,seconds,alive,lines,sumSquares,generation,births,immigrants,fin,veil,antenna,shell")
let firstSeed = CommandLine.arguments.contains("--holdout") ? 4026 : 2026
for depth in depths {
  for seed in firstSeed..<(firstSeed + 12) { try run(depth, UInt64(seed)) }
}
