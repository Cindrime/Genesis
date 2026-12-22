#if DEBUG
  import Foundation

  /// A deterministic, read-only driver shared by the simulator camera and XCTest.
  /// Only the seed fixture preloads an ocean history. Once ashore it uses the
  /// same steering and attack input as the player without moving any actors.
  enum Pilot {
    enum Failure: Error { case gear, arrival }

    static func sample() throws -> World {
      var w = World(seed: 200)
      w.mass = 300
      w.kills = 8
      for g: Gene in [.fin, .shell, .repair, .thorn, .fin, .volt, .tendril, .shell, .antenna] {
        guard w.evolve(g) else { throw Failure.gear }
      }
      for trait: Trait in [.foil, .coil, .sucker, .suture] {
        guard w.specialize(trait) else { throw Failure.gear }
      }
      w.animals[0].play(.idle, 0.1)
      w.clock = 80
      w.tick = 4800
      var ocean = Abyss()
      for depth: Float in [44, 85, 123, 164] {
        ocean.descend(1, (depth - ocean.depth) / 12, clock: w.clock)
        if let visitor = ocean.biome.guardian { ocean.recordEncounter(visitor) }
      }
      ocean.descend(-1, 15, clock: w.clock)
      w.abyss = ocean
      guard w.recordReturn(), w.canEmerge, let clean = try Archive.restore(Archive.pack(w)) else {
        throw Failure.arrival
      }
      return clean
    }

    static func next(_ w: World) -> Input {
      guard let land = w.shore, !w.dead, !land.settled, !w.player.transforming else {
        return Input()
      }
      let player = w.player
      let pos = player.pos
      let d = Shore.nest - pos
      var goal = Shore.nest
      if land.adaptation < 3 {
        if land.adaptation == 1 && !land.visited.contains(1) {
          goal = Shore.pools[1]
        } else if land.adaptation == 2 && !land.visited.contains(2) {
          goal = Shore.pools[2]
        } else if land.needsHunt,
          let target = w.animals.dropFirst(2)
            .filter({ $0.hp > 0 }).min(by: { ($0.pos - pos).length < ($1.pos - pos).length })
        {
          goal = target.pos
        } else if let fruit = w.food.min(by: { ($0 - pos).length < ($1 - pos).length }) {
          goal = fruit
        }
      } else if !land.alphaDefeated {
        goal = w.animals[1].pos
      }
      let inReach = !w.attackTargets(0, charge: 0).isEmpty
      let boss = land.adaptation == 3 && !land.alphaDefeated
      let evade = land.windup > 0 && land.windup < 0.40 && d.length <= Shore.shockRadius
      let advance = goal - pos
      let charge =
        boss && advance.length < 5 && player.cooldown <= 0 && w.chargeLevel < 0.88
        && player.energy > 22
      let direction: V = evade ? (-d).unit : advance.limited(1)
      return Input(move: direction, attack: inReach, dash: evade, charge: charge && !evade)
    }
  }
#endif
