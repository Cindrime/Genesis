// Repeated deterministic soak runs with the same input surface available to touch controls.
// The bot knows the whole map, so this is not an estimate of human difficulty.
import Foundation

let builds: [[Gene]] = [
  [.fin, .thorn, .shell, .repair, .tendril, .fin, .volt, .antenna, .veil],
  [.shell, .repair, .thorn, .shell, .tendril, .repair, .volt, .fin, .thorn],
  [.fin, .veil, .antenna, .tendril, .fin, .veil, .tendril, .antenna, .volt],
]
let runs = Int(CommandLine.arguments.dropFirst().first ?? "12") ?? 12
// Only constrain the driver's decisions. The new simulation still runs normally.
let classic = CommandLine.arguments.contains("--classic-policy")
let endless = CommandLine.arguments.contains("--endless")
let full = endless || CommandLine.arguments.contains("--return")
print(
  "build,seed,ticks,upgrades,kills,births,health,masteries,status"
    + (endless ? ",finish,restores,maxBytes,lastHit" : ""))
for (index, build) in builds.enumerated() {
  for seed in 0..<runs {
    var w = World(seed: UInt64(2026 + seed))
    for tick in 0..<14400 {
      let me = w.player
      var goal = w.food.min { ($0 - me.pos).length < ($1 - me.pos).length }!
      let hunt = classic ? (me.dna.total >= 8 ? 5 : me.dna.total >= 4 ? 2 : 0) : w.requiredKills
      if w.kills < hunt && me.energy >= 10,
        let prey = w.animals.dropFirst().filter({ $0.hp > 0 && $0.rank < me.rank }).min(by: {
          ($0.pos - me.pos).length < ($1.pos - me.pos).length
        })
      {
        goal = prey.pos
      }
      let active = w.animals.dropFirst().contains {
        $0.hp > 0 && ($0.pos - me.pos).length < me.dna.reach
      }
      _ = w.step(
        Input(move: (goal - me.pos).unit, attack: active, dash: w.threats && me.energy > 45))
      if w.kills >= hunt {
        _ = w.evolve(build[me.dna.total], fins: index == 2 ? .sail : .jet)
      }
      if tick % 600 == 0 {
        let snapshot = try Archive.pack(w)
        guard let resumed = Archive.restore(snapshot), try Archive.pack(resumed) == snapshot else {
          fatalError("Persistence divergence in build \(index) seed \(seed) at \(tick)")
        }
        w = resumed
      }
      if w.dead || w.player.dna.stage == 3 { break }
    }
    if full && !w.dead && w.player.dna.stage == 3 { try voyage(&w) }
    if endless {
      let results = try freeSwim(&w)
      precondition((w.defeat != nil) == w.dead, "Missing or premature death report")
      let status = w.dead ? "lost" : w.homecoming == nil ? "timeout" : "survived"
      print(
        "\(index),\(2026+seed),\(w.tick),\(w.player.dna.total),\(w.kills),\(w.ecology?.births ?? 0),\(Int(w.player.hp)),\(w.mastery.total),\(status),\(w.homecoming?.tick ?? 0),\(results.checks),\(results.bytes),\(w.defeat?.label ?? "")"
      )
      continue
    }
    let status =
      w.homecoming != nil
      ? "returned" : w.dead ? "lost" : w.player.dna.stage == 3 ? "apex" : "timeout"
    print(
      "\(index),\(2026+seed),\(w.tick),\(w.player.dna.total),\(w.kills),\(w.ecology?.births ?? 0),\(Int(w.player.hp)),\(w.mastery.total),\(status)"
    )
  }
}
