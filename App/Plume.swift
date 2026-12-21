import Metal
import RealityKit

/// A single transparent batch of glow sprites, with static triangle indices and
/// dynamic vertices. Shrink unused quads to zero area in the same buffer.
@MainActor
final class Plume {
  let model: ModelEntity
  let buffer: LowLevelMesh
  private var verts: [Vertex]
  private var cursor = 0

  init(_ capacity: Int, material: CustomMaterial) throws {
    let v = Vertex(p: .zero, n: [0, 1, 0], uv: .zero)
    let quad = [
      v, Vertex(p: .zero, n: [0, 1, 0], uv: [1, 0]), Vertex(p: .zero, n: [0, 1, 0], uv: [1, 1]),
      Vertex(p: .zero, n: [0, 1, 0], uv: [0, 1]),
    ]
    verts = Array(repeating: quad, count: capacity).flatMap { $0 }
    var indices = [UInt32]()
    for i in 0..<capacity {
      let a = UInt32(i * 4)
      indices += [a, a + 1, a + 2, a, a + 2, a + 3]
    }
    var descriptor = LowLevelMesh.Descriptor()
    descriptor.vertexCapacity = verts.count
    descriptor.vertexAttributes = [
      .init(semantic: .position, format: .float3, offset: MemoryLayout<Vertex>.offset(of: \.p)!),
      .init(semantic: .normal, format: .float3, offset: MemoryLayout<Vertex>.offset(of: \.n)!),
      .init(semantic: .uv0, format: .float2, offset: MemoryLayout<Vertex>.offset(of: \.uv)!),
    ]
    descriptor.vertexLayouts = [
      .init(bufferIndex: 0, bufferOffset: 0, bufferStride: MemoryLayout<Vertex>.stride)
    ]
    descriptor.indexType = .uint32
    descriptor.indexCapacity = indices.count
    let mesh = try LowLevelMesh(descriptor: descriptor)
    buffer = mesh
    let initial = verts
    mesh.withUnsafeMutableIndices { dst in indices.withUnsafeBytes { dst.copyMemory(from: $0) } }
    mesh.withUnsafeMutableBytes(bufferIndex: 0) { dst in
      initial.withUnsafeBytes { dst.copyMemory(from: $0) }
    }
    mesh.parts.replaceAll([
      .init(
        indexOffset: 0, indexCount: indices.count, topology: .triangle, materialIndex: 0,
        bounds: BoundingBox(min: V3(repeating: -60), max: V3(repeating: 60)))
    ])
    model = ModelEntity(mesh: try MeshResource(from: mesh), materials: [material])
  }
  func add(_ p: V3, _ r: Float) {
    guard r > 0, cursor + 3 < verts.count else { return }
    verts[cursor].p = p + V3(-r, 0, r)
    verts[cursor + 1].p = p + V3(r, 0, r)
    verts[cursor + 2].p = p + V3(r, 0, -r)
    verts[cursor + 3].p = p + V3(-r, 0, -r)
    cursor += 4
  }
  func submit() {
    model.isEnabled = cursor > 0
    guard cursor > 0 else { return }
    for i in cursor..<verts.count { verts[i].p = .zero }
    buffer.withUnsafeMutableBytes(bufferIndex: 0) { dst in
      verts.withUnsafeBytes { dst.copyMemory(from: $0) }
    }
    cursor = 0
  }
}
