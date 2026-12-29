import Foundation

/// A frozen inheritance decision. Reloading, feeding or evolving later cannot reroll an egg.
struct BroodEgg: Codable, Equatable {
  static let duration: Float = 12
  let dna: DNA
  let inherited: [Gene]
  let novelty: Gene?
  var warmth: Float = 0

  var progress: Float { warmth / Self.duration }
  var ripe: Bool { warmth >= Self.duration }
  var history: [Gene] { inherited + (novelty.map { [$0] } ?? []) }
  var pigment: V3 { (novelty ?? inherited.first ?? .fin).pigment }
  var traits: String { inherited.map(\.name).joined(separator: " · ") }

  /// Legacy runs may have no purchase ledger. They can still donate real ranks,
  /// but the original sequence is left unknown in the historical record.
  static func lay(in world: World, index: Int, generation: Int) -> Self {
    let dna = world.player.dna
    let sorted = Gene.allCases.flatMap { Array(repeating: $0, count: Int(dna[$0])) }
    let pool = world.history.count == dna.total ? world.history : sorted
    let count = min(3, (pool.count + 1) / 2)
    var entropy = world.seed ^ UInt64(world.tick) ^ (UInt64(generation) << 28) ^ UInt64(index)
    func draw(_ limit: Int) -> Int {
      entropy = entropy &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
      return Int(entropy >> 32) % limit
    }
    let inherited: [Gene]
    switch index {
    case 0: inherited = Array(pool.prefix(count))
    case 1: inherited = Array(pool.reversed().prefix(count))
    default:
      var remaining = pool
      var sample = [Gene]()
      for _ in 0..<count { sample.append(remaining.remove(at: draw(remaining.count))) }
      inherited = sample
    }
    var child = DNA()
    for gene in inherited { child.ranks[gene.rawValue] += 1 }
    // One compatible first-tier graft can survive. Later tiers must be earned again.
    if let graft = dna.specializations.first(where: { $0.tier == 1 && child[$0.family] > 0 }) {
      child.genome = Genome([.init(trait: graft, after: child.total)])
    }
    var novelty: Gene?
    let siblings = world.family?.eggs.map { $0.dna.ranks } ?? []
    if index == 1 || (index == 2 && (draw(3) == 0 || siblings.contains(child.ranks))) {
      // The parent can molt between eggs. Exclude every identical sibling even
      // when the new sample has as many ranks as a previous surprise.
      let candidates = Gene.allCases.filter { gene in
        guard child[gene] == 0 else { return false }
        var ranks = child.ranks
        ranks[gene.rawValue] += 1
        return !siblings.contains(ranks)
      }
      let missing = candidates.filter { dna[$0] == 0 }
      let pool = missing.isEmpty ? candidates : missing
      let fresh = pool.filter { $0 != world.family?.eggs.last?.novelty }
      let options = fresh.isEmpty ? pool : fresh
      let gene = options[draw(options.count)]
      novelty = gene
      child.ranks[gene.rawValue] += 1
    }
    if child[.fin] == 2 { child.finPath = dna.finPath ?? .jet }
    return Self(dna: child, inherited: inherited, novelty: novelty)
  }

  fileprivate func valid(parent: DNA) -> Bool {
    guard (0...Self.duration).contains(warmth), (1...3).contains(inherited.count),
      dna.validPedigree(history), dna.total == history.count,
      (dna[.fin] == 2) == (dna.finPath != nil),
      novelty.map({ !inherited.contains($0) }) ?? true,
      dna.specializations.count <= 1,
      dna.specializations.allSatisfy({
        $0.tier == 1 && inherited.contains($0.family) && parent.specializations.contains($0)
      })
    else { return false }
    if dna[.fin] == 2, dna.finPath != (parent.finPath ?? .jet) { return false }
    return Gene.allCases.allSatisfy { gene in
      inherited.filter { $0 == gene }.count <= parent.ranks[gene.rawValue]
    }
  }

