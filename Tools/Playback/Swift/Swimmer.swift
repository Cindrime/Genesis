import Foundation

@testable import GenesisCore

/// The director chooses inputs and cuts, never a body position or a stat.
struct Swimmer {
  static let plan: [Gene] = [
    .fin, .tendril, .shell, .repair, .thorn, .fin, .shell, .volt, .antenna,
  ]
  static let targets: [Float] = [44, 85, 123, 164, 0]
  var w: World
  var lap = 0
  var watched = 0
  var frames = 0
  var diving = false
  var cues: [Sound] = []
  init(_ seed: UInt64) {
    w = World(seed: seed)
    w.animals[0].play(.molt, 1.6)
  }
  var finished: Bool { w.dead || w.shore?.settled == true || frames > 20500 }
  mutating func tick() {
    frames += 1
    cues = []
    let me = w.player
    if w.onLand {
      if w.canAdapt && w.adapt() { cues.append(.molt) }
      cues += w.step(Pilot.next(w))
      return
    }
    if me.transforming {
      w.animals[0].remaining = max(0, me.remaining - 1 / 60)
      if w.player.remaining == 0 { w.animals[0].play(.idle, 0.1) }
      return
    }
    if w.canEmerge {
      if w.emerge() { cues.append(.tide) }
      return
    }
    let enemy = w.animals.dropFirst().contains {
      $0.hp > 0 && ($0.pos - me.pos).length < me.dna.reach
    }
    let food = w.activeFood.min { ($0 - me.pos).length < ($1 - me.pos).length } ?? .zero
    if me.dna.stage < 3 {
      var goal = food
      if w.kills < w.requiredKills && me.energy >= 16,
        let prey = w.animals.dropFirst().filter({ $0.hp > 0 && $0.rank < me.rank }).min(by: {
          ($0.pos - me.pos).length < ($1.pos - me.pos).length
        })
      {
        goal = prey.pos
      }
      let input = Input(
        move: (goal - me.pos).unit, attack: enemy, dash: w.threats && me.energy > 55)
      cues = w.step(input)
      if w.evolve(Self.plan[me.dna.total]) { cues.append(.molt) }
      return
    }
    let target = Self.targets[lap]
    let dive: Float = target == 0 ? -1 : (w.ocean.depth < target ? 1 : 0)
    var goal = (food - me.pos).limited(1)
    var bite = enemy && me.energy > 38
    var dodge = false
    if let g = w.ocean.giant, g.kind == w.ocean.biome.guardian,
      let q = g.target, me.energy > 34 || g.kind == .mother
    {
      let d = q - me.pos
      let hit = g.kind.hostile && d.length < me.physicalRange(0) + 0.46 && g.rite.remaining <= 0
      goal = hit ? d.unit : (d + g.forecast(0.19) - g.pos).limited(1)
      bite = hit
      if g.rite.covers(me.pos) && g.rite.remaining < 0.24 && me.energy > 69 { dodge = true }
    } else {
      for vent in World.vents where (vent - me.pos).length < 2.2 { goal += (me.pos - vent).unit }
    }
    cues = w.step(Input(move: goal, attack: bite, dash: dodge, dive: dive))
    diving = true
    if lap < 4 && w.ocean.biome == Biome(depth: target) {
      if w.ocean.giant != nil { watched += 1 }
      let titan = w.ocean.biome.guardian!
      if watched >= 465 || (w.trophies.contains(titan) && (w.ocean.giant?.retreat ?? 1) > 0.88) {
        lap += 1
        watched = 0
      }
    }
  }
}
