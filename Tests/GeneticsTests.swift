import XCTest

@testable import GenesisCore

final class GeneticsTests: XCTestCase {
  private func player(_ genes: [Gene], _ traits: [Trait] = []) -> World {
    var world = World(seed: 246)
    world.animals = [world.player]
    world.mass = 10_000
    world.kills = 5
    world.food = []
    for gene in genes { XCTAssertTrue(world.evolve(gene)) }
    for trait in traits { XCTAssertTrue(world.specialize(trait), trait.name) }
    world.animals[0].play(.idle, 1)
    return world
  }

  private func creature(_ kind: Species = .grazer, _ pos: V = [0, -1.5]) -> Animal {
    var other = Animal(kind, pos)
    other.hp = 100
    return other
  }

  private var apex: World { player(Gene.allCases + Gene.allCases) }

  func testCatalogueAndTwoOpposingLineages() throws {
    XCTAssertEqual(Trait.allCases.count, 48)
    XCTAssertEqual(Set(Trait.allCases.map(\.name)).count, 48)
    XCTAssertEqual(Set(Trait.allCases.map(\.effect)).count, 48)
    var endpoints = Set<V3>()
    var organisms = [DNA]()
    for branch in [0, 1] {
      var world = apex
      let history = world.history
      let imprint = try XCTUnwrap(world.imprint)
      for family in Gene.allCases {
        let path = Trait.tree(for: family).filter { $0.branch == branch }
        XCTAssertEqual(path.map(\.tier), [1, 2, 3])
        XCTAssertTrue(path[0].cost < path[1].cost && path[1].cost < path[2].cost)
        for trait in path {
          XCTAssertEqual(trait.family, family)
          XCTAssertTrue(world.hasAffordableTrait)
          let previous = world.player.dna
          let previousMass = world.mass
          let preview = try XCTUnwrap(world.traitProjection(trait, fraction: 0.5))
          XCTAssertEqual(preview.player.moltSize, previous.size)
          XCTAssertEqual(preview.player.progress, 0.4, accuracy: 0.0001)
          let parts = preview.player.dna.anatomy() + imprint.crown
          let buds = preview.growingParts(in: parts)
          let expected = 2 * (1 + previous.unlocks(trait).count)
          XCTAssertEqual(buds.count, expected)
          XCTAssertEqual(buds.count, parts.count - previous.anatomy().count - imprint.crown.count)
          let left = try XCTUnwrap(buds.sorted().first)
          XCTAssertTrue(
            endpoints.insert(parts[left].origin + parts[left].extent).inserted, trait.name)
          XCTAssertEqual(world.player.dna, previous)
          XCTAssertTrue(world.specialize(trait))
          XCTAssertEqual(world.mass, previousMass - trait.cost)
          XCTAssertEqual(world.history, history)
          XCTAssertEqual(world.imprint, imprint)
          XCTAssertEqual(world.player.dna.total, 16)
          XCTAssertEqual(world.player.dna.lastTrait, trait)
          XCTAssertNotEqual(world.player.dna.phenotype, previous.phenotype)
          XCTAssertEqual(world.player.dna, preview.player.dna)
          let locked = try XCTUnwrap(Trait.tree(for: family).first { $0.branch != branch })
          XCTAssertFalse(world.specialize(locked))
          XCTAssertFalse(world.specialize(trait))
          XCTAssertEqual(world.mass, previousMass - trait.cost)
          XCTAssertEqual(world.player.dna, preview.player.dna)
        }
      }
      XCTAssertEqual(world.player.dna.syntheses, Synthesis.allCases)
      XCTAssertEqual(world.player.dna.specializations.count, 24)
      XCTAssertFalse(world.hasAffordableTrait)
      XCTAssertEqual(Archive.restore(try Archive.pack(world))?.player.dna, world.player.dna)
      organisms.append(world.player.dna)
    }
    XCTAssertEqual(endpoints.count, 48)
    XCTAssertNotEqual(organisms[0].anatomy(), organisms[1].anatomy())
  }