  fileprivate func grew(into adult: DNA, history: [Gene]) -> Bool {
    history.starts(with: self.history)
      && adult.specializations.starts(with: dna.specializations)
      && (dna[.fin] != 2 || adult.finPath == dna.finPath)
  }
}

extension DNA {
  fileprivate func validPedigree(_ history: [Gene]) -> Bool {
    guard ranks.count == Gene.allCases.count, ranks.allSatisfy({ (0...2).contains($0) }),
      history.count <= total, validTraits(history: history)
    else { return false }
    return Gene.allCases.allSatisfy { gene in
      history.filter { $0 == gene }.count <= ranks[gene.rawValue]
    }
  }
}

struct BroodBranch: Codable, Equatable {
  let parent: DNA
  let history: [Gene]
  let endTick: Int
  let eggs: [BroodEgg]
  let chosen: Int?

  var crest: Gene? { history.count == 16 ? history.first : nil }
}

struct FamilyBook: Codable, Equatable {
  static let memory = 8
  static let capacity = 3
  static let nestCost = 4
  static let eggCost = 3
  static let radius: Float = 4.5
  let nest: V
  var generation = 1
  var eggs = [BroodEgg]()
  var past = [BroodBranch]()

  static func safe(_ site: V) -> Bool {
    site.length <= 20 && World.vents.allSatisfy { (site - $0).length > World.ventRadius + 2 }
  }
  var firstRipe: Int? { eggs.firstIndex(where: \.ripe) }
  var ripeCount: Int { eggs.filter(\.ripe).count }

  func valid(in world: World) -> Bool {
    guard Self.safe(nest), (1...100_000_000).contains(generation),
      past.count == min(Self.memory, generation - 1),
      eggs.count <= Self.capacity, world.player.dna.validPedigree(world.history),
      eggs.allSatisfy({ $0.valid(parent: world.player.dna) })
    else { return false }
    var previous: BroodEgg?
    var last = 0
    for branch in past {
      guard branch.endTick > last, branch.endTick <= world.tick,
        branch.parent.validPedigree(branch.history),
        previous?.grew(into: branch.parent, history: branch.history) ?? true,
        branch.eggs.count <= Self.capacity, let choice = branch.chosen,
        branch.eggs.indices.contains(choice), branch.eggs[choice].ripe,
        branch.eggs.allSatisfy({ $0.valid(parent: branch.parent) })
      else { return false }
      previous = branch.eggs[choice]
      last = branch.endTick
    }
    return previous?.grew(into: world.player.dna, history: world.history) ?? true
  }
}

extension World {
  var closedNest: Bool { dead && family != nil }
  var currentLifeSeconds: Int {
    guard let birth = family?.past.last?.endTick else { return Int(clock) }
    return max(0, tick - birth) / 60
  }
  var succession: Bool { dead && family?.firstRipe != nil }
  var hatching: Bool { player.transforming && family?.past.last?.endTick == tick }
  var atNest: Bool {
    if onLand { return false }
    guard let site = family?.nest else { return false }
    return ocean.depth < 10 && (player.pos - site).length <= FamilyBook.radius
  }
  var guardingHatchling: Bool {
    guard let birth = family?.past.last?.endTick else { return false }
    return tick - birth < 420 && atNest && player.cooldown <= 0
  }
  var nestBearing: String {
    guard let nest = family?.nest else { return "" }
    if ocean.depth >= 10 { return "Risali a meno di 10 m" }
    let d = nest - player.pos
    if atNest { return "Vicino al nido" }
    let index = (Int((atan2(d.y, d.x) * 4 / .pi).rounded()) + 8) % 8
    let arrow = ["→", "↘", "↓", "↙", "←", "↖", "↑", "↗"][index]
    return "Nido \(arrow) \(Int(d.length.rounded())) m"
  }
  var nestHint: String? {
    if onLand { return nil }
    guard let family else {
      return player.dna.total >= 2 && mass >= FamilyBook.nestCost && tick % 1200 < 150
        ? "Nido disponibile · Apri la pausa" : nil
    }
    if guardingHatchling { return "Protezione del nido" }
    if let next = family.eggs.first(where: { !$0.ripe }) {
      return "\(nestBearing) · \(Int(next.progress * 100))%"
    }
    if tick % 900 >= 150 { return nil }
    return family.eggs.isEmpty ? nestBearing : "Uova mature · \(family.ripeCount)"
  }
  var broodCost: Int { family == nil ? FamilyBook.nestCost : FamilyBook.eggCost }
  var broodBlock: String? {
    if onLand { return "Torna alle acque della Culla" }
    if dead { return "Ciclo concluso" }
    if family?.eggs.count == FamilyBook.capacity { return "Nido completo" }
    if player.dna.total < 2 { return "Sviluppa due gradi di base" }
    if player.transforming { return "Termina la muta" }
    if ocean.depth >= 10 { return "Risali a meno di 10 m" }
    if family == nil && !FamilyBook.safe(player.pos) {
      return "Allontanati dai margini e dalle sorgenti"
    }
    if family != nil && !atNest { return nestBearing }
    if mass < broodCost { return "Manca biomassa · \(broodCost - mass)" }
    return nil
  }
  @discardableResult
  mutating func tendNest() -> Bool {
    guard broodBlock == nil else { return false }
    mass -= broodCost
    if var book = family {
      book.eggs.append(.lay(in: self, index: book.eggs.count, generation: book.generation))
      family = book
    } else {
      family = FamilyBook(nest: player.pos)
    }
    return true
  }

