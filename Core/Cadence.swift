import Foundation

/// Differences between successive CADisplayLink timestamps. These are neither callback
/// execution times nor GPU-presented frames. Separate distributions per requested rate.
struct Cadence {
  struct Distribution {
    private var bins = [Int](repeating: 0, count: 1001)
    private(set) var count = 0
    private(set) var seconds: Double = 0
    private(set) var late = 0
    private var correction = 0.0

    mutating func record(_ interval: Double, rate: Int) {
      guard interval.isFinite, interval > 0, rate > 0,
        seconds + interval < Double(Int.max)
      else { return }
      // Reserve the last bin for all intervals of at least one full second.
      let bucket = interval >= 1 ? 1000 : min(999, Int((interval * 1000).rounded()))
      bins[bucket] += 1
      count += 1
      // Compensate for lost fractions during long sessions.
      let delta = interval - correction
      let total = seconds + delta
      correction = (total - seconds) - delta
      seconds = total
      // Subtracting two large timestamps may turn 25 ms into 25.00000002 ms.
      if interval > 1.5 / Double(rate) + 1e-9 { late += 1 }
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

    var shortSession: Bool { count > 0 && seconds < 600 }

    private func duration() -> String {
      if seconds < 1 { return "meno di 1 s" }
      let whole = Int(seconds)
      return "\(whole / 60) min \(whole % 60) s"
    }

    private func timing(_ percentileRank: Int) -> String {
      let bucket = percentile(percentileRank)
      let value = bucket == 1000 ? "≥1 s" : bucket == 0 ? "<1 ms" : "\(bucket) ms"
      return "p\(percentileRank) \(value)"
    }

    func line(_ target: Int) -> String {
      guard count > 0 else { return "\(target) Hz · nessun campione" }
      let threshold = 1500 / target
      let percent = String(format: "%.2f", Double(late) * 100 / Double(count))
        .replacingOccurrences(of: ".", with: ",")
      let delays = late == 1 ? "1 ritardo" : "\(late) ritardi"
      let intervals = count == 1 ? "1 intervallo" : "\(count) intervalli"
      let note = shortSession ? " · sessione breve" : ""
      return """
        \(target) Hz · \(duration())\(note)
        \(timing(50)) · \(timing(95)) · \(timing(99))
        Oltre \(threshold) ms · \(delays) su \(intervals) (\(percent)%)
        """
    }
  }

  private(set) var fast = Distribution()
  private(set) var eco = Distribution()
  private var last: Double?
  private var previousFast = true

  var hasSamples: Bool { fast.count > 0 || eco.count > 0 }

  static let scope = """
    Intervalli di CADisplayLink durante nuoto e muta, separati per frequenza richiesta. Non misurano i fotogrammi mostrati dalla GPU.
    """
  static let guide = """
    p50 è la mediana. Il 95% degli intervalli rientra in p95 e il 99% in p99, salvo arrotondamenti. Un ritardo supera 1,5 periodi. Raccogli almeno 10 minuti per profilo.
    """

  /// Explicitly enumerated fields only. No raw timestamps, game state or device identifiers.
  var report: String {
    """
    GENESIS · Cadenza della sessione
    \(Self.scope)

    \(fast.line(60))

    \(eco.line(30))

    \(Self.guide)
    Le pause e gli intervalli tra profili diversi sono esclusi. Le durate sono cumulative.
    I percentili sono arrotondati al millisecondo. Gli intervalli da 1 s in su sono raggruppati.
    Per stimare i fotogrammi effettivamente presentati occorre misurarli con Instruments su iPhone.
    """
  }

  /// Invalidate the baseline even when the display link will stop before the next tick.
  mutating func interrupt() { last = nil }

  mutating func sample(_ timestamp: Double, high: Bool, active: Bool) {
    guard timestamp.isFinite, timestamp >= 0, active else {
      interrupt()
      return
    }
    if let last, timestamp <= last {
      interrupt()
      return
    }
    defer {
      last = timestamp
      previousFast = high
    }
    guard let last, previousFast == high else { return }
    if high {
      fast.record(timestamp - last, rate: 60)
    } else {
      eco.record(timestamp - last, rate: 30)
    }
  }
}
