import Foundation

typealias V = SIMD2<Float>
extension SIMD2 where Scalar == Float {
  var length: Float { sqrt(x * x + y * y) }
  var unit: V { self / Swift.max(0.001, length) }
  func limited(_ cap: Float) -> V { length > cap ? unit * cap : self }
}
enum Species: Int, Codable, CaseIterable {
  case genesis, grazer, dart, stalker, warden, frenzy, siphon
  var strength: Int { [0, 0, 1, 2, 3, 4, 2][rawValue] }
  var genome: DNA {
    var d = DNA()
    for g in [
      [Gene](), [], [.fin], [.tendril, .fin], [.shell, .thorn, .shell, .repair, .thorn],
      [.fin, .fin, .thorn, .volt, .tendril], [.volt, .antenna],
    ][rawValue] {
      d.ranks[g.rawValue] += 1
    }
    return d
  }
}
struct Animal: Codable {
  var province: Province?
  var discharge: Discharge?
  var temperament: Temperament?
  var wounds: Wounds?
  var physiology: Physiology?
  var ambush: Ambush?
  var trauma: Trauma?
  let kind: Species
  var dna: DNA
  var pos, home: V
  var vel = V.zero, intent = V.zero
  var hp: Float, energy: Float = 100
  var immunity: Float = 0
  var cooldown: Float = 0, boost: Float = 0, rest: Float = 0
  var action = Motion.idle
  var remaining: Float = 0, duration: Float = 1
  var yaw: Float = 0, bend: Float = 0
  var progress: Float { 1 - remaining / duration }
  var size: Float { kind == .genesis ? dna.size : 0.43 + Float(kind.strength) * 0.19 }
  var rank: Int { kind == .genesis ? dna.stage + 1 : kind.strength }
  init(_ kind: Species, _ pos: V) {
    self.kind = kind
    self.pos = pos
    home = pos
    dna = kind.genome
    hp = kind == .genesis ? 100 : Float(10 + kind.strength * 11)
  }
  mutating func play(_ motion: Motion, _ seconds: Float) {
    action = motion
    remaining = seconds
    duration = seconds
  }
  mutating func advance(_ dt: Float, _ flow: V) {
    cooldown -= dt
    immunity -= dt
    rest -= dt
    boost -= dt
    remaining = max(0, remaining - dt)
    if remaining == 0 { action = intent.length > 0.12 ? .swim : .idle }
    let speed = swimSpeed
    let target = intent * speed * (boost > 0 ? dna.phenotype.dashSpeed : 1)
    vel += (target - vel) * min(1, dt * dna.agility)
    if let ambush, action != .escape, (wounds?.stun ?? 0) <= 0 { commitAmbush(ambush, dt) }
    pos = (pos + (vel + flow) * dt).limited(22)
    var turn: Float = 0
    if vel.length > 0.12 {
      let angle = atan2(-vel.x, -vel.y) - yaw
      turn = atan2(sin(angle), cos(angle))
      yaw += turn * min(1, dt * dna.phenotype.turn)
    }
    bend += (max(-1, min(1, turn)) - bend) * min(1, dt * 5)
  }
}
extension World {
  mutating func think(_ i: Int) {
    let a = animals[i]
    if shelteredInAmber(a) {
      animals[i].intent = filterPath(i)
      return
    }
    var fear: V?
    var hunt: V?
    let nerve = a.temperament?.boldness ?? 0.5
    let curiosity = a.temperament?.curiosity ?? 0.5
    if let flank = sidestep(of: a) {
      animals[i].intent = flank
      animals[i].boost = 0.21
      animals[i].rest = 1.8
      animals[i].energy -= 6
      animals[i].play(.escape, 0.24)
      return
    }
    let hungry = a.energy < 38 + 18 * (ecology?.web?.hunger(of: a.kind) ?? 0)
    var bestMeal = Float.infinity
    var danger = 4 + (0.5 - nerve) * 1.5
    let reach = pelagicSight(for: a) * (0.9 + nerve * 0.2)
    for j in animals.indices where j != i && animals[j].hp > 0 {
      let b = animals[j]
      if i != 0 && shelteredInAmber(b) { continue }
      if b.concealed(from: a) { continue }
      let d = b.pos - a.pos
      let dist = d.length * (1 + 0.52 * b.dna[.veil] + (b.dna.genome?.effects.disguise ?? 0))
      if b.rank > a.rank && dist < danger && a.kind != .frenzy {
        fear = -d
        danger = dist
      }
      if a.rank >= 2 && (b.rank < a.rank || (j == 0 && b.rank == a.rank)) && dist < reach {
        // Compare prey after testing visibility. A preference cannot extend sight.
        let cost = dist * (a.kind.staple == b.kind ? 0.68 : 1)
        if cost < bestMeal {
          hunt = d
          bestMeal = cost
        }
      }
    }
    if a.kind == .warden && (a.home - a.pos).length > 4 {
      animals[i].intent = (a.home - a.pos).unit
    } else if let fear {
      animals[i].intent = fear.unit
      animals[i].play(.escape, 0.25)
    } else if let memory = a.temperament, memory.fearRemaining > 0,
      (a.pos - memory.dangerSite).length < 5, a.kind != .frenzy,
      a.rank < 2 || a.hp < Float(10 + a.rank * 11) * 0.6 || nerve < 0.4
    {
      animals[i].intent = (a.pos - memory.dangerSite).unit
      animals[i].play(.escape, 0.25)
    } else if let zone = a.province, (a.pos - zone.center).length > Province.radius - 0.6 {
      animals[i].intent = (a.home - a.pos).unit
    } else if let hunt, !hungry || hunt.length < 2 || a.kind == .frenzy {
      animals[i].intent = hunt.unit
    } else {
      // Siphons and very hungry hunters scan farther for food and break pursuit.
      var foodDistance = (hungry ? 8 : 5) + a.dna[.antenna]
      var target: V?
      for p in activeFood {
        let d = p - a.pos
        let distance = d.length
        if distance < foodDistance {
          foodDistance = distance
          target = d
        }
      }
      if let target {
        animals[i].intent = target.unit * (hungry ? 1 : 0.66)
      } else if let hunt {
        animals[i].intent = hunt.unit
      } else {
        let t = clock * (0.52 + curiosity * 0.36) + Float(i) * 2.1
        animals[i].intent = V(cos(t), sin(t)) * (0.45 + curiosity * 0.2) - a.pos * 0.02
      }
    }
  }
}