  func testOfferPreviewFundsOrderingExclusivityAndDeath() throws {
    var w = player([])
    XCTAssertFalse(w.offer(.foil).previewable)
    XCTAssertFalse(w.specialize(.foil))
    XCTAssertTrue(w.evolve(.fin))
    w.mass = Trait.fan.cost - 1
    XCTAssertFalse(w.hasAffordableTrait)
    XCTAssertFalse(w.specialize(.fan))
    var study = MutationStudy(w.player.dna)
    study.gene = .fin
    study.trait = .fan
    study.fraction = 0
    XCTAssertNil(study.projection(of: w))
    study.fraction = .nan
    XCTAssertNil(study.projection(of: w))
    study.fraction = 1
    let preview = try XCTUnwrap(study.projection(of: w))
    XCTAssertEqual(preview.player.action, .idle)
    XCTAssertEqual(preview.player.dna.lastTrait, .fan)
    XCTAssertNil(w.player.dna.genome)
    XCTAssertEqual(preview.mass, w.mass)
    w.mass += 1
    XCTAssertTrue(w.hasAffordableTrait)
    XCTAssertTrue(w.specialize(.fan))
    XCTAssertFalse(w.offer(.foil).previewable)
    XCTAssertEqual(w.mass, 0)
    w.mass = 500
    XCTAssertFalse(w.specialize(.rudder))
    XCTAssertFalse(w.specialize(.slipstream))
    XCTAssertTrue(w.evolve(.repair))
    XCTAssertTrue(w.evolve(.thorn))
    XCTAssertEqual(w.focusTrait(for: .fin), .rudder)
    XCTAssertTrue(w.specialize(.rudder))
    XCTAssertTrue(w.evolve(.veil))
    XCTAssertTrue(w.evolve(.volt))
    XCTAssertFalse(w.specialize(.slipstream))
    XCTAssertTrue(w.evolve(.fin, fins: .sail))
    XCTAssertTrue(w.specialize(.slipstream))
    XCTAssertEqual(w.player.dna.finPath, .sail)
    XCTAssertEqual(w.history.count, 6)
    w.animals[0].hp = 0
    XCTAssertFalse(w.hasAffordableTrait)
    XCTAssertFalse(w.specialize(.suture))
    XCTAssertNil(w.traitProjection(.suture, fraction: 1))
  }

  func testAncestorKeepsOnlyExistingBranchesAndResumesMolt() throws {
    var w = player([.volt], [.coil])
    XCTAssertTrue(w.evolve(.fin))
    XCTAssertNil(w.player.dna.lastTrait)
    XCTAssertTrue(w.specialize(.foil))
    XCTAssertTrue(w.evolve(.tendril))
    XCTAssertTrue(w.specialize(.sucker))
    XCTAssertTrue(w.specialize(.keel))
    let copy = try XCTUnwrap(Archive.restore(Archive.pack(w)))
    XCTAssertEqual(copy.player.dna.specializations, [.coil, .foil, .sucker, .keel])
    XCTAssertEqual(copy.player.action, .molt)
    XCTAssertEqual(copy.growingParts(in: copy.player.dna.anatomy()).count, 2)
    XCTAssertEqual(copy.ancestor(0)?.player.dna.specializations, [])
    XCTAssertEqual(copy.ancestor(1)?.player.dna.specializations, [.coil])
    XCTAssertEqual(copy.ancestor(2)?.player.dna.syntheses, [.turbine])
    XCTAssertEqual(copy.ancestor(3)?.player.dna.syntheses, [.whip, .turbine])
  }

