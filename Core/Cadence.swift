import Foundation

/// CPU display callbacks, not GPU-presented frames. Separate distributions per requested rate.
struct Cadence {
  struct Distribution {
    private var bins = [Int](repeating: 0, count: 1001)
    private(set) var count = 0
    private(set) var seconds: Double = 0
    private(set) var late = 0
    mutating func record(_ interval: Double, rate: Int) {
      let bucket = Int(min(1000, (interval * 1000).rounded()))
      bins[bucket] += 1
      count += 1
      seconds += interval
      if interval > 1.5 / Double(rate) { late += 1 }
    }
    func percentile(_ percent: Int) -> Int {
      guard count > 0 else { return 0 }
      let desired = (count * max(1, min(100, percent)) + 99) / 100
      var running = 0
      for (ms, n) in bins.enumerated() {
        running += n
        if running >= desired { return ms }
      }
      return 1000
    }
    func line(_ target: Int) -> String {
      guard count > 0 else { return "\(target) Hz · nessun campione" }
      return
        "\(target) Hz · \(count) intervalli · \(Int(seconds)) s · p50 \(percentile(50)) ms · p95 \(percentile(95)) ms · \(late) ritardi"
    }
  }

  private(set) var fast = Distribution()
  private(set) var eco = Distribution()
  private var last: Double?
  private var previousFast = true

  mutating func sample(_ timestamp: Double, high: Bool, active: Bool) {
    guard timestamp.isFinite, active else {
      last = nil
      return
    }
    defer {
      last = timestamp
      previousFast = high
    }
    guard let last, previousFast == high, timestamp > last else { return }
    if high {
      fast.record(timestamp - last, rate: 60)
    } else {
      eco.record(timestamp - last, rate: 30)
    }
  }
}
