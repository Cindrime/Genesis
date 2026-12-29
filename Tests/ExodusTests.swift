import Foundation
import XCTest

@testable import GenesisCore

final class ExodusTests: XCTestCase {
  private func specimen(_ genes: [Gene]) -> World {
    var w = World(seed: 113)
    w.mass = 500
    w.animals = [w.player]
    w.food = []
    for gene in genes { XCTAssertTrue(w.evolve(gene)) }
    w.animals[0].play(.idle, 0.1)
    return w
  }

  func testNonHuntingAscentUsesSimulationAndSurvivesReload() throws {
    var w = specimen([.fin, .shell, .repair, .antenna])
    XCTAssertEqual(w.chapter, .growth)
    XCTAssertEqual(World.pearlLabel(w.pearls), "1 perla")
    XCTAssertEqual(World.pearlLabel(0), "0 perle")
    XCTAssertEqual(World.pearlLabel(2), "2 perle")
    XCTAssertFalse(w.evolve(.veil))
    w.track(.fin)
    w.food = [.zero, .zero, .zero]
    for _ in 0..<3 { _ = w.step(Input(dash: true)) }
    XCTAssertTrue(w.mastery.earned(.fin))
    XCTAssertNil(w.mastery.tracked)
    w.track(.fin)
    XCTAssertNil(w.mastery.tracked)
    XCTAssertFalse(w.evolve(.veil))
    w.abyss = Abyss()
    w.abyss?.depth = 41
    w.food = [w.player.pos, w.player.pos, w.player.pos]
    for _ in 0..<3 { _ = w.step(Input()) }
    XCTAssertTrue(w.mastery.earned(.shell))
    XCTAssertTrue(w.evolve(.veil))
    XCTAssertEqual(w.chapter, .apex)
    for g: Gene in [.fin, .shell, .repair] { XCTAssertTrue(w.evolve(g)) }
    XCTAssertFalse(w.evolve(.volt))
    w.animals[0].play(.idle, 0.1)
    w.animals[0].hp = 60
    w.food = []
    w.animals.append(Animal(.warden, [6.8, 0]))
    for _ in 0..<360 {
      // Hold the observation target at the edge of sonar during the exercise.
      w.animals[1].pos = w.player.pos + [6.8, 0]
      _ = w.step(Input())
    }
    XCTAssertTrue(w.mastery.earned(.antenna))
    XCTAssertTrue(w.mastery.earned(.repair))
    XCTAssertEqual(w.kills, 0)
    w = try XCTUnwrap(Archive.restore(Archive.pack(w)))
    XCTAssertTrue(w.evolve(.volt))
    XCTAssertEqual(w.chapter, .giants)
    XCTAssertEqual(w.pearls, 7)
  }

  func testContactCountsOnlyRealHitsAndCounter() {
    var w = specimen([.tendril, .volt])
    w.attack(0)
    XCTAssertEqual(w.mastery.total, 0)
    w.animals.append(Animal(.grazer, [0.6, 0]))
    w.animals[0].cooldown = 0
    w.attack(0)
    XCTAssertEqual(w.mastery.count(.tendril), 0)
    XCTAssertEqual(w.mastery.count(.volt), 0)
    w.animals.append(Animal(.grazer, [1.9, 0]))
    w.animals.append(Animal(.grazer, [-1.9, 0]))
    w.animals[0].cooldown = 0
    w.attack(0)
    XCTAssertTrue(w.mastery.earned(.tendril))
    XCTAssertTrue(w.mastery.earned(.volt))
    var guarder = specimen([.thorn])
    guarder.animals.append(Animal(.warden, [1, 0]))
    let health = guarder.animals[1].hp
    guarder.attack(1)
    XCTAssertLessThan(guarder.animals[1].hp, health)
    XCTAssertTrue(guarder.mastery.earned(.thorn))
  }

  func testStealthRequiresDangerAndQuietJaw() {
    var w = specimen([.veil])
    w.food = Array(repeating: .zero, count: 4)
    _ = w.step(Input())
    w.animals.append(Animal(.warden, [4.5, 0]))
    _ = w.step(Input(attack: true))
    XCTAssertEqual(w.mastery.count(.veil), 0)
    w.animals[0].cooldown = 0
    _ = w.step(Input())
    _ = w.step(Input())
    XCTAssertTrue(w.mastery.earned(.veil))
  }

