import Foundation

// The default run has no fixtures, purchases or doses. The driver has
// full map knowledge. This is a feasibility check, not a human balance test.
let builds: [[Gene]] = [
  [.fin, .thorn, .shell, .repair, .tendril, .fin, .volt, .antenna, .veil],
  [.shell, .repair, .thorn, .shell, .tendril, .repair, .volt, .fin, .thorn],
  [.antenna, .shell, .fin, .repair, .veil, .fin, .shell, .tendril, .volt],
]
let runs = Int(CommandLine.arguments.dropFirst().first ?? "12") ?? 12

// Stress both routes with identical use of pearls and perfect Echo play.
// Entitlements are a test input. This utility has no StoreKit access.
let assisted = CommandLine.arguments.contains("--nursery")
let licensed = CommandLine.arguments.contains("--cultures")
precondition(!licensed || assisted)
let owned = licensed ? Set(Culture.allCases) : Set<Culture>()

func feed(_ w: inout World) {
  guard assisted, !w.dead, !w.player.transforming else { return }
  if w.incubationWait == 0 {
    var puzzle = Incubator(.echo, .amber, seed: UInt64(w.tick))
    puzzle.begin()
    for symbol in puzzle.sequence { puzzle.tap(symbol) }
    precondition(puzzle.settle(&w, owned: owned) == Culture.amber.yields(boosted: licensed))
  }
  if w.pearls >= World.dosePrice {
    let c: Culture = w.player.hp < 65 ? .coral : w.player.energy < 30 ? .azure : .amber
    precondition(w.exchange(c) == c.mass)
  }
}

func roundTrip(_ w: inout World) throws {
  let data = try Archive.pack(w)
  guard let next = Archive.restore(data), try Archive.pack(next) == data else {
    fatalError("Archive diverged at \(w.tick)")
  }
  w = next
}

print("build,seed,apexTick,apexKills,homeTick,tick,chapter,masteries,colonies,hp,status")
for (i, build) in builds.enumerated() {
  for seed in 2026..<(2026 + runs) {
    var w = World(seed: UInt64(seed))
    for c in Culture.allCases where owned.contains(c) {
      precondition(w.firstDose(c, owned: owned) == c.mass)
    }
    for _ in 0..<18000 {
      feed(&w)
      let me = w.player
      var goal = w.activeFood.min { ($0 - me.pos).length < ($1 - me.pos).length }!
      if i != 2, w.kills < w.requiredKills && me.energy >= 10,
        let prey = w.animals.dropFirst().filter({ $0.hp > 0 && $0.rank < me.rank }).min(by: {
          ($0.pos - me.pos).length < ($1.pos - me.pos).length
        })
      {
        goal = prey.pos
      }
      let strike =
        i != 2
        && w.animals.dropFirst().contains {
          $0.hp > 0 && ($0.pos - me.pos).length < me.dna.reach
        }
      let dive: Float = i == 2 && me.dna[.shell] > 0 && w.ocean.depth < 42 ? 1 : 0
      let sprint = i == 2 ? (goal - me.pos).length < 2.4 && me.dna[.fin] > 0 : w.threats
      _ = w.step(
        Input(
          move: (goal - me.pos).unit, attack: strike,
          dash: sprint && me.energy > 45, dive: dive))
      if w.evolve(build[me.dna.total]) {
        // Finish the cutscene as in Game, with the world paused.
        w.animals[0].play(.idle, 0.1)
        try roundTrip(&w)
      }
      if w.dead || w.player.dna.stage == 3 { break }
    }
    let apex = w.player.dna.stage == 3 ? w.tick : 0
    let captures = w.kills
    if i == 2 { precondition(captures == 0) }
    if apex > 0 && !w.dead { try voyage(&w) }
    if w.emerge() {
      try roundTrip(&w)
      for _ in 0..<9000 {
        if w.dead || w.chapter == .victory { break }
        if w.canAdapt { precondition(w.adapt()) }
        if w.shore?.settled == true {
          let guide = w.shoreGuide?.direction ?? .zero
          _ = w.step(Input(move: guide.limited(1), attack: !w.attackTargets(0, charge: 0).isEmpty))
        } else {
          _ = w.step(Pilot.next(w))
        }
        if w.tick.isMultiple(of: 600) && !w.player.transforming { try roundTrip(&w) }
      }
    }
    try roundTrip(&w)
    let status = w.dead ? "lost" : w.chapter == .victory ? "victory" : "timeout"
    let cells = [
      i, seed, apex, captures, w.homecoming?.tick ?? 0, w.tick, w.chapter.rawValue,
      w.mastery.total, w.shore?.brood.pools.count ?? 0, Int(w.player.hp),
    ]
    print(cells.map(String.init).joined(separator: ",") + "," + status)
  }
}
