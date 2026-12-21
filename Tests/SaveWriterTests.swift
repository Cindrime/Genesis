import Foundation
import XCTest

@testable import GenesisCore

final class SaveWriterTests: XCTestCase {
  private let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)

  override func setUpWithError() throws {
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: false)
  }

  override func tearDownWithError() throws {
    try FileManager.default.removeItem(at: folder)
  }

  @MainActor func testSnapshotIsImmutableAndBacklogIsBounded() async throws {
    let writer = SaveWriter(SaveSlot(directory: folder))
    var world = World(seed: 55)
    let expected = try Archive.pack(world)
    let committed = expectation(description: "Initial snapshot written")
    XCTAssertTrue(writer.schedule(world) { result in
      XCTAssertEqual(try? result.get(), true)
      committed.fulfill()
    })
    _ = world.step(Input(move: [0, -1]))
    XCTAssertFalse(writer.schedule(world) { _ in XCTFail("Unbounded queue") })
    await fulfillment(of: [committed], timeout: 5)
    guard case .ready(let saved) = writer.load() else { return XCTFail("Missing snapshot") }
    XCTAssertEqual(try Archive.pack(saved), expected)
    XCTAssertTrue(try writer.save(world))
    guard case .ready(let paused) = writer.load() else { return XCTFail("Missing pause") }
    XCTAssertEqual(paused.tick, 1)
  }

  @MainActor func testDeathAndRebirthSupersedePendingSaveAndItsCallback() async throws {
    let writer = SaveWriter(SaveSlot(directory: folder))
    var world = World(seed: 77)
    XCTAssertTrue(writer.schedule(world) { _ in XCTFail("Stale result") })
    world.hurt(0, 1000, .zero, cause: .exhaustion)
    XCTAssertFalse(writer.schedule(world) { _ in XCTFail("Scheduled lethal frame") })
    XCTAssertTrue(try writer.save(world))
    guard case .ended = writer.load() else { return XCTFail("Lost lethal frame") }
    let next = World(seed: 88)
    XCTAssertTrue(try writer.save(next, fresh: true))
    let committed = expectation(description: "Next life")
    XCTAssertTrue(writer.schedule(next) { _ in committed.fulfill() })
    await fulfillment(of: [committed], timeout: 5)
    guard case .ready(let saved) = writer.load() else { return XCTFail("Missing next life") }
    XCTAssertEqual(try Archive.pack(saved), try Archive.pack(next))
  }

  @MainActor func testAsyncFailureReleasesTheSlotForRetry() async throws {
    let writer = SaveWriter(SaveSlot(directory: folder))
    var invalid = World(seed: 92)
    invalid.tick = -1
    let failure = expectation(description: "Invalid snapshot")
    XCTAssertTrue(writer.schedule(invalid) { result in
      guard case .failure(let error) = result else { return XCTFail("Invalid save accepted") }
      XCTAssertEqual(error as? SaveSlot.Failure, .invalidWorld)
      failure.fulfill()
    })
    await fulfillment(of: [failure], timeout: 5)
    let retried = expectation(description: "Retry succeeded")
    XCTAssertTrue(writer.schedule(World(seed: 93)) { result in
      XCTAssertEqual(try? result.get(), true)
      retried.fulfill()
    })
    await fulfillment(of: [retried], timeout: 5)
  }
}
