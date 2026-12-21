import Foundation

// Lateral input begins after a fixed delay. No dash at tick 33 (control).
print("mode,delayTicks,trials,unhurt,dashed")
for boost in [false, true] {
  for delay in 0...33 {
    var safe = 0
    var dashes = 0
    for bearing in 0..<24 {
      let angle = Float(bearing) * .pi / 12
      let axis = V(sin(angle), cos(angle))
      for sign: Float in [-1, 1] {
        var world = World(seed: 55)
        world.tick = 605
        world.clock = Float(world.tick) / 60
        world.food = []
        world.animals = [world.player, Animal(.frenzy, -axis * 2.6)]
        world.animals[1].yaw = angle + .pi
        world.predate(1, dt: 1 / 60)
        precondition(world.incoming == 1)
        let side = V(axis.y, -axis.x) * sign
        for tick in 0..<33 {
          let sounds = world.step(Input(move: tick < delay ? .zero : side, dash: boost && tick == delay))
          if sounds.contains(.dash) { dashes += 1 }
          if tick < 32 { precondition(world.player.hp == 100) }
        }
        precondition(world.animals[1].discharge == nil && world.animals[1].cooldown > 1)
        if world.player.hp == 100 { safe += 1 }
      }
    }
    precondition(dashes == (boost && delay < 33 ? 48 : 0))
    if delay == 33 { precondition(safe == 0) }
    print("\(boost ? "dash" : "swim"),\(delay),48,\(safe),\(dashes)")
  }
}