  func testMalformedLedgerRejectedAndLegacyRemainsNeutral() throws {
    var w = player([.fin, .volt, .fin])
    let clean = try Archive.pack(w)
    XCTAssertNil(Archive.restore(clean)?.player.dna.genome)
    XCTAssertEqual(Archive.restore(clean)?.player.dna.phenotype, .neutral)
    let foil = Genome.Graft(trait: .foil, after: 1)
    let keel = Genome.Graft(trait: .keel, after: 3)
    let fan = Genome.Graft(trait: .fan, after: 3)
    XCTAssertNil(Genome([]))
    XCTAssertNil(Genome([foil, foil]))
    XCTAssertNil(Genome([foil, fan]))
    XCTAssertNil(Genome([keel]))
    XCTAssertNil(Genome([foil, .init(trait: .keel, after: 1)]))
    XCTAssertNil(Genome([foil, keel, .init(trait: .lens, after: 2)]))
    XCTAssertNil(Genome([.init(trait: .coil, after: Int.max)]))
    XCTAssertThrowsError(
      try JSONDecoder().decode(Genome.self, from: JSONEncoder().encode([foil, fan])))
    w.animals[0].dna.genome = Genome([.init(trait: .coil, after: 1)])
    XCTAssertNil(Archive.restore(try Archive.pack(w)), "voltage did not exist after the first molt")
    w.animals[0].dna.genome = Genome([.init(trait: .suture, after: 2)])
    XCTAssertNil(Archive.restore(try Archive.pack(w)))
    w.animals[0].dna.genome = Genome([.init(trait: .foil, after: 4)])
    XCTAssertNil(Archive.restore(try Archive.pack(w)))
    w.animals[0].dna.genome = nil
    w.animals.append(Animal(.dart, [1, 1]))
    w.animals[1].dna.genome = Genome([foil])
    XCTAssertNil(Archive.restore(try Archive.pack(w)))
  }

  func testFiveAnimatedSynthesesAreSymmetricAndMoveIndependently() throws {
    var world = apex
    for family in Gene.allCases {
      XCTAssertTrue(world.specialize(Trait.tree(for: family)[0]))
    }
    let parts = world.player.dna.anatomy()
    for fusion in Synthesis.allCases {
      let pair = parts.filter { $0.synthesis == fusion }
      XCTAssertEqual(pair.count, 2)
      XCTAssertEqual(pair[0].origin.x, -pair[1].origin.x)
      XCTAssertEqual(pair[0].pigment, Float(8 + fusion.rawValue))
      var ordinary = pair
      ordinary[0].synthesis = nil
      ordinary[1].synthesis = nil
      var skin = Anatomy(parts: pair, detailed: true)
      var plain = Anatomy(parts: ordinary, detailed: true)
      let action: Motion
      switch fusion {
      case .whip: action = .bite
      case .guardPlate: action = .hit
      case .phantom: action = .swim
      case .forager: action = .idle
      case .turbine: action = .dash
      }
      skin.gatheringTarget = [-0.5, 0, -1.3]
      skin.pose(1.7, action, 0.5, 0)
      plain.pose(1.7, action, 0.5, 0)
      XCTAssertNotEqual(skin.vertices.map(\.p), plain.vertices.map(\.p))
      let first = skin.vertices.map(\.p)
      skin.pose(2.5, action, 0.5, 0)
      XCTAssertNotEqual(first, skin.vertices.map(\.p))
    }
    for high in [false, true] {
      var skin = Anatomy(parts: parts, detailed: high)
      for motion in Motion.allCases {
        skin.pose(1.42, motion, 0.46, 0.75)
        XCTAssertTrue(
          skin.vertices.allSatisfy {
            $0.p.x.isFinite && $0.p.y.isFinite && $0.p.z.isFinite
              && $0.n.x.isFinite && $0.n.y.isFinite && $0.n.z.isFinite
          })
      }
      skin.cloaked = true
      skin.pose(1.5, .swim, 0.5, 0)
      XCTAssertTrue(skin.vertices.allSatisfy { $0.light.x == -2 })
      skin.pose(1.5, .molt, 0.5, 0)
      XCTAssertTrue(skin.vertices.allSatisfy { $0.light.x == 2.5 })
    }
  }
}