  func testCurrencyCannotSkipHuntsOrBeSpentTwice() throws {
    var w = specimen([.fin, .repair, .shell, .veil])
    w.animals[0].hp = 50
    w.animals[0].energy = 20
    for c in Culture.allCases { XCTAssertNotNil(w.firstDose(c, owned: [c])) }
    XCTAssertEqual(w.mastery.total, 0)
    XCTAssertEqual(w.pearls, 1)
    XCTAssertNil(w.exchange(.amber))
    XCTAssertFalse(w.evolve(.volt))
    w.food = [.zero, .zero, .zero]
    for _ in 0..<3 { _ = w.step(Input(dash: true)) }
    XCTAssertEqual(w.pearls, 2)
    for c in Culture.allCases {
      var shop = w
      let hp = shop.player.hp
      let energy = shop.player.energy
      XCTAssertEqual(shop.exchange(c), c.mass)
      XCTAssertEqual(shop.player.hp, min(100, hp + Float(c.health)), accuracy: 0.001)
      XCTAssertEqual(shop.player.energy, min(100, energy + Float(c.energy)), accuracy: 0.001)
      XCTAssertEqual(shop.mass, w.mass + c.mass)
      XCTAssertEqual(shop.incubationWait, 0)
      shop = try XCTUnwrap(Archive.restore(Archive.pack(shop)))
      XCTAssertEqual(shop.pearls, 0)
      XCTAssertNil(shop.exchange(c))
      XCTAssertFalse(shop.evolve(.volt))
    }
    for spent in [-2, 1, 4] {
      w.trials?.spent = spent
      XCTAssertNil(try Archive.restore(Archive.pack(w)))
    }
  }

  func testMalformedProgressAndOffspring() throws {
    var w = specimen([.fin, .shell, .repair, .veil])
    w.kills = 2
    XCTAssertTrue(w.evolve(.antenna))
    w.animals[0].play(.idle, 0.1)
    XCTAssertEqual(w.exchange(.amber), 6)
    w.track(.antenna)
    var json = try XCTUnwrap(JSONSerialization.jsonObject(with: Archive.pack(w)) as? [String: Any])
    var world = try XCTUnwrap(json["world"] as? [String: Any])
    var trials = try XCTUnwrap(world["trials"] as? [String: Any])
    for invalid in [[], [0, 1, 0, 0, 0, 0, 0, 0], [4, 0, 0, 0, 0, 0, 0, 0]] {
      trials["progress"] = invalid
      world["trials"] = trials
      json["world"] = world
      XCTAssertNil(try Archive.restore(JSONSerialization.data(withJSONObject: json)))
    }
    for _ in 0..<2 { XCTAssertTrue(w.tendNest()) }
    for _ in 0..<740 { _ = w.step(Input(move: (-w.player.pos).limited(0.5))) }
    w.hurt(0, 1000, .zero, cause: .exhaustion)
    let heir = try XCTUnwrap(w.hatch(0))
    XCTAssertNil(heir.trials)
    XCTAssertEqual(heir.pearls, heir.chapter.rawValue)
    XCTAssertNotNil(try Archive.restore(Archive.pack(heir)))
  }

  func testGoalDyesAreLocalNotForSaleAndRequireProof() throws {
    var w = specimen([.fin, .shell, .repair, .veil])
    var book = CollectionBook()
    book.wear(.orchid)
    XCTAssertNil(book.equipped)
    for c in Culture.allCases { XCTAssertNotNil(w.firstDose(c, owned: [c])) }
    book.observe(w)
    XCTAssertTrue(book.colors.isEmpty)
    w.abyss = Abyss()
    for t in Titan.allCases { w.abyss?.recordEncounter(t) }
    book.observe(w)
    XCTAssertTrue(book.colors.isEmpty)
    for t in Titan.allCases { w.abyss?.award(t) }
    book.observe(w)
    XCTAssertEqual(book.colors, [.comet])
    w.kills = 5
    for g: Gene in [.volt, .thorn, .antenna, .tendril] { XCTAssertTrue(w.evolve(g)) }
    for g in Gene.allCases {
      for _ in 0..<g.quota { w.practice(g, recovered: 1) }
    }
    let before = try Archive.pack(w)
    book.observe(w)
    book.observe(w)
    XCTAssertEqual(book.colors, [.comet, .orchid])
    book.wear(.orchid)
    XCTAssertEqual(try Archive.pack(w), before)
    let saved = try JSONEncoder().encode(book)
    XCTAssertEqual(CollectionBook(data: saved), book)
    XCTAssertEqual(CollectionBook(data: Data(saved.dropLast())), CollectionBook())
    XCTAssertEqual(Set(Dye.allCases.map(\.color)).count, 3)
  }

  #if DEBUG
    private func settled() throws -> World {
      var w = try Pilot.sample()
      XCTAssertTrue(w.emerge())
      for _ in 0..<5300 {
        if w.canAdapt { XCTAssertTrue(w.adapt()) }
        _ = w.step(Pilot.next(w))
        if w.shore?.settled == true || w.dead { break }
      }
      XCTAssertEqual(w.chapter, .exodus)
      XCTAssertTrue(w.shore?.brood.carrying == true)
      return w
    }

