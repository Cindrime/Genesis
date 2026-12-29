import Foundation

struct Archive: Codable {
  let version: Int
  let world: World

  static func pack(_ world: World) throws -> Data {
    let encoder = JSONEncoder()
    encoder.outputFormatting = .sortedKeys
    return try encoder.encode(Archive(version: 2, world: world))
  }

  static func restore(_ data: Data) -> World? {
    guard data.count < 2_000_000, let a = try? JSONDecoder().decode(Self.self, from: data),
      (1...2).contains(a.version), a.world.isPlausible, a.world.trials?.valid(a.world) ?? true
    else { return nil }
    return a.world
  }
}

extension World {
  fileprivate var isPlausible: Bool {
    guard animals.first?.kind == .genesis, animals.count <= 128, defeat == nil || dead,
      animals.dropFirst().allSatisfy({ $0.kind != .genesis && $0.dna.genome == nil }),
      food.count <= 500, food.allSatisfy({ $0.length <= 22.01 }),
      (0...1_000_000_000).contains(tick), (0...20_000_000).contains(clock),
      cultures?.valid(at: tick) ?? true,
      (0...100_000_000).contains(mass), (0...100_000_000).contains(kills),
      (0...1).contains(chargeLevel), history.count <= 16,
      discoveries.count == Set(discoveries).count, !discoveries.contains(.genesis),
      ecology?.valid ?? true, abyss?.valid ?? true, animals.allSatisfy({ $0.isPlausible })
    else { return false }
    if let land = shore ?? dormantShore {
      guard land.valid(in: self), land.dormantCommunity(self).isPlausible else { return false }
    }
    guard player.dna.validTraits(history: history) else { return false }
    if let axis = lockedAim, chargeLevel <= 0 || abs(axis.length - 1) > 0.001 { return false }
    if let left = focusLeft, !(left > 0 && left <= Self.focusSpan) { return false }
    if let i = predatorGrip?.index {
      guard i > 0, animals.indices.contains(i), animals[i].dna[.tendril] > 0,
        animals[i].hp > 0, !dead, (player.wounds?.tether ?? 0) > 0 else { return false }
    }
    if let family, !family.valid(in: self) { return false }
    if let regions {
      guard regions.valid(in: self) else { return false }
    } else if animals.contains(where: { $0.province != nil }) { return false }
    if let i = heldPrey?.index {
      guard i > 0, animals.indices.contains(i), player.dna[.tendril] > 0,
        (animals[i].wounds?.tether ?? 0) > 0
      else { return false }
    }
    if let done = homecoming {
      guard (0...tick).contains(done.tick), (0...kills).contains(done.kills),
        done.depth >= 156, done.depth <= ocean.deepest, done.dna.ranks.count == Gene.allCases.count,
        done.dna.ranks.allSatisfy({ (0...2).contains($0) }), done.dna.stage == 3, done.dna.validTraits()
      else { return false }
    }
    return Gene.allCases.allSatisfy { gene in
      history.filter { $0 == gene }.count <= player.dna.ranks[gene.rawValue]
    }
  }
}

extension Animal {
  fileprivate var isPlausible: Bool {
    guard dna.ranks.count == Gene.allCases.count, dna.ranks.allSatisfy({ (0...2).contains($0) }),
      (0...100).contains(hp), (0...100).contains(energy),
      duration > 0, duration <= 60, (0...duration).contains(remaining),
      pos.length <= 22.01, vel.length < 500, intent.length < 10, home.length < 50,
      (0...1).contains(injury), (-1.01...1.01).contains(bend),
      discharge == nil || (kind == .frenzy && hp > 0 && discharge?.valid == true),
      trauma?.valid ?? true,
      ambush == nil || (kind == .stalker && hp > 0 && ambush?.valid == true),
      abs(wounds?.finSide ?? 1) == 1, (0...2.4).contains(wounds?.poison ?? 0),
      (0...1).contains(wounds?.stun ?? 0), (0...1).contains(wounds?.tether ?? 0),
      physiology?.valid ?? true, temperament?.valid ?? true, (0...1).contains(shockFactor),
      (0...100_000_000).contains(temperament?.generation ?? 0)
    else { return false }
    return true
  }
}
