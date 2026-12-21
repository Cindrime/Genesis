// Local synthetic fixtures exercise the exact export strings of this revision.
// None of these timestamps originate from display hardware.
import Foundation

let folder = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
func export(_ name: String, _ c: Cadence) throws {
  try c.report.write(to: folder.appendingPathComponent(name), atomically: true, encoding: .utf8)
}

var fast = Cadence(), eco = Cadence(), short = Cadence(), mixed = Cadence()
for i in 0...36000 {
  fast.sample(Double(i) / 60, high: true, active: true)
  if i < 36000 { short.sample(Double(i) / 60, high: true, active: true) }
  if i <= 18000 { eco.sample(Double(i) / 30, high: false, active: true) }
}
for t in [10.0, 10.025, 10.0501] { mixed.sample(t, high: true, active: true) }
for t in [11.0, 11.0003, 12.2] { mixed.sample(t, high: false, active: true) }
try export("empty", Cadence())
try export("fast", fast)
try export("eco", eco)
try export("short", short)
try export("mixed", mixed)