extension GeneticsTests {
  func testMovementBranchesAndJetDrive() {
    let genes: [Gene] = [.fin, .fin, .volt, .thorn, .repair]
    var standard = player(genes)
    var racing = player(genes, [.foil, .keel, .afterburner, .coil])
    var sailing = player(genes, [.fan, .rudder, .slipstream])
    let dash = Input(move: [1, 0], dash: true)
    XCTAssertTrue(standard.step(dash).contains(.dash))
    XCTAssertTrue(racing.step(dash).contains(.dash))
    XCTAssertTrue(sailing.step(dash).contains(.dash))
    XCTAssertEqual(racing.player.energy - standard.player.energy, 4, accuracy: 0.001)
    XCTAssertEqual(racing.player.boost - standard.player.boost, 0.18, accuracy: 0.001)
    XCTAssertEqual(racing.player.rest - standard.player.rest, 0.3, accuracy: 0.001)
    XCTAssertGreaterThan(racing.player.vel.x, standard.player.vel.x)
    XCTAssertGreaterThan(abs(sailing.player.yaw), abs(standard.player.yaw))
    XCTAssertEqual(sailing.player.boost - standard.player.boost, -0.04, accuracy: 0.001)
    XCTAssertEqual(sailing.player.rest - standard.player.rest, -0.36, accuracy: 0.001)
    XCTAssertLessThan(sailing.player.energy, standard.player.energy)
    XCTAssertEqual(racing.player.dna.syntheses, [.turbine])
  }

  func testSeizingASecondBiteAndElectricWhips() throws {
    let genes: [Gene] = [.tendril, .tendril, .volt, .repair, .fin]
    var w = player(genes, [.sucker, .ligature, .maw, .capacitor])
    w.animals.append(creature())
    w.attack(0)
    XCTAssertEqual(w.animals[1].vel.y, 4.2, accuracy: 0.001)
    let strike = 100 - w.animals[1].hp
    XCTAssertEqual(strike, w.player.dna.power + 5 + 4)
    XCTAssertEqual(w.player.energy, 88)
    XCTAssertEqual(w.animals[1].wounds?.stun ?? 0, 0.39, accuracy: 0.001)
    XCTAssertEqual(w.animals[1].wounds?.tether ?? 0, 0.62, accuracy: 0.001)
    w.recover(1, 0.11)
    XCTAssertGreaterThan(try XCTUnwrap(w.grasp(at: 0.11)).weight, 0.9)
    w.recover(1, 0.37)
    w.animals[0].cooldown -= 0.48
    w.attack(0)
    XCTAssertEqual(100 - w.animals[1].hp - strike, strike + 7, accuracy: 0.001)
  }

  func testAutonomousPairTracksNearestSeedAndWeakensWhenInjured() throws {
    let genes: [Gene] = [.tendril, .tendril, .repair, .fin, .thorn]
    var w = player(genes, [.lash, .silk, .net])
    w.food = [[2.3, 0], [-1.9, 0]]
    XCTAssertNil(w.gatheringTarget)
    XCTAssertEqual(w.gatheringIndex, 1)
    w.drawFood(0.1)
    XCTAssertEqual(w.food[1].x, -1.74, accuracy: 0.001)
    w.animals[0].yaw = .pi / 2
    XCTAssertTrue(w.specialize(.pouch))
    XCTAssertLessThan(try XCTUnwrap(w.gatheringTarget).z, -1.5)
    w.drawFood(0.1)
    XCTAssertEqual(w.food[1].x, -1.44, accuracy: 0.001)
    w.animals[0].physiology = Physiology(leftLoss: 1)
    w.drawFood(0.1)
    XCTAssertEqual(w.food[1].x, -1.29, accuracy: 0.001)
    w.animals[0].physiology = nil
    w.animals[0].play(.idle, 1)
    let mass = w.mass
    XCTAssertTrue(w.step(Input()).contains(.feed))
    XCTAssertEqual(w.mass, mass + 1)
    XCTAssertEqual(w.gatheringIndex, 0)
    var ordinary = player(genes)
    ordinary.food = [[-1.29, 0]]
    XCTAssertFalse(ordinary.step(Input()).contains(.feed))
    XCTAssertGreaterThan(w.player.physicalRange(0), ordinary.player.physicalRange(0))
  }