  /// Warmth advances on simulation ticks only. A meal shares nutrients with all embryos.
  mutating func incubate(_ dt: Float, _ sounds: inout [Sound]) {
    guard !dead, let eggs = family?.eggs, eggs.contains(where: { !$0.ripe }) else { return }
    let meal: Float = sounds.contains(.feed) ? 1.5 : 0
    let amount = max(0, dt) * (atNest ? 1 : 1 / 3) + meal
    var next = eggs
    var matured = false
    for index in next.indices where !next[index].ripe {
      next[index].warmth = min(BroodEgg.duration, next[index].warmth + amount)
      if next[index].warmth >= BroodEgg.duration - 0.0005 {
        next[index].warmth = BroodEgg.duration
        matured = true
      }
    }
    family?.eggs = next
    if matured { sounds.append(.molt) }
  }

  /// Offset zero is the present. Past entries are immutable, newest first in the UI.
  func familyBranch(_ offset: Int, chosen: Int? = nil) -> BroodBranch? {
    if offset == 0 {
      return BroodBranch(
        parent: player.dna, history: history, endTick: tick,
        eggs: family?.eggs ?? [], chosen: chosen)
    }
    guard let past = family?.past, offset > 0, offset <= past.count else { return nil }
    return past[past.count - offset]
  }

  /// Build a value copy; the UI commits the new generation to disk before adopting it.
  func hatch(_ index: Int) -> World? {
    guard dead, var book = family, book.eggs.indices.contains(index), book.eggs[index].ripe,
      let branch = familyBranch(0, chosen: index)
    else { return nil }
    let egg = book.eggs[index]
    book.past.append(branch)
    if book.past.count > FamilyBook.memory { book.past.removeFirst() }
    book.generation += 1
    book.eggs.removeAll()
    var next = self
    next.restoreNatalWaters()
    next.family = book
    next.animals[0] = Animal(.genesis, book.nest)
    next.animals[0].dna = egg.dna
    next.animals[0].immunity = 3
    next.animals[0].play(.molt, 1.6)
    next.mutations = egg.history
    next.trials = nil
    next.kills = 0
    next.mass = 0
    next.abyss = nil
    next.defeat = nil
    next.homecoming = nil
    next.heldPrey = nil
    next.cancelCharge()
    next.threats = false
    next.predatorGrip = nil
    next.focusLeft = nil
    next.animals[0].trauma = Trauma(respite: 8)
    for i in next.animals.indices.dropFirst() {
      next.animals[i].discharge = nil
      next.animals[i].ambush = nil
      next.animals[i].wounds?.tether = 0
    }
    return next
  }
}
