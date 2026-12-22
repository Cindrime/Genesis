import Foundation

@testable import GenesisCore

let args = Array(CommandLine.arguments.dropFirst())
let mode = args.first ?? "inspect"
let route = Route()
func log(_ line: String) {
  FileHandle.standardError.write(Data((line + "\n").utf8))
}
log(route.timeline)
let width = Int(ProcessInfo.processInfo.environment["FILM_WIDTH"] ?? "1280") ?? 1280
let height = width * 9 / 16
precondition(width > 0 && width % 128 == 0, "FILM_WIDTH must be a positive multiple of 128")
let renderer = ReferenceScene(width, height)
let cuts = route.shots
if mode == "render" {
  let index = Int(args[1])!
  let total = Int(args[2])!
  let lower = cuts.count * index / total
  let upper = cuts.count * (index + 1) / total
  var previous: Int?
  let began = Date()
  for i in max(0, lower - 20)..<upper {
    let c = cuts[i]
    if c.chapter != previous {
      renderer.reset()
      previous = c.chapter
    }
    renderer.render(c.world, c.shot, Float(c.frame) / 60)
    if i < lower { continue }
    renderer.image.output.withUnsafeBytes { bytes in
      FileHandle.standardOutput.write(Data(bytes))
    }
    if (i - lower) % 60 == 0 {
      log("part \(index) · \(i)/\(upper) · \(Int(Date().timeIntervalSince(began))) s")
    }
  }
} else if mode == "outro" {
  for c in route.outro {
    renderer.render(c.world, c.shot, Float(c.frame) / 60)
    renderer.image.output.withUnsafeBytes { bytes in
      FileHandle.standardOutput.write(Data(bytes))
    }
  }
} else if mode == "mix" {
  let final = cuts + route.outro
  try soundtrack(final)
  try titles(final)
  try (route.timeline + "\n").write(toFile: "route.txt", atomically: true, encoding: .utf8)
} else {
  let keys =
    args.count > 1
    ? args.dropFirst().compactMap { Int($0) }
    : [
      60, 158, 228, 364, 442, 3840, 3960, 4230, 4840, 5020, 5650, 6500, 7174, 7332, 8090, 8194,
      8290, 8386, 8542, 8792, 9056, 9240, 9328, 9470,
    ]
  for step in keys {
    guard let c = cuts.first(where: { $0.frame == step }) else { continue }
    renderer.reset()
    renderer.render(c.world, c.shot, Float(c.frame) / 60)
    var bytes = Data("P6\n\(width) \(height)\n255\n".utf8)
    bytes.append(contentsOf: renderer.image.output)
    let name = String(format: "out/f%05d.ppm", step)
    try bytes.write(to: URL(fileURLWithPath: name))
  }
}
