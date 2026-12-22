import XCTest

@testable import GenesisCore

final class ArmContactTests: XCTestCase {
  private func pond(_ angle: Float = 0) -> World {
    var world = World(seed: 71)
    world.animals = [world.player, Animal(.grazer, .zero)]
    world.animals[0].dna.ranks[Gene.tendril.rawValue] = 2
    world.animals[0].yaw = angle
    world.animals[1].yaw = angle
    let x = cos(angle), z = sin(angle)
    world.animals[1].pos = (V(x, -z) * 0.76 - V(z, x) * 1.32) * world.player.size
    return world
  }

  private func length(_ p: V3) -> Float { sqrt((p * p).sum()) }

  func testRootLengthsAndEllipsoidClearance() throws {
    let w = pond()
    let arm = try XCTUnwrap(w.player.dna.anatomy().last(where: { $0.organ == .tendril }))
    let chain = (0...24).map { V3(0.76, 0, -0.07 * Float($0)) }
    var points = chain
    var speeds = [V3](repeating: [1, 0, 0], count: chain.count)
    var contact = ArmContact()
    contact.prepare(world: w, index: 0, time: 0, isolated: false)
    contact.begin()
    contact.solve(points: &points, velocities: &speeds, first: 0, rings: 24, tissue: arm, growth: 1)
    XCTAssertGreaterThan(contact.mantleHits, 0)
    XCTAssertEqual(points.first, chain.first)
    XCTAssertEqual(speeds.first, [1, 0, 0])
    XCTAssertTrue(speeds.contains { $0.x < 1 })
    let axes = V3(0.51, 0.39, 0.835) * (w.animals[1].size / w.player.size)
    let center = V3(0.76, 0.09 * sin(1) / w.player.size, -1.32)
    for i in 1...24 {
      XCTAssertEqual(length(points[i] - points[i - 1]), 0.07, accuracy: 1e-5)
      XCTAssertGreaterThanOrEqual(length((points[i] - center) / axes), 0.999)
    }
  }

  func testCrossingArmSlipsAroundTheFirstWithoutStretching() throws {
    let w = pond()
    let arm = try XCTUnwrap(w.player.dna.anatomy().last(where: { $0.organ == .tendril }))
    let first = (0...24).map { V3(0, 0, -0.07 * Float($0)) }
    let second = (0...24).map { V3((Float($0) - 12) * 0.07, 0, -0.84) }
    var points = first + second
    var speeds = [V3](repeating: .zero, count: points.count)
    var contact = ArmContact()
    contact.prepare(world: w, index: 0, time: 0, isolated: true)
    contact.begin()
    for start in [0, first.count] {
      contact.solve(
        points: &points, velocities: &speeds, first: start, rings: 24, tissue: arm, growth: 1)
    }
    XCTAssertGreaterThan(contact.armHits, 0)
    XCTAssertEqual(contact.mantleHits, 0)
    XCTAssertEqual(Array(points.prefix(25)), first)
    XCTAssertEqual(points[25], second[0])
    for i in 26..<points.count {
      XCTAssertEqual(length(points[i] - points[i - 1]), 0.07, accuracy: 1e-5)
      XCTAssertGreaterThan(length(V3(points[i].x, points[i].y, 0)), 0.09)
    }
  }

  func testRotatedSchoolIsolatedViewAndNoGhosts() {
    for rotation: Float in [0, 0.44, -1.57, .pi] {
      var world = pond(rotation)
      let arms = world.player.dna.anatomy().filter { $0.organ == .tendril }
      for high in [true, false] {
        var mesh = Anatomy(parts: arms, detailed: high)
        mesh.armContact.prepare(world: world, index: 0, time: 0, isolated: false)
        mesh.pose(0, .idle, 0, 0)
        XCTAssertGreaterThan(mesh.armContact.mantleHits, 0)
        XCTAssertGreaterThan(mesh.armContact.armHits, 0)
        let first = mesh.vertices.map(\.p)
        mesh.pose(0, .idle, 0, 0)
        XCTAssertEqual(first, mesh.vertices.map(\.p))
        mesh.armContact.prepare(world: world, index: 0, time: 0, isolated: true)
        mesh.pose(0, .idle, 0, 0)
        XCTAssertEqual(mesh.armContact.mantleHits, 0)
        XCTAssertNotEqual(first, mesh.vertices.map(\.p))
        let solo = mesh.vertices.map(\.p)
        world.animals[1].hp = 0
        mesh.armContact.prepare(world: world, index: 0, time: 0, isolated: false)
        mesh.pose(0, .idle, 0, 0)
        XCTAssertEqual(mesh.vertices.map(\.p), solo)
        world.animals[1].hp = 10
      }
    }
  }

  func testContactDeflectsOneArmWithInertiaAndHonorsLatch() throws {
    var world = pond()
    let parts = world.player.dna.anatomy().filter { $0.organ == .tendril }
    let right = try XCTUnwrap(parts.last)
    let left = try XCTUnwrap(parts.first)
    for arm in [left, right] {
      var body = Anatomy(parts: [arm], detailed: true)
      var free = body
      body.armContact.prepare(world: world, index: 0, time: 0, isolated: false)
      free.armContact.prepare(world: world, index: 0, time: 0, isolated: true)
      body.pose(0, .idle, 0, 0)
      free.pose(0, .idle, 0, 0)
      XCTAssertEqual(body.vertices.first?.p, free.vertices.first?.p)
      let hit = body.armContact.mantleHits > 0
      XCTAssertEqual(hit, arm.origin.x > 0)
      body.armContact.prepare(world: world, index: 0, time: 0, isolated: true)
      body.pose(1 / 60, .idle, 0, 0)
      free.pose(1 / 60, .idle, 0, 0)
      XCTAssertEqual(body.vertices.map(\.p) != free.vertices.map(\.p), hit)
      body.pose(1, .idle, 0, 0)
      free.pose(1, .idle, 0, 0)
      XCTAssertEqual(body.vertices.map(\.p), free.vertices.map(\.p))
    }
    world.heldPrey = GripLock(index: 1, behind: false)
    world.animals[1].wounds = Wounds(tether: 0.16)
    let grasp = try XCTUnwrap(world.grasp(at: 0))
    var active = Anatomy(parts: [right], detailed: true)
    active.grasp = grasp
    active.armContact.prepare(world: world, index: 0, time: 0, isolated: false)
    active.pose(0, .idle, 0, 0)
    let tip = try XCTUnwrap(active.vertices.last?.p)
    XCTAssertLessThan(length(tip - grasp.contact(side: 1, span: abs(right.extent.z))), 0.00001)
  }
}
