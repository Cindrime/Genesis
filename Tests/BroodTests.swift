import Foundation
import XCTest

@testable import GenesisCore

final class BroodTests: XCTestCase {
  private func founder(seed: UInt64 = 99, genes: [Gene] = [.fin, .fin, .repair, .thorn, .volt])
    -> World
  {
    var w = World(seed: seed)
    w.animals = [w.player]
    w.mass = 2000
    w.kills = 8
    for g in genes { XCTAssertTrue(w.evolve(g, fins: .sail)) }
    w.animals[0].play(.idle, 0.1)
    w.food = []
    return w
  }

  private func brood() -> World {
    var w = founder()
    for _ in 0...3 { XCTAssertTrue(w.tendNest()) }
    return w
  }

  private func incubate(_ w: inout World, ticks: Int = 735) {
    let center = w.player.pos
    for _ in 0..<ticks { _ = w.step(Input(move: (center - w.player.pos).limited(0.5))) }
  }

  private func lost() -> World {
    var w = brood()
    incubate(&w)
    w.hurt(0, 1000, .zero, cause: .exhaustion)
    return w
  }

  func testOffspringCannotFarmStarterDoses() throws {
    var w = brood()
    incubate(&w)
    XCTAssertEqual(w.firstDose(.amber, owned: [.amber]), 6)
    w.hurt(0, 1000, .zero, cause: .exhaustion)
    var child = try XCTUnwrap(w.hatch(0))
    child.animals[0].play(.idle, 0.1)
    child = try XCTUnwrap(Archive.restore(Archive.pack(child)))
    XCTAssertEqual(child.mass, 0)
    XCTAssertNil(child.firstDose(.amber, owned: [.amber]))
    XCTAssertEqual(child.firstDose(.azure, owned: [.azure]), 4)
    var fresh = World(seed: 99)
    XCTAssertEqual(fresh.firstDose(.amber, owned: [.amber]), 6)
  }

  func testNestGuardrailsAndPayments() {
    var infant = World(seed: 31)
    infant.mass = 10
    XCTAssertFalse(infant.tendNest())
    var w = founder()
    w.animals[0].play(.molt, 0.5)
    XCTAssertFalse(w.tendNest())
    w.animals[0].play(.idle, 0.1)
    w.mass = 3
    XCTAssertFalse(w.tendNest())
    w.mass = 30
    w.abyss = Abyss()
    w.abyss?.depth = 10
    w.abyss?.deepest = 10
    XCTAssertFalse(w.tendNest())
    w.abyss = nil
    w.animals[0].pos = [21, 0]
    XCTAssertFalse(w.tendNest())
    w.animals[0].pos = World.vents[0]
    XCTAssertFalse(w.tendNest())
    w.animals[0].pos = [1, 0]
    XCTAssertTrue(w.tendNest())
    XCTAssertEqual(w.mass, 26)
    w.animals[0].pos = [6, 0]
    XCTAssertFalse(w.tendNest())
    XCTAssertEqual(w.nestBearing, "Nido ← 5 m")
    w.animals[0].pos = [1, 0]
    for _ in 1...3 { XCTAssertTrue(w.tendNest()) }
    XCTAssertFalse(w.tendNest())
    XCTAssertEqual(w.family?.eggs.count, 3)
    XCTAssertEqual(w.mass, 17)
  }

