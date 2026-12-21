import Foundation

// Compile with swiftc -O Core/*.swift Tools/Titans/Response/main.swift -o response.
// CSV on stdout. Delay is the number of neutral updates *after* the first
// visible frame. -1 means no steering. Rows with cueDelayTicks >= 0 are additional trials
// anchored to the first warning sound. Tick 0 is the first frame with the titan.
let bearings = 8
let phases = [0, 7]
let spawnDelays = [-1] + Array(stride(from: 0, through: 360, by: 15))

struct Trial {
  let kind: Titan
  let bearing, phase, side: Int

  func start(withTitan: Bool = true) -> World {
    var w = World(seed: 77)
    w.animals = [w.player]
    w.food = []
    w.clock = Float(phase)
    w.tick = phase * 60
    w.seed = UInt64(bearing) << 61  // 8 equal headings from the normal spawn code
    let depth: Float = [85, 44, 123, 164][kind.rawValue]
    var sea = Abyss()
    sea.depth = depth
    sea.deepest = depth
    sea.wait = withTitan ? 0 : 34
    w.abyss = sea
    w.animals[0].dna.ranks = [1, 1, 1, 2, 1, 1, 1, 1]
    w.animals[0].energy = 90
    w.animals[0].vel = V(0.6, 0)
    precondition(w.safeDepth >= depth && w.ocean.biome.guardian == kind)
    return w
  }

  /// The submerged colony is deliberately empty. Real current, inertia, vents,
  /// regeneration, temperature and starvation remain active. Never infer a
  /// strike from health alone. The titan acts before the player's swim step.
  func swim(delay: Int, reload: Bool = false, withTitan: Bool = true) throws -> TrialResult {
    var w = start(withTitan: withTitan)
    var result = TrialResult()
    let ticks = Int(kind.duration * 60)
    let checkpoints = [18, 90, Int(Float(ticks) * 0.32), ticks / 2, ticks * 3 / 4]
    var lateral = V.zero
    var coasting = false
    for tick in 0..<ticks {
      let oldPos = w.player.pos
      let steering = delay >= 0 && tick > delay && !coasting
      if steering && result.command < 0 { result.command = tick }
      let sounds = w.step(Input(move: steering ? lateral : .zero))
      // Compare all audio events on restore. Use the existing Sound type so
      // the same instrument also compiles before the extra cues were added.
      for sound in sounds {
        result.timeline.append((tick << 8) | sound.rawValue)
        if result.cue < 0
          && (String(describing: sound) == "ancientWarning"
            || String(describing: sound) == "lungeWarning")
        {
          result.cue = tick
        }
      }
      if tick == 0 && withTitan {
        let giant = w.ocean.giant!
        precondition(giant.kind == kind)
        lateral = V(-giant.forward.y, giant.forward.x) * Float(side)
      }
      if let giant = w.ocean.giant, giant.canStrike(at: oldPos) {
        if result.first < 0 { result.first = tick }
        result.exposure += 1
      }
      // A single sustained sidestep, then release the stick and drift.
      if steering && (w.player.pos.x * lateral.x + w.player.pos.y * lateral.y) >= 7 {
        coasting = true
      }
      if reload && checkpoints.contains(tick + 1) {
        let bytes = try Archive.pack(w)
        guard let resumed = Archive.restore(bytes) else {
          fatalError("Could not resume \(kind) at \(tick+1)")
        }
        let restored = try Archive.pack(resumed)
        precondition(bytes == restored)
        w = resumed
      }
      if w.dead { break }
    }
    result.energy = w.player.energy
    result.dead = w.dead
    result.state = try Archive.pack(w)
    return result
  }
}

struct TrialResult: Equatable {
  var timeline = [Int]()
  var cue = -1
  var command = -1, first = -1, exposure = 0
  var energy: Float = 0
  var dead = false
  var state = Data()
}

print(
  "kind,bearingDeg,clockSeconds,side,delayTicks,firstCommand,firstStrike,exposedTicks,dead,energy,passiveMotherGain,replayChecked,firstCue,cueDelayTicks"
)
for kind in Titan.allCases {
  for bearing in 0..<bearings {
    for phase in phases {
      for side in [-1, 1] {
        let trial = Trial(kind: kind, bearing: bearing, phase: phase, side: side)
        let cue = try trial.swim(delay: -1).cue
        let cueOffsets = [0, 9, 15, 18, 21, 30, 36, 45, 60]
        let relative = cue < 0 ? [] : cueOffsets.map { cue + $0 }
        let delays = Set(spawnDelays + relative).sorted()
        for delay in delays {
          if delay < 0 && side < 0 { continue }
          let run = try trial.swim(delay: delay)
          let check = [-1, 30, 210].contains(delay) || (cue >= 0 && delay == cue + 15)
          if check {
            let replay = try trial.swim(delay: delay, reload: true)
            precondition(run == replay, "Save/load changed \(trial), delay \(delay)")
          }
          var passiveGain: Float = 0
          if kind == .mother && delay == -1 {
            let control = try trial.swim(delay: delay, withTitan: false)
            passiveGain = run.energy - control.energy
          }
          print(
            "\(kind),\(bearing*45),\(phase),\(side),\(delay),\(run.command),\(run.first),\(run.exposure),\(run.dead),\(run.energy),\(passiveGain),\(check),\(run.cue),\(relative.contains(delay) ? delay-cue : -1)"
          )
        }
      }
    }
  }
}
