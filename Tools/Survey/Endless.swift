import Foundation

// Continue a completed expedition in the open ecosystem until minute ten.
// Two copies get identical inputs. Only the second is restored every ten seconds.
func freeSwim(_ world: inout World) throws -> (checks: Int, bytes: Int) {
  guard let finish = world.homecoming else { return (0, 0) }
  var reference = world
  var checks = 0
  var bytes = 0
  while !world.dead && world.tick < 36000 {
    let a = reference.player
    let food = reference.food.min {
      ($0 - a.pos).length < ($1 - a.pos).length
    }!
    let threat = reference.animals.dropFirst().contains {
      $0.hp > 0 && ($0.pos - a.pos).length < a.dna.reach
    }
    let input = Input(
      move: (food - a.pos).unit, attack: threat && a.energy > 32,
      dash: reference.threats && a.energy > 68 && a.rest <= 0, dive: -1)
    let events = reference.step(input)
    let applied = world.step(input)
    precondition(events == applied, "Divergent event stream at tick \(world.tick)")
    if let next = Gene.allCases.filter({ a.dna[$0] < 2 })
      .min(by: { a.dna.price($0) < a.dna.price($1) })
    {
      let purchased = reference.evolve(next)
      let matched = world.evolve(next)
      precondition(purchased == matched)
    }
    if world.tick.isMultiple(of: 600) || world.dead {
      let data = try Archive.pack(world)
      let expected = try Archive.pack(reference)
      guard data == expected, let loaded = Archive.restore(data), loaded.homecoming == finish
      else { fatalError("Divergent archive or lost return at tick \(world.tick)") }
      checks += 1
      bytes = max(bytes, data.count)
      world = loaded
    }
  }
  return (checks, bytes)
}