  func testEggSnapshotsAndInheritedSpecialization() throws {
    var w = founder()
    XCTAssertTrue(w.specialize(.foil))
    w.animals[0].play(.idle, 0.1)
    let seed = w.seed
    for _ in 0...3 { XCTAssertTrue(w.tendNest()) }
    let eggs = try XCTUnwrap(w.family?.eggs)
    XCTAssertEqual(seed, w.seed)
    XCTAssertEqual(eggs[0].inherited, [.fin, .fin, .repair])
    XCTAssertEqual(eggs[0].dna.finPath, .sail)
    XCTAssertEqual(eggs[0].dna.specializations, [.foil])
    XCTAssertNil(eggs[0].novelty)
    XCTAssertEqual(eggs[1].inherited, [.volt, .thorn, .repair])
    XCTAssertEqual(eggs[1].dna.specializations, [])
    let surprise = try XCTUnwrap(eggs[1].novelty)
    XCTAssertEqual(w.player.dna[surprise], 0)
    XCTAssertEqual(eggs[1].dna[surprise], 1)
    XCTAssertTrue(w.evolve(surprise))
    XCTAssertEqual(w.family?.eggs, eggs)
    let restored = try XCTUnwrap(Archive.restore(Archive.pack(w)))
    XCTAssertEqual(restored.family?.eggs, eggs)
    XCTAssertEqual(restored.familyBranch(0)?.parent, restored.player.dna)
    var first = restored
    incubate(&first)
    first.hurt(0, 1000, .zero)
    let heir = try XCTUnwrap(first.hatch(0))
    XCTAssertEqual(heir.player.dna.specializations, [.foil])
    XCTAssertEqual(heir.player.dna.finPath, .sail)
    XCTAssertNotNil(try Archive.restore(Archive.pack(heir)))
  }

  func testQuietWaterAndMealsSpeedIncubation() throws {
    var near = brood()
    var far = near
    far.animals[0].pos = [7, 0]
    near.food = [near.player.pos]
    XCTAssertTrue(near.step(Input()).contains(.feed))
    _ = far.step(Input())
    incubate(&near, ticks: 120)
    incubate(&far, ticks: 120)
    let fed = try XCTUnwrap(near.family?.eggs.first)
    let alone = try XCTUnwrap(far.family?.eggs.first)
    XCTAssertGreaterThan(fed.warmth, 3.45)
    XCTAssertEqual(alone.warmth, 121 / 180, accuracy: 0.001)
    var cues = 0
    for _ in 0..<730 { cues += near.step(Input()).filter({ $0 == .molt }).count }
    XCTAssertEqual(cues, 1)
    XCTAssertEqual(near.family?.ripeCount, 3)
    XCTAssertFalse(near.succession)
    XCTAssertNil(near.hatch(0))
    near.hurt(0, 1000, .zero)
    let frozen = near.family
    incubate(&near, ticks: 100)
    XCTAssertEqual(frozen, near.family)
    XCTAssertTrue(near.succession)
    far.hurt(0, 1000, .zero)
    XCTAssertFalse(far.succession)
    XCTAssertNil(far.hatch(0))
  }

  func testHatchIsTransactionalAndLeavesLivingOceanIntact() throws {
    var parent = lost()
    parent.animals.append(Animal(.dart, [7, 0]))
    parent.food = [[-1, 5], [2, -2]]
    parent.abyss = Abyss()
    parent.abyss?.depth = 74
    parent.abyss?.deepest = 100
    parent.storedCharge = 0.4
    parent.threats = true
    let disk = try Archive.pack(parent)
    XCTAssertNil(parent.hatch(-1))
    XCTAssertNil(parent.hatch(Int.max))
    let baby = try XCTUnwrap(parent.hatch(1))
    XCTAssertEqual(try Archive.pack(parent), disk)
    XCTAssertEqual(baby.tick, parent.tick)
    XCTAssertEqual(baby.clock, parent.clock)
    XCTAssertEqual(baby.seed, parent.seed)
    XCTAssertEqual(baby.animals[1].pos, parent.animals[1].pos)
    XCTAssertEqual(baby.food, parent.food)
    XCTAssertEqual(baby.player.pos, parent.family?.nest)
    XCTAssertEqual(baby.family?.generation, 2)
    XCTAssertEqual(baby.family?.eggs, [])
    XCTAssertEqual(baby.history, parent.family?.eggs[1].history)
    XCTAssertEqual(baby.familyBranch(1)?.chosen, 1)
    XCTAssertEqual(baby.familyBranch(1)?.parent, parent.player.dna)
    XCTAssertEqual(baby.player.dna, parent.family?.eggs[1].dna)
    XCTAssertNil(baby.familyBranch(-1))
    XCTAssertNil(baby.familyBranch(Int.max))
    XCTAssertEqual(baby.player.hp, 100)
    XCTAssertEqual(baby.player.energy, 100)
    XCTAssertTrue(baby.player.transforming)
    XCTAssertNil(baby.defeat)
    XCTAssertNil(baby.homecoming)
    XCTAssertEqual(baby.mass, 0)
    XCTAssertEqual(baby.kills, 0)
    XCTAssertEqual(baby.chargeLevel, 0)
    XCTAssertEqual(baby.ocean.depth, 0)
    XCTAssertTrue(baby.sheltered)
    var playing = try XCTUnwrap(Archive.restore(Archive.pack(baby)))
    playing.food = [playing.player.pos]
    playing.animals[0].play(.idle, 0.1)
    XCTAssertTrue(playing.step(Input()).contains(.feed))
    XCTAssertGreaterThan(playing.mass, 0)
    playing.tick += 420
    XCTAssertFalse(playing.sheltered)
    XCTAssertNil(playing.hatch(0))
  }

