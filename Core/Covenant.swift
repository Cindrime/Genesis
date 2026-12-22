import Foundation

/// A visit has three organs. The two intermissions close the next organ
/// until the old one has discharged. The final one is a harmless farewell.
struct Covenant: Codable, Equatable {
  static let release: Float = 2.4
  static let attune: Float = 0.52
  var opened = 0
  var remaining: Float = 0
  var response: V?
  var contact: Float = 0

  var delay: Float { opened == 3 ? Self.release : opened == 2 ? 1.55 : 1.26 }
  var inner: Float { opened == 2 ? 1.04 : 0 }
  var outer: Float { opened == 2 ? 2.92 : 1.68 }
  var progress: Float { 1 - remaining / delay }

  func covers(_ point: V) -> Bool {
    guard let response else { return false }
    let distance = (point - response).length
    return distance >= inner && distance < outer
  }

  func valid(for kind: Titan) -> Bool {
    guard (0...3).contains(opened), (0...delay).contains(remaining),
      (0..<Self.attune).contains(contact), contact == 0 || (!kind.hostile && remaining == 0),
      opened > 0 || remaining == 0, opened < 3 || remaining > 0
    else { return false }
    let charging = kind.hostile && remaining > 0 && opened < 3
    return (response != nil) == charging && (response?.length ?? 0) <= 22.01
  }
}

extension Titan {
  var graft: String {
    ["Branchie di fuoco", "Corolla", "Falci cave", "Diadema"][rawValue]
  }
  var boon: String {
    ["Metà danni da calore", "Energia vicino alle sorgenti", "Caccia e recupera vita",
     "Scatti più frequenti"][rawValue]
  }
  var emission: V3 {
    switch self {
    case .mother: return [0.43, 1, 0.54]
    case .leviathan: return [1, 0.38, 0.09]
    case .devourer: return [0.29, 0.56, 1]
    case .ancient: return [1, 0.79, 0.21]
    }
  }

  /// x points starboard, y aft. Mesh sockets and hit testing share these
  /// coordinates so off-axis attacks have the same silhouette at both LODs.
  func socket(_ index: Int) -> V {
    let offsets: [V]
    switch self {
    case .mother: offsets = [[0.56, -0.37], [-0.60, -0.09], [0.09, 0.63]]
    case .leviathan: offsets = [[-0.44, -0.90], [0.51, 0.05], [-0.3, 0.98]]
    case .devourer: offsets = [[0.64, -0.25], [-0.51, -0.41], [0.14, 0.70]]
    case .ancient: offsets = [[0.62, 0.44], [-0.66, 0.34], [0.04, -0.72]]
    }
    return offsets[min(2, max(0, index))]
  }
}

extension Colossus {
  var rite: Covenant { bond ?? Covenant() }
  var released: Bool { rite.opened == 3 }
  var target: V? {
    guard !released else { return nil }
    let q = kind.socket(rite.opened) * radius
    return pos + V(-forward.y, forward.x) * q.x - forward * q.y
  }
  var retreat: Float { released ? rite.progress : 0 }

  func accepts(_ a: Animal, charge: Float, aim: V) -> Bool {
    guard kind.hostile, let target, rite.remaining <= 0 else { return false }
    let d = target - a.pos
    // Close contact permits an undirected bite. Beyond it the player must
    // aim the jaws, including when a discharge can bridge the last gap.
    let reach = a.physicalRange(charge) + (0.42 * a.voltage + a.dna.phenotype.sparkRange * a.conduction)
    if d.length > reach + 0.32 { return false }
    return d.length < a.size * 0.56 || (d.unit * aim).sum() >= World.cone(charge)
  }

  mutating func unlock(at position: V) {
    var state = rite
    state.opened += 1
    state.remaining = state.delay
    state.response = kind.hostile && state.opened < 3 ? position : nil
    state.contact = 0
    bond = state
  }
}

extension Abyss {
  mutating func award(_ titan: Titan) {
    recordEncounter(titan)
    guard !(symbionts ?? []).contains(titan) else { return }
    symbionts = (symbionts ?? []) + [titan]
  }

  var soundCovenant: Bool {
    let joins = symbionts ?? []
    guard joins.count <= Titan.allCases.count, Set(joins).count == joins.count,
      joins.allSatisfy({ encounters.contains($0) }) else { return false }
    guard let g = giant else { return true }
    return g.rite.valid(for: g.kind) && (!g.released || joins.contains(g.kind))
  }
}

extension World {
  var trophies: [Titan] { abyss?.symbionts ?? [] }

  /// Runs after the regular energy, cooldown and stun gates of attack().
  /// A physical strike spends its one hit. Electricity can still arc to prey.
  mutating func strikeTitan(_ attacker: Animal, charge: Float, aim: V) -> Bool {
    guard var g = abyss?.giant, g.accepts(attacker, charge: charge, aim: aim) else { return false }
    g.unlock(at: attacker.pos)
    abyss?.giant = g
    if g.released { abyss?.award(g.kind) }
    return true
  }

  /// Turn one field from warning into impact exactly once, including if
  /// the game was saved in the last frame of the warning.
  mutating func advanceRite(
    _ g: inout Colossus, _ dt: Float, _ layer: inout Abyss, _ events: inout [Sound]
  ) {
    var state = g.rite
    if state.remaining > 0 {
      state.remaining = max(0, state.remaining - dt)
      if state.remaining == 0, let mark = state.response {
        let amount: Float = state.opened == 1 ? 10 : 14
        for i in animals.indices where animals[i].hp > 0 && state.covers(animals[i].pos) {
          let d = animals[i].pos - mark
          let impulse: V
          switch g.kind {
          case .leviathan: impulse = (g.pos - animals[i].pos).unit
          case .devourer: impulse = g.forward
          case .ancient: impulse = d.unit
          case .mother: continue
          }
          let push = impulse.length < 0.1 ? g.forward : impulse
          hurt(i, amount, push * 4.6, cause: .titan(g.kind), contact: -d)
        }
        state.response = nil
        events.append(.tide)
      }
      g.bond = state
      return
    }
    guard g.kind == .mother, let target = g.target else { return }
    if (target - player.pos).length < 0.80 + 0.55 * player.size {
      state.contact += dt
      if state.contact >= Covenant.attune {
        g.unlock(at: player.pos)
        if g.released { layer.award(.mother) }
        events.append(g.released ? .molt : .feed)
        return
      }
    } else {
      guard state.contact > 0 else { return }
      state.contact = max(0, state.contact - dt * 1.5)
    }
    g.bond = state
  }

  /// Grafts are acquired in the current lifetime. They do not consume
  /// mutation sockets, rewrite the genome, or travel with a new hatchling.
  mutating func graftMetabolism(dt: Float, previousKills: Int) {
    guard !dead, let joins = abyss?.symbionts else { return }
    if joins.contains(.devourer) && kills > previousKills {
      animals[0].hp = min(100, player.hp + 8)
    }
    if joins.contains(.mother) && Self.vents.contains(where: {
      let d = ($0 - player.pos).length
      return d >= Self.ventRadius && d < Self.ventRadius + 1.6
    }) {
      animals[0].energy = min(100, player.energy + 5.2 * dt)
    }
  }
}
