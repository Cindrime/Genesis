import Foundation

/// The camera looks toward the subject from (+sin(angle), +cos(angle)) in the XZ plane.
/// A creature faces (-sin(yaw), -cos(yaw)), so yaw + π places its eyes toward the lens.
enum PhotoPose: String, CaseIterable {
  case habitat = "Habitat"
  case profile = "Profilo"
  case detail = "Dettaglio"

  func lens(heading: Float) -> (orbit: Float, zoom: Float) {
    switch self {
    case .habitat: return (0, 0.62)
    case .profile: return (heading + Float.pi / 2, 0.94)
    case .detail: return (heading + Float.pi - 0.38, 1.65)
    }
  }
}

/// Cancellation invalidates only this request. A delayed image cannot retire a newer exposure.
struct PhotoRequest {
  private var id: UUID?
  var busy: Bool { id != nil }

  mutating func begin() -> UUID? {
    guard !busy else { return nil }
    let fresh = UUID()
    id = fresh
    return fresh
  }
  mutating func finish(_ token: UUID) -> Bool {
    guard token == id else { return false }
    id = nil
    return true
  }
  mutating func cancel() { id = nil }
}

/// Each exposure gets an immutable URL. Keep prior exports available while another app reads
/// them, then collect stale files the next time Genesis starts.
struct PhotoVault {
  let directory: URL
  init(root: URL = FileManager.default.temporaryDirectory) {
    directory = root.appendingPathComponent("GenesisSnapshots", isDirectory: true)
  }
  func store(_ data: Data, token: UUID) throws -> URL {
    try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    let file = directory.appendingPathComponent("Genesis-\(token.uuidString).jpg")
    try data.write(to: file, options: .atomic)
    return file
  }
  func prune(now: Date = Date()) {
    let keys: Set<URLResourceKey> = [
      .contentModificationDateKey, .isRegularFileKey, .isSymbolicLinkKey,
    ]
    guard
      let files = try? FileManager.default.contentsOfDirectory(
        at: directory, includingPropertiesForKeys: Array(keys), options: [.skipsHiddenFiles]
      )
    else { return }
    for file in files where file.pathExtension == "jpg" {
      let name = file.deletingPathExtension().lastPathComponent
      guard name.hasPrefix("Genesis-"), UUID(uuidString: String(name.dropFirst(8))) != nil,
        let values = try? file.resourceValues(forKeys: keys),
        values.isRegularFile == true, values.isSymbolicLink != true,
        let modified = values.contentModificationDate, now.timeIntervalSince(modified) > 86400
      else { continue }
      try? FileManager.default.removeItem(at: file)
    }
  }
}

/// Widths in points within the safe area. Identical left/right gutters keep the zoom
/// handle centred even when a new photo replaces the rotation hint with ShareLink.
struct PhotoControls {
  let compact: Bool
  init(width: Double, enlargedText: Bool) {
    compact = width < 668 || enlargedText
  }
  var preset: Double { compact ? 44 : 116 }
  var zoomWidth: Double { compact ? 192 : 250 }
  var topGutter: Double { 94 }
  var bottomGutter: Double { compact ? 60 : 184 }
  var minimumWidth: Double {
    let count = Double(PhotoPose.allCases.count)
    let top = 2 * topGutter + count * preset + (count - 1) * 3
    let bottom = 2 * bottomGutter + zoomWidth
    return 32 + max(top, bottom)
  }
}
