import Foundation
import XCTest

@testable import GenesisCore

final class SaveSlotTests: XCTestCase {
  private let directory = FileManager.default.temporaryDirectory.appendingPathComponent(
    UUID().uuidString)
  private var slot: SaveSlot { SaveSlot(directory: directory) }
  private var primary: URL { directory.appendingPathComponent("ocean-v1.json") }
  private var backup: URL { directory.appendingPathComponent("ocean-v1.backup.json") }
  private let truncated = Data("{\"version\":2,\"world\":".utf8)
  private var originals: [URL] {
    get throws {
      try FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)
        .filter { $0.lastPathComponent.hasPrefix("ocean-damaged-") }
    }
  }

  override func setUpWithError() throws {
    try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: false)
  }
  override func tearDownWithError() throws {
    try FileManager.default.removeItem(at: directory)
  }

  func testFreshInstallAndExactBytes() throws {
    guard case .missing = slot.load() else { return XCTFail("Missing slot") }
    var w = World(seed: 11)
    XCTAssertTrue(try slot.save(w, fresh: true))
    for _ in 0..<90 { _ = w.step(Input(move: [0, -1])) }
    XCTAssertTrue(try slot.save(w))
    let expected = try Archive.pack(w)
    XCTAssertEqual(try Data(contentsOf: primary), expected)
    XCTAssertEqual(try Data(contentsOf: backup), expected)
    guard case .ready(let loaded) = slot.load() else { return XCTFail("Ready") }
    XCTAssertEqual(try Archive.pack(loaded), expected)
  }

  func testHistoricalFileIsUntouchedUntilNextSave() throws {
    let source = try XCTUnwrap(
      Bundle.module.url(forResource: "v1", withExtension: "json", subdirectory: "Fixtures"))
    let data = try Data(contentsOf: source)
    try data.write(to: primary)
    guard case .ready(var legacy) = slot.load() else { return XCTFail("Legacy format") }
    XCTAssertEqual(legacy.tick, 82)
    XCTAssertEqual(try Data(contentsOf: primary), data)
    XCTAssertFalse(FileManager.default.fileExists(atPath: backup.path))
    _ = legacy.step(Input())
    try slot.save(legacy)
    try FileManager.default.removeItem(at: primary)
    guard case .recovered(let resumed) = slot.load() else { return XCTFail("Missing primary") }
    XCTAssertEqual(resumed.tick, 83)
  }

  func testRecoveryDoesNotTouchDamagedPrimaryUntilSave() throws {
    try slot.save(World(seed: 13))
    try truncated.write(to: primary)
    guard case .recovered(var loaded) = slot.load() else { return XCTFail("Recovery") }
    XCTAssertEqual(try Data(contentsOf: primary), truncated)
    XCTAssertTrue(try originals.isEmpty)
    _ = loaded.step(Input())
    try slot.save(loaded)
    XCTAssertEqual(try Data(contentsOf: XCTUnwrap(try originals.first)), truncated)
    XCTAssertEqual(try Data(contentsOf: primary), try Archive.pack(loaded))
    XCTAssertEqual(try Data(contentsOf: backup), try Archive.pack(loaded))
  }

  func testUnreadableAndFutureDoNotFallBackOrOverwrite() throws {
    let w = World(seed: 17)
    try slot.save(w)
    let future = Data("{\"version\":18,\"futureData\":true}".utf8)
    try future.write(to: primary)
    guard case .blocked(.futureVersion(18)) = slot.load() else { return XCTFail("Future format") }
    XCTAssertThrowsError(try slot.save(w, fresh: true))
    XCTAssertEqual(try Data(contentsOf: primary), future)
    try Data(repeating: 1, count: 2_000_000).write(to: primary)
    guard case .blocked(.tooLarge) = slot.load() else { return XCTFail("Size cap") }
    XCTAssertThrowsError(try slot.save(w))
    try FileManager.default.removeItem(at: primary)
    try FileManager.default.createDirectory(at: primary, withIntermediateDirectories: false)
    guard case .blocked(.unreadable) = slot.load() else { return XCTFail("Unreadable path") }
    XCTAssertThrowsError(try slot.save(w, fresh: true))
    XCTAssertEqual(try Data(contentsOf: backup), try Archive.pack(w))
  }

  func testCorruptionRequiresExplicitReplacementPreservingBothFiles() throws {
    try truncated.write(to: primary)
    try Data().write(to: backup)
    guard case .blocked(.corrupt) = slot.load() else { return XCTFail("Corrupt") }
    XCTAssertThrowsError(try slot.save(World(seed: 18)))
    XCTAssertTrue(try originals.isEmpty)
    XCTAssertEqual(try Data(contentsOf: primary), truncated)
    try slot.save(World(seed: 19), fresh: true)
    let copies = try originals.map { try Data(contentsOf: $0) }
    XCTAssertEqual(Set(copies), Set([Data(), truncated]))
  }

  func testDeadRunCannotReturnAndNextLifeHasOnlyItsOwnBackup() throws {
    var w = World(seed: 1)
    try slot.save(w)
    let alive = w
    w.animals[0].hp = 0
    try slot.save(w)
    guard case .ended = slot.load() else { return XCTFail("Death marker") }
    try truncated.write(to: primary)
    guard case .ended = slot.load() else { return XCTFail("Backup must also be dead") }
    XCTAssertThrowsError(try slot.save(alive))
    let next = World(seed: 2)
    try slot.save(next, fresh: true)
    try truncated.write(to: primary)
    guard case .recovered(let recovered) = slot.load() else { return XCTFail("New life") }
    XCTAssertEqual(try Archive.pack(recovered), try Archive.pack(next))
  }

  func testFailedPrimaryWriteDuringRecoveryPreservesSoleValidCopy() throws {
    let w = World(seed: 3)
    try slot.save(w)
    try truncated.write(to: primary)
    var attempts = 0
    let broken = SaveSlot(directory: directory) { data, url in
      attempts += 1
      if attempts == 2 { throw CocoaError(.fileWriteOutOfSpace) }
      try data.write(to: url, options: .atomic)
    }
    XCTAssertThrowsError(try broken.save(World(seed: 42), fresh: true))
    XCTAssertEqual(attempts, 2)
    guard case .ready(let restored) = slot.load() else {
      return XCTFail("Old life still committed")
    }
    XCTAssertEqual(try Archive.pack(restored), try Archive.pack(w))
    XCTAssertEqual(try Data(contentsOf: XCTUnwrap(try originals.first)), truncated)
  }

  func testBackupFailureNeverResurrectsPreviousGeneration() throws {
    let broken = SaveSlot(directory: directory) { data, url in
      if url == self.backup { throw CocoaError(.fileWriteOutOfSpace) }
      try data.write(to: url, options: .atomic)
    }
    for dead in [false, true] {
      var candidate = World(seed: 5)
      try slot.save(World(seed: 4), fresh: true)
      if dead { candidate.animals[0].hp = 0 }
      XCTAssertFalse(try broken.save(candidate, fresh: !dead))
      XCTAssertEqual(try Data(contentsOf: primary), try Archive.pack(candidate))
      try truncated.write(to: primary)
      guard case .blocked(.corrupt) = slot.load() else { return XCTFail("Stale backup") }
    }
  }

  func testInvalidCandidateLeavesBothCopiesIntact() throws {
    var w = World(seed: 8)
    try slot.save(w)
    let bytes = try Archive.pack(w)
    w.animals = []
    XCTAssertThrowsError(try slot.save(w, fresh: true))
    XCTAssertEqual(try Data(contentsOf: primary), bytes)
    XCTAssertEqual(try Data(contentsOf: backup), bytes)
  }

  func testInterruptedSameLifeSavePrefersCommittedPrimaryAndRetainsLastBackup() throws {
    var w = World(seed: 72)
    try slot.save(w, fresh: true)
    let before = try Archive.pack(w)
    _ = w.step(Input())
    let broken = SaveSlot(directory: directory) { data, url in
      if url == self.backup { throw CocoaError(.fileWriteOutOfSpace) }
      try data.write(to: url, options: .atomic)
    }
    XCTAssertFalse(try broken.save(w))
    guard case .ready(let current) = slot.load() else { return XCTFail("Primary missing") }
    XCTAssertEqual(try Archive.pack(current), try Archive.pack(w))
    try truncated.write(to: primary)
    guard case .recovered(let prior) = slot.load() else { return XCTFail("No fallback") }
    XCTAssertEqual(try Archive.pack(prior), before)
  }

  func testUnusableBackupPathCannotBeDeleted() throws {
    let a = World(seed: 15)
    try Archive.pack(a).write(to: primary)
    try FileManager.default.createDirectory(at: backup, withIntermediateDirectories: false)
    let sentinel = backup.appendingPathComponent("owner.txt")
    try truncated.write(to: sentinel)
    XCTAssertThrowsError(try slot.save(World(seed: 22), fresh: true))
    XCTAssertEqual(try Data(contentsOf: sentinel), truncated)
    XCTAssertEqual(try Data(contentsOf: primary), try Archive.pack(a))
  }

  func testUnsupportedBackupVersionPreservedEvenWithValidPrimary() throws {
    let a = World(seed: 15)
    let future = Data("{\"version\":7}".utf8)
    try Archive.pack(a).write(to: primary)
    try future.write(to: backup)
    XCTAssertThrowsError(try slot.save(World(seed: 22), fresh: true)) { error in
      XCTAssertEqual(error as? SaveSlot.Failure, .futureVersion(7))
    }
    XCTAssertEqual(try Data(contentsOf: backup), future)
    XCTAssertEqual(try Data(contentsOf: primary), try Archive.pack(a))
  }
}