  func testInterruptedDeathAndFailedCommitKeepOnlyTheHeirs() throws {
    let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: false)
    defer { try? FileManager.default.removeItem(at: dir) }
    let slot = SaveSlot(directory: dir)
    var dead = brood()
    try slot.save(dead, fresh: true)
    incubate(&dead)
    dead.hurt(0, 1000, .zero)
    XCTAssertEqual(dead.player.remaining, 1)
    try slot.save(dead)
    guard case .familyEnd(let loaded, recovered: false) = slot.load() else {
      return XCTFail("Death erased succession")
    }
    XCTAssertEqual(loaded.family, dead.family)
    let child = try XCTUnwrap(loaded.hatch(2))
    XCTAssertThrowsError(try slot.save(child)) { error in
      XCTAssertEqual(error as? SaveSlot.Failure, .ended)
    }
    let interrupted = SaveSlot(directory: dir) { _, _ in throw SaveSlot.Failure.unreadable }
    XCTAssertThrowsError(try interrupted.save(child, fresh: true))
    guard case .familyEnd = slot.load() else { return XCTFail("Heirs lost") }
    try slot.save(loaded)
    try Data().write(to: dir.appendingPathComponent("ocean-v1.json"))
    guard case .familyEnd(let recovered, recovered: true) = slot.load() else {
      return XCTFail("Backup lost heirs")
    }
    XCTAssertEqual(recovered.family, dead.family)
    try slot.save(child, fresh: true)
    try Data().write(to: dir.appendingPathComponent("ocean-v1.json"))
    guard case .recovered(let restored) = slot.load() else { return XCTFail("No child") }
    XCTAssertEqual(restored.family, child.family)
    XCTAssertFalse(restored.dead)
    var young = brood()
    young.hurt(0, 1000, .zero)
    try slot.save(young, fresh: true)
    guard case .familyEnd(let memorial, _) = slot.load() else { return XCTFail("Memorial missing") }
    XCTAssertFalse(memorial.succession)
    XCTAssertNil(memorial.hatch(0))
  }

  func testArchiveRejectsBrokenPedigrees() throws {
    let seed = lost()
    var w = try XCTUnwrap(seed.hatch(0))
    XCTAssertNotNil(try Archive.restore(Archive.pack(w)))
    w.family?.generation = Int.max
    XCTAssertNil(try Archive.restore(Archive.pack(w)))
    w = try XCTUnwrap(seed.hatch(0))
    w.animals[0].dna = DNA()
    w.mutations = []
    XCTAssertNil(try Archive.restore(Archive.pack(w)))
    w = seed
    w.family?.eggs[1].warmth = 13
    XCTAssertNil(try Archive.restore(Archive.pack(w)))
    w = seed
    w.family?.eggs.append(contentsOf: seed.family?.eggs ?? [])
    XCTAssertNil(try Archive.restore(Archive.pack(w)))
    var bad = DNA()
    bad.ranks = []
    w = seed
    w.family?.eggs[0] = BroodEgg(dna: bad, inherited: [.fin], novelty: nil)
    XCTAssertNil(try Archive.restore(Archive.pack(w)))
    w = seed
    w.family?.past = [BroodBranch(parent: bad, history: [], endTick: 1, eggs: [], chosen: Int.min)]
    w.family?.generation = 2
    XCTAssertNil(try Archive.restore(Archive.pack(w)))
  }

  func testBoundedHistoryAndExtremeGenomes() throws {
    var w = founder(genes: Gene.allCases + Gene.allCases)
    XCTAssertTrue(w.tendNest())
    for i in 1...12 {
      w.animals[0].play(.idle, 0.1)
      w.mass = 2000
      w.kills = 10
      while w.player.dna.total < 3 {
        let g = try XCTUnwrap(Gene.allCases.first { w.player.dna[$0] < 2 })
        XCTAssertTrue(w.evolve(g))
      }
      w.animals[0].play(.idle, 0.1)
      for _ in 0..<3 { XCTAssertTrue(w.tendNest()) }
      var sounds = [Sound]()
      w.tick += 720
      w.incubate(12, &sounds)
      w.hurt(0, 1000, .zero)
      w = try XCTUnwrap(w.hatch(i % 3))
      w = try XCTUnwrap(Archive.restore(Archive.pack(w)))
      XCTAssertEqual(w.family?.generation, 1 + i)
      XCTAssertEqual(w.family?.past.count, min(i, FamilyBook.memory))
      XCTAssertNotNil(w.ancestor(w.history.count))
    }
    XCTAssertNil(w.familyBranch(9))
    XCTAssertNotNil(w.familyBranch(8))
  }

  func testDeterministicAndLegacyInheritance() throws {
    var seen = Set<Gene>()
    for seed in 1...48 {
      var a = founder(seed: UInt64(seed), genes: [.fin, .fin])
      a.mutations = nil
      var b = a
      for _ in 0...3 {
        XCTAssertTrue(a.tendNest())
        XCTAssertTrue(b.tendNest())
      }
      let eggs = try XCTUnwrap(a.family?.eggs)
      seen.insert(try XCTUnwrap(eggs[1].novelty))
      XCTAssertEqual(eggs, b.family?.eggs)
      XCTAssertNotEqual(eggs[0].dna, eggs[1].dna)
      XCTAssertNotEqual(eggs[0].dna, eggs[2].dna)
      XCTAssertNotEqual(eggs[1].dna, eggs[2].dna)
      XCTAssertEqual(a.history, [])
      XCTAssertNotNil(try Archive.restore(Archive.pack(a)))
    }
    XCTAssertGreaterThan(seen.count, 3)
  }

  func testChapterTrajectoryFromNestToFirstMeal() throws {
    var w = founder(seed: 71, genes: [.fin, .fin, .shell, .repair, .volt, .tendril])
    XCTAssertTrue(w.specialize(.foil))
    w.animals[0].play(.idle, 0.1)
    w.mass = 20
    for _ in 0..<3 { XCTAssertTrue(w.tendNest()) }
    XCTAssertEqual(w.mass, 10)
    w.food = [w.player.pos]
    incubate(&w, ticks: 203)
    XCTAssertTrue(w.family?.eggs.allSatisfy { (0.38...0.46).contains($0.progress) } == true)
    w.food = []
    incubate(&w, ticks: 570)
    XCTAssertTrue(w.tendNest())
    XCTAssertEqual(w.family?.ripeCount, 2)
    w.animals[0].hp = 0.01
    w.animals[0].energy = 0
    _ = w.step(Input())
    XCTAssertTrue(w.dead)
    let wake = try XCTUnwrap(Archive.restore(Archive.pack(w)))
    XCTAssertNil(wake.hatch(2))
    var baby = try XCTUnwrap(wake.hatch(1))
    XCTAssertTrue(baby.hatching)
    XCTAssertEqual(baby.currentLifeSeconds, 0)
    baby.animals[0].play(.idle, 0.1)
    baby.food = [baby.player.pos]
    incubate(&baby, ticks: 71)
    XCTAssertEqual(baby.currentLifeSeconds, 1)
    XCTAssertTrue(baby.sheltered)
    XCTAssertGreaterThan(baby.mass, 0)
    XCTAssertNotNil(try Archive.restore(Archive.pack(baby)))
  }

  func testSiblingsStayDistinctAcrossParentalMolts() throws {
    for tick in 1...96 {
      var w = founder(seed: UInt64(tick), genes: [.volt, .fin])
      w.tick = tick
      XCTAssertTrue(w.tendNest())
      for gene: Gene in [.fin, .volt, .shell] {
        XCTAssertTrue(w.evolve(gene))
        w.animals[0].play(.idle, 0.1)
        XCTAssertTrue(w.tendNest())
      }
      let eggs = try XCTUnwrap(w.family?.eggs)
      XCTAssertEqual(Set(eggs.map { $0.dna.ranks }).count, 3)
      XCTAssertNotNil(try Archive.restore(Archive.pack(w)))
    }
  }

  func testChorionClearsTheSensorHousingAndJournalDuringOrbit() {
    let shell = BroodMesh.chorion().vertices
    for aspect: Float in [1.33, 1.78, 2.165, 2.4] {
      var low = V(repeating: 1), high = V.zero
      for step in 0..<36 {
        let angle = Float(step) * .pi / 18
        let (distance, target) = BroodMesh.gallery(aspect: aspect, orbit: angle)
        let right = V3(cos(angle), 0, -sin(angle))
        let arm = V3(sin(angle), 0, cos(angle))
        let axis = arm * 0.5 + V3(0, sin(Float.pi / 3), 0)
        let down = arm * sin(Float.pi / 3) - V3(0, 0.5, 0)
        for i in 0..<3 {
          for beat: Float in [-1, 1] {
            let pos = BroodMesh.egg(i) + V3(0, 0.16 + beat * 0.065, 0) - target
            for vertex in shell {
              let p = pos + vertex.p * (0.63 * 1.17)
              let scale = BroodMesh.focalRatio / (distance - (p * axis).sum())
              let x = 0.5 + (p * right).sum() * scale / aspect
              let y = 0.5 + (p * down).sum() * scale
              low = V(min(low.x, x), min(low.y, y))
              high = V(max(high.x, x), max(high.y, y))
            }
          }
        }
      }
      XCTAssertGreaterThan(low.x, 0.07)
      XCTAssertLessThan(high.x, 0.51)
      XCTAssertGreaterThan(low.y, 0.11)
      XCTAssertLessThan(high.y, 0.87)
    }
  }

  func testGalleryMeshesAndPerfEnvelope() {
    var triangles = 0
    for mesh in [BroodMesh.rosette(), BroodMesh.chorion()]
      + (0..<3).map({ BroodMesh.filament(to: $0) })
    {
      XCTAssertFalse(mesh.indices.isEmpty)
      triangles += mesh.indices.count / 3
      XCTAssertTrue(mesh.indices.allSatisfy({ Int($0) < mesh.vertices.count }))
      XCTAssertTrue(
        mesh.vertices.allSatisfy {
          $0.p.x.isFinite && $0.p.y.isFinite && $0.p.z.isFinite
            && abs($0.n.x * $0.n.x + $0.n.y * $0.n.y + $0.n.z * $0.n.z - 1) < 0.001
        })
    }
    XCTAssertLessThan(triangles, 4500)
  }
}
