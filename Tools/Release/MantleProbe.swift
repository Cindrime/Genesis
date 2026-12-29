import Foundation
import Metal

// This diagnostic is a simulator executable. It is never linked into Genesis.
typealias Pixel = SIMD4<Float>
enum ProbeError: Error {
  case device, function, buffers, dispatch, readback(Int), check(String)
}
func report(_ text: String) {
  FileHandle.standardOutput.write(Data((text + "\n").utf8))
}

func run() throws {
  guard let device = MTLCreateSystemDefaultDevice() else { throw ProbeError.device }
  report("Metal device \(device.name), maxBufferLength \(device.maxBufferLength)")
  let source = URL(fileURLWithPath: CommandLine.arguments[1])
  let library = try device.makeLibrary(URL: source)
  guard let kernel = library.makeFunction(name: "checkMantle") else { throw ProbeError.function }
  let pipeline = try device.makeComputePipelineState(function: kernel)
  var fixtures = [Pixel]()
  var labels = [String]()
  func sample(_ name: String, organ: Int = 0, flash: Float = 0, mode: Float = 0,
              bio: Float = 0, height: Float = 0, time: Float = 0.3) {
    labels.append(name)
    fixtures.append(Pixel(Float(organ) + 0.19, 0.48, flash, mode))
    fixtures.append(Pixel(bio, height, time, 0))
  }
  sample("base")
  sample("aurora", mode: 1)
  sample("dry", mode: 2)
  sample("hidden", flash: -2)
  sample("food", bio: -0.25)
  sample("mirrored", bio: 1.25)
  sample("scar", bio: -1.5)
  sample("poison", bio: -8.5)
  sample("fever", bio: -6.5)
  sample("injury", bio: -5)
  sample("molt", flash: 2.5)
  sample("depth", height: -4)
  sample("lung", organ: 21, bio: -10)
  sample("inhaled", organ: 21, bio: -11)
  sample("impact-membrane", flash: -1)
  sample("impact-core", organ: 1, flash: -1)
  for organ in Array(1...12) + Array(22...25) {
    sample("tissue-\(organ)", organ: organ)
  }
  let count = labels.count
  let length = count * MemoryLayout<Pixel>.stride
  guard let input = fixtures.withUnsafeBytes({ raw in
          device.makeBuffer(bytes: raw.baseAddress!, length: raw.count, options: .storageModeShared)
        }),
        let output = device.makeBuffer(length: length, options: .storageModeShared)
  else { throw ProbeError.buffers }
  let pixels = output.contents().bindMemory(to: Pixel.self, capacity: count)
  pixels.initialize(repeating: Pixel(repeating: .nan), count: count)
  guard let queue = device.makeCommandQueue(), let command = queue.makeCommandBuffer(),
        let encoder = command.makeComputeCommandEncoder() else { throw ProbeError.dispatch }
  encoder.setComputePipelineState(pipeline)
  encoder.setBuffer(input, offset: 0, index: 0)
  encoder.setBuffer(output, offset: 0, index: 1)
  encoder.dispatchThreadgroups(MTLSize(width: count, height: 1, depth: 1),
                               threadsPerThreadgroup: MTLSize(width: 1, height: 1, depth: 1))
  encoder.endEncoding()
  command.commit()
  command.waitUntilCompleted()
  if let error = command.error { throw error }
  guard command.status == .completed else { throw ProbeError.dispatch }
  for i in 0..<count {
    let p = pixels[i]
    guard (0..<4).allSatisfy({ p[$0].isFinite }), (0...1).contains(p.w)
    else { throw ProbeError.readback(i) }
    report("\(labels[i]),\(p.x),\(p.y),\(p.z),\(p.w)")
  }
  func check(_ test: Bool, _ name: String) throws {
    guard test else { throw ProbeError.check(name) }
  }
  let base = pixels[0]
  try check(base.y > base.x && pixels[1].x > base.x + 0.1, "pigment")
  try check(pixels[2].w > base.w && pixels[3].w < base.w * 0.25, "dry and stealth")
  try check(pixels[4].x > base.x && pixels[4] == pixels[5], "digestion and mirrored UV")
  try check(pixels[6].w > base.w && pixels[6].x > base.x, "healed scar")
  try check(pixels[7].y > pixels[7].x && pixels[8].x > pixels[8].y, "toxin and fever")
  try check(pixels[9].x > pixels[9].y && pixels[10].w > 0.99, "trauma and molt")
  try check(pixels[11].y < base.y && pixels[13].x > pixels[12].x, "depth and lungs")
  try check(pixels[14] == base && pixels[15].x > 3 * pixels[15].y, "identity under attack")
  report("Verified \(count) Metal samples")
}

do { try run() } catch {
  report("Metal probe failed: \(error)")
  exit(1)
}