  func testReactiveShellPoisonAndEmergencyArmor() {
    let genes: [Gene] = [.thorn, .shell, .thorn, .shell, .fin]
    var defender = player(genes, [.quill, .barb, .venom, .plating, .rivet, .vault])
    defender.animals.append(creature(.frenzy, [1.32, 0]))
    defender.animals[0].hp = 31
    defender.attack(1)
    let loss: Float = 12 * 1.45 * 1.25 * 1.35
    XCTAssertEqual(defender.animals[1].hp, 100 - loss, accuracy: 0.001)
    XCTAssertEqual(defender.animals[1].vel.x, 4.5, accuracy: 0.001)
    XCTAssertEqual(defender.animals[1].wounds?.poison, 2)
    XCTAssertEqual(abs(defender.player.vel.x), 1.8, accuracy: 0.001)
    let mitigated: Float = (11 + 5) * 0.88 / 1.76 * 0.76
    XCTAssertEqual(defender.player.hp, 31 - mitigated, accuracy: 0.001)
    defender.recover(1, 0.2)
    XCTAssertLessThan(defender.animals[1].hp, 100 - loss)
  }

  func testLancesReachBeyondNormalConeAndPierce() {
    let genes: [Gene] = [.thorn, .thorn, .fin, .shell, .antenna]
    var basic = player(genes)
    var lance = player(genes, [.caltrop, .splinter, .lance])
    let prey = creature(.grazer, [0, -2.84])
    basic.animals.append(prey)
    lance.animals.append(prey)
    XCTAssertTrue(basic.attackTargets(0, charge: 1).isEmpty)
    XCTAssertEqual(lance.attackTargets(0, charge: 1).count, 1)
    lance.attack(0, charge: 1)
    XCTAssertEqual(lance.player.energy, 87)
    let damage: Float = (basic.player.dna.power + 3) * 2.1 + 9
    XCTAssertEqual(100 - lance.animals[1].hp, damage, accuracy: 0.001)
    XCTAssertGreaterThan(lance.player.dna.armor, basic.player.dna.armor)
  }

  func testPressureChambersFilterHeatAndTitans() {
    let genes: [Gene] = [.shell, .shell, .repair, .volt, .antenna]
    var basic = player(genes)
    var deep = player(genes, [.chamber, .scale, .prism])
    XCTAssertEqual(deep.safeDepth, basic.safeDepth + 20)
    basic.hurt(0, 20, .zero, cause: .titan(.devourer))
    deep.hurt(0, 20, .zero, cause: .titan(.devourer))
    XCTAssertEqual(100 - deep.player.hp, (100 - basic.player.hp) * 0.7, accuracy: 0.001)
    let deepHP = deep.player.hp
    let plainHP = basic.player.hp
    basic.hurt(0, 20, .zero, cause: .vent)
    deep.hurt(0, 20, .zero, cause: .vent)
    XCTAssertEqual(deepHP - deep.player.hp, (plainHP - basic.player.hp) * 0.45, accuracy: 0.001)
  }

  func testChargedLightningForkAndConservingCoils() {
    let genes: [Gene] = [.volt, .volt, .repair, .thorn, .fin]
    var fork = player(genes, [.capacitor, .relay, .storm])
    var coil = player(genes, [.coil, .spark, .corona])
    fork.animals += [creature(), creature(.grazer, [3.5, -1.5])]
    coil.animals = [coil.player] + fork.animals.dropFirst()
    XCTAssertGreaterThan(
      coil.player.reachAgainst(coil.animals[1]), fork.player.reachAgainst(fork.animals[1]))
    fork.attack(0, charge: 0.6)
    coil.attack(0, charge: 0.6)
    XCTAssertEqual(fork.animals[2].hp, 69, accuracy: 0.001)
    XCTAssertEqual(coil.animals[2].hp, 100)
    XCTAssertEqual(coil.animals[1].hp - fork.animals[1].hp, 6, accuracy: 0.001)
    XCTAssertEqual(coil.player.energy - fork.player.energy, 5, accuracy: 0.001)
    XCTAssertEqual(fork.player.cooldown - coil.player.cooldown, 0.18, accuracy: 0.001)
  }

