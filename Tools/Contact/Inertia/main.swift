import Foundation

// At t=0 release the stick. At 300 ms keep drifting, swim, or dash sideways.
// Momentum is signed relative to the chosen escape direction.
print("distance,initialSpeed,mode,trials,unhurt")
for gap: Float in [1.6, 2.6, 3.4] {
  for speed: Float in [-3, -1.5, 0, 1.5, 3] {
    for mode in ["drift", "swim", "dash"] {
      var safe = 0
      for bearing in 0..<24 {
        let angle = Float(bearing) * .pi / 12
        let axis = V(sin(angle), cos(angle))
        for sign: Float in [-1, 1] {
          var w = World(seed: 55)
          w.tick = 605
          w.clock = Float(w.tick) / 60
          w.food = []
          w.animals = [w.player, Animal(.frenzy, -axis * gap)]
          w.animals[1].yaw = angle + .pi
          let side = V(axis.y, -axis.x) * sign
          w.animals[0].vel = side * speed
          w.predate(1, dt: 1 / 60)
          precondition(w.incoming == 1)
          for tick in 0..<33 {
            let move: V = tick < 18 || mode == "drift" ? .zero : side
            _ = w.step(Input(move: move, dash: mode == "dash" && tick == 18))
            if tick < 32 { precondition(w.player.hp == 100) }
          }
          precondition(w.animals[1].cooldown > 1)
          if w.player.hp == 100 { safe += 1 }
        }
      }
      print("\(gap),\(speed),\(mode),48,\(safe)")
    }
  }
}
