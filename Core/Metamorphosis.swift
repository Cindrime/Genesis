import Foundation

/// A laboratory projection. Purchases are committed by World.evolve and World.specialize.
struct MutationStudy: Equatable {
  var gene: Gene
  var trait: Trait?
  var fins: FinPath = .jet
  var fraction: Float = 1

  init(_ dna: DNA, imprint: Gene? = nil) {
    gene = imprint ?? Gene.allCases.first(where: { dna[$0] < 2 }) ?? .fin
  }

  func projection(of world: World) -> World? {
    if let trait { return world.traitProjection(trait, fraction: fraction) }
    guard !world.dead, world.player.dna[gene] < 2, fraction.isFinite, fraction > 0 else {
      return nil
    }
    var sample = world
    sample.install(gene, fins: fins)
    // Buds reach adult dimensions at 80% of the in-game molt.
    let amount = min(1, fraction)
    if amount == 1 {
      sample.animals[0].play(.idle, 1)
    } else {
      sample.animals[0].remaining = (1 - 0.8 * amount) * sample.player.duration
    }
    return sample
  }
}

extension World {
  fileprivate mutating func install(_ gene: Gene, fins: FinPath) {
    mutations = history + [gene]
    if gene == .fin && player.dna[.fin] == 1 { animals[0].dna.finPath = fins }
    animals[0].dna.ranks[gene.rawValue] += 1
    animals[0].play(.molt, 1.6)
  }

  @discardableResult mutating func evolve(_ g: Gene, fins: FinPath = .jet) -> Bool {
    let cost = player.dna.price(g)
    guard kills >= requiredKills, !dead, player.dna[g] < 2, mass >= cost else { return false }
    mass -= cost
    install(g, fins: fins)
    return true
  }
}

extension Animal {
  var transforming: Bool { action == .molt && remaining > 0 }

  /// A single eased arc rejoins the swimmer’s heading without reversing at the end.
  func moltAngle(start: Float, drift: Float) -> Float {
    let t = min(1, max(0, progress))
    let ease = t * t * (3 - 2 * t)
    let delta = atan2(sin(yaw - start), cos(yaw - start))
    return start + (2 * Float.pi + delta) * ease + drift * (1 - ease)
  }

  var moltSize: Float {
    guard transforming, dna.lastTrait == nil else { return size }
    if dna.total == 0 { return size * (0.06 + 0.94 * sqrt(max(0, progress))) }
    let previous = DNA.size(at: dna.total - 1)
    let t = min(1, max(0, progress / 0.8))
    return previous + (size - previous) * t * t * (3 - 2 * t)
  }
}