    func testWinBySteeringFromAlphaThroughTwoSeparatePools() throws {
      var w = try settled()
      XCTAssertEqual(w.menuPlace, "Riva delle due lune")
      XCTAssertEqual(w.journalPlace, w.menuPlace)
      var saves = 0
      let start = w.tick
      for _ in 0..<3000 {
        let land = try XCTUnwrap(w.shore)
        let guide = try XCTUnwrap(w.shoreGuide)
        let oldCount = land.brood.pools.count
        let inReach = !w.attackTargets(0, charge: 0).isEmpty
        _ = w.step(Input(move: (guide.direction ?? .zero).limited(1), attack: inReach))
        if w.shore?.brood.pools.count != oldCount {
          w = try XCTUnwrap(Archive.restore(Archive.pack(w)))
          saves += 1
        }
        if w.chapter == .victory || w.dead { break }
      }
      print(
        "Exodus steps=\(w.tick-start) hp=\(w.player.hp) pools=\(w.shore!.brood.pools) guide=\(w.shoreObjective)"
      )
      XCTAssertEqual(w.chapter, .victory)
      XCTAssertEqual(saves, 2)
      var book = CollectionBook()
      book.observe(w)
      XCTAssertTrue(book.colors.contains(.sunrise))
      book.wear(.sunrise)
      let best = book.bestTime
      XCTAssertEqual(best, w.tick / 60)
      book.observe(World(seed: 9))
      XCTAssertEqual(book.bestTime, best)
      XCTAssertEqual(CollectionBook(data: try JSONEncoder().encode(book)), book)
      let finish = try XCTUnwrap(w.shore?.brood.finish)
      XCTAssertEqual(finish, w.tick)
      XCTAssertEqual(Set(w.shore!.brood.pools).count, 2)
      _ = w.step(Input())
      XCTAssertEqual(w.shore?.brood.finish, finish)
      w.animals[0].hp = 60
      w.animals[0].energy = 40
      _ = w.step(Input())
      XCTAssertGreaterThan(w.player.hp, 60)
      XCTAssertGreaterThan(w.player.energy, 40)
      w.animals[0].pos = .zero
      XCTAssertTrue(w.submerge())
      w = try XCTUnwrap(Archive.restore(Archive.pack(w)))
      XCTAssertEqual(w.chapter, .victory)
      XCTAssertEqual(w.journalPlace, w.ocean.biome.name)
      XCTAssertTrue(w.menuPlace.hasSuffix(" m"))
      XCTAssertTrue(w.emerge())
      XCTAssertEqual(w.journalPlace, "Riva delle due lune")
      XCTAssertEqual(w.shore?.brood.finish, finish)
    }

    func testFailedDeliveryRetryAndDuplicateDestination() throws {
      var w = try settled()
      w.animals[0].pos = .zero
      _ = w.step(Input())
      XCTAssertTrue(w.shore!.brood.pools.isEmpty)
      XCTAssertTrue(w.submerge())
      let suspended = w.dormantShore?.brood
      for _ in 0..<90 { _ = w.step(Input()) }
      XCTAssertEqual(w.dormantShore?.brood, suspended)
      XCTAssertTrue(w.emerge())
      var clutch = try XCTUnwrap(w.shore?.clutch)
      var sounds: [Sound] = []
      var carrier = w.player
      carrier.pos = Shore.hazards[0]
      for _ in 0..<600 { clutch.update(carrier, tick: 1, dt: 1 / 60, sounds: &sounds) }
      XCTAssertFalse(clutch.carrying)
      XCTAssertEqual(sounds.filter { $0 == .danger }.count, 1)
      for _ in 0..<2 {
        carrier.pos = Shore.nest
        clutch.update(carrier, tick: 2, dt: 1 / 60, sounds: &sounds)
        carrier.pos = Shore.pools[2]
        for _ in 0..<90 { clutch.update(carrier, tick: 3, dt: 1 / 60, sounds: &sounds) }
        if clutch.pools.isEmpty {
          XCTAssertGreaterThan(clutch.guarding, 0)
          carrier.pos = .zero
          clutch.update(carrier, tick: 3, dt: 1 / 60, sounds: &sounds)
          XCTAssertEqual(clutch.guarding, 0)
          carrier.pos = Shore.pools[2]
        }
        for _ in 0..<182 { clutch.update(carrier, tick: 3, dt: 1 / 60, sounds: &sounds) }
      }
      XCTAssertEqual(clutch.pools, [2])
      XCTAssertTrue(clutch.carrying)
      carrier.pos = Shore.pools[3]
      carrier.hp = 0
      clutch.update(carrier, tick: 4, dt: 1 / 60, sounds: &sounds)
      XCTAssertNil(clutch.finish)
    }
  #endif
}