  func testAmbushRevealAndDodgeDecoy() {
    let genes: [Gene] = [.veil, .veil, .antenna, .shell, .fin]
    var covert = player(genes, [.diffuser, .shadow, .eclipse, .lens])
    var lure = player(genes, [.decoy, .mirage, .wisp])
    let observer = creature(.stalker, [0, -1.84])
    covert.animals[0].cooldown = -1
    covert.animals[0].intent = [0, -0.7]
    XCTAssertTrue(covert.player.concealed(from: observer))
    covert.animals.append(observer)
    covert.attack(0)
    XCTAssertFalse(covert.player.concealed(from: observer))
    let ambush = covert.player.dna.power * 1.35 + 8
    XCTAssertEqual(covert.animals[1].hp, 100 - ambush, accuracy: 0.001)
    lure.animals.append(creature(.stalker, [4.6, 0]))
    XCTAssertTrue(lure.step(Input(move: [1, 0], dash: true)).contains(.dash))
    XCTAssertTrue(lure.player.concealed(from: lure.animals[1]))
    XCTAssertGreaterThan(lure.player.immunity, 0.2)
    XCTAssertGreaterThan(lure.animals[1].cooldown, 0.6)
    XCTAssertEqual(lure.player.energy, 77, accuracy: 0.02)
  }

  func testSensoryRoutesChangeVisionHarvestAndCharge() {
    let genes: [Gene] = [.antenna, .antenna, .volt, .shell, .fin]
    var lens = player(genes, [.lens, .beacon, .spectrum])
    var radar = player(genes, [.scent, .radar, .reflex])
    let p = World.vents[0] - V(3.8, 0)
    lens.animals[0].pos = p
    radar.animals[0].pos = p
    lens.animals[0].vel = [3.5, 0]
    radar.animals[0].vel = [3.5, 0]
    XCTAssertNil(lens.ventAlert)
    XCTAssertEqual(radar.ventAlert?.index, 0)
    var sea = Abyss()
    sea.descend(1, 10, clock: 0)
    XCTAssertEqual(sea.sight(for: lens.player.dna), lens.player.dna.sight)
    XCTAssertLessThan(sea.sight(for: radar.player.dna), radar.player.dna.sight)
    var audio = [Sound]()
    lens.prepareCombat(Input(charge: true), 0.56, &audio)
    radar.prepareCombat(Input(charge: true), 0.56, &audio)
    XCTAssertEqual(radar.chargeLevel, 1)
    XCTAssertLessThan(lens.chargeLevel, 0.7)
    XCTAssertGreaterThan(radar.player.dna.phenotype.harvest, lens.player.dna.phenotype.harvest)
  }

  func testRepairTradeoffAgainstNutrientSymbionts() {
    let genes: [Gene] = [.repair, .repair, .fin, .tendril, .thorn]
    var healer = player(genes, [.suture, .graft, .renewal])
    var feeder = player(genes, [.pouch, .filter, .symbiont])
    healer.animals[0].wounds = Wounds(fin: 1)
    healer.animals[0].physiology = Physiology(leftLoss: 1)
    healer.animals[0].hp = 25
    healer.animals[0].energy = 40
    feeder.animals[0].wounds = healer.player.wounds
    feeder.animals[0].physiology = healer.player.physiology
    feeder.animals[0].hp = 25
    feeder.animals[0].energy = 40
    _ = healer.step(Input(), dt: 0.1)
    _ = feeder.step(Input(), dt: 0.1)
    XCTAssertGreaterThan(healer.player.hp, feeder.player.hp)
    XCTAssertLessThan(healer.player.energy, feeder.player.energy)
    XCTAssertLessThan(healer.player.injury, feeder.player.injury)
    XCTAssertLessThan(
      healer.player.physiology?.leftLoss ?? 1, feeder.player.physiology?.leftLoss ?? 1)
    let hp = feeder.player.hp
    feeder.hurt(0, 8, .zero, cause: .poison)
    XCTAssertEqual(feeder.player.hp, hp - 4, accuracy: 0.001)
    feeder.food = [feeder.player.pos]
    let energy = feeder.player.energy
    XCTAssertTrue(feeder.step(Input()).contains(.feed))
    XCTAssertGreaterThan(feeder.player.hp, hp)
    XCTAssertEqual(feeder.player.energy - energy, 23, accuracy: 0.15)
  }
}
