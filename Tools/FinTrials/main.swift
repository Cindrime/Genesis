import Foundation

// Same player, no food or other swimmers. Keep World.step and the water currents.
func setup(_ path: FinPath) -> World {
  var w = World(seed: 2026)
  w.mass = 36
  precondition(w.evolve(.fin) && w.evolve(.fin, fins: path))
  w.animals = [w.player]
  w.food = []
  w.animals[0].play(.idle, 0.1)
  precondition(w.mass == 21)
  return w
}

struct Trial {
  var advance: Float = 0
  var speed: Float = 0
  var turnTicks = 0
  var drift: Float = 0
  var cost: Float = 0
}

func trial(_ path: FinPath, heading: Int, side: Int, trace: Bool) -> Trial {
  let a = Float(heading) * Float.pi / 12
  let forward = V(sin(a), -cos(a))
  let cross = V(-forward.y, forward.x) * Float(side)
  var sprint = setup(path)
  sprint.animals[0].yaw = -a
  var turn = sprint
  var result = Trial()
  var origin = V.zero
  for tick in 0...84 {
    if tick > 0 {
      _ = sprint.step(Input(move: forward, dash: tick == 1))
      _ = turn.step(Input(move: tick <= 36 ? forward : cross))
    }
    if tick <= 20 { result.speed = max(result.speed, sprint.player.vel.length) }
    if tick == 20 {
      result.advance = (sprint.player.pos * forward).sum()
      result.cost = 100 - sprint.player.energy
    }
    if tick == 36 { origin = turn.player.pos }
    if tick > 36 && result.turnTicks == 0
      && (turn.player.vel.unit * cross).sum() >= cos(Float.pi / 18)
    {
      result.turnTicks = tick - 36
      result.drift = ((turn.player.pos - origin) * forward).sum()
    }
    if trace {
      let x = sprint.player.pos
      let y = turn.player.pos
      print("\(path.rawValue),\(tick),\(x.x),\(x.y),\(y.x),\(y.y)")
    }
  }
  precondition(result.turnTicks > 0)
  return result
}

if CommandLine.arguments.contains("--trace") {
  print("path,tick,dashX,dashY,turnX,turnY")
  for path in FinPath.allCases { _ = trial(path, heading: 0, side: 1, trace: true) }
} else {
  print("headingDegrees,side,path,advanceAt20,peakSpeed20,energyUsed20,turnSteps,drift")
  for i in 0..<24 {
    for sign in [-1, 1] {
      var outcomes = [Trial]()
      for path in FinPath.allCases {
        let r = trial(path, heading: i, side: sign, trace: false)
        outcomes.append(r)
        print(
          "\(i*15),\(sign),\(path.rawValue),\(r.advance),\(r.speed),\(r.cost),\(r.turnTicks),\(r.drift)"
        )
      }
      precondition(outcomes[0].advance > outcomes[1].advance)
      precondition(outcomes[1].turnTicks < outcomes[0].turnTicks)
    }
  }
}
