#if DEBUG && targetEnvironment(simulator)
  import Foundation
  import Metal

  /// Disposable QA simulator only. No account data, paths, network or input log.
  @MainActor enum LaunchTrace {
    private static let requested = ProcessInfo.processInfo.arguments.contains("--genesis-check")
    private static var marked = Set<String>()
    static func report(_ stage: String) {
      guard requested, marked.insert(stage).inserted else { return }
      let file = URL.documentsDirectory.appending(path: "launch-trace.txt")
      var lines = (try? String(contentsOf: file, encoding: .utf8)) ?? ""
      lines += stage + "\n"
      try? lines.write(to: file, atomically: true, encoding: .utf8)
    }
    static func probe() {
      report("SwiftUI")
      guard requested else { return }
      #if GENESIS_REFERENCE
        report("Simulator reference build")
      #else
      if let device = MTLCreateSystemDefaultDevice() {
        report("Metal available")
        if device.makeDefaultLibrary() == nil { fail("Missing default Metal library") }
      } else {
        fail("No Metal device in this simulator")
      }
      #endif
    }
    static func fail(_ message: String) {
      guard requested else { return }
      try? Data(message.utf8).write(to: URL.documentsDirectory.appending(path: "failure.txt"))
    }
  }
#endif
