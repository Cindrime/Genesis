import XCTest

@testable import GenesisCore

final class SeascapeTests: XCTestCase {
  func validate(_ mesh: Seascape, file: StaticString = #filePath, line: UInt = #line) {
    XCTAssertLessThan(mesh.vertices.count, 4000, file: file, line: line)
    XCTAssertGreaterThan(mesh.vertices.count, 200, file: file, line: line)
    XCTAssertEqual(mesh.indices.count % 3, 0, file: file, line: line)
    XCTAssertTrue(mesh.indices.allSatisfy { Int($0) < mesh.vertices.count }, file: file, line: line)
    for vertex in mesh.vertices {
      let n = vertex.n
      let length2 = n.x * n.x + n.y * n.y + n.z * n.z
      XCTAssertEqual(length2, 1, accuracy: 0.001, file: file, line: line)
      XCTAssertTrue(
        abs(vertex.p.x) < 4 && abs(vertex.p.y) < 4 && abs(vertex.p.z) < 4, file: file, line: line)
      XCTAssertTrue(
        (0...1).contains(vertex.uv.x) && (0...1).contains(vertex.uv.y), file: file, line: line)
    }
    for k in stride(from: 0, to: mesh.indices.count, by: 3) {
      let point = mesh.vertices[Int(mesh.indices[k])].p
      let u = mesh.vertices[Int(mesh.indices[k + 1])].p - point
      let v = mesh.vertices[Int(mesh.indices[k + 2])].p - point
      let area = V3(u.y * v.z - u.z * v.y, u.z * v.x - u.x * v.z, u.x * v.y - u.y * v.x)
      XCTAssertNotEqual(area, .zero, file: file, line: line)
    }
  }
  func testCyst() {
    validate(.cocoon())
    let mesh = Seascape.cocoon()
    XCTAssertGreaterThan(mesh.vertices.map(\.p.z).max()!, 2.5)
    XCTAssertLessThan(mesh.vertices.map(\.p.z).min()!, -2.5)
  }
  func testColonyProfiles() {
    var profiles = Set<[V3]>()
    for biome in Biome.allCases {
      let mesh = Seascape.colony(biome)
      profiles.insert(mesh.vertices.map(\.p))
      validate(mesh)
      XCTAssertLessThan(mesh.vertices.map(\.p.y).max()!, 3.22)
    }
    XCTAssertEqual(profiles.count, 5)
  }
  func testGiantShapes() {
    var shapes = Set<Int>()
    for titan in Titan.allCases {
      let mesh = Seascape.giant(titan)
      shapes.insert(mesh.vertices.count)
      validate(mesh)
    }
    XCTAssertEqual(shapes.count, 4)
  }
  func testWakeBounded() {
    var wake = Wake()
    wake.advance(.zero, dt: 0)
    for i in 1...96 { wake.advance([Float(i) * 0.1, 0], dt: 1 / 60) }
    XCTAssertEqual(wake.path.count, Wake.count)
    XCTAssertEqual(wake.path[0].x, 9.6, accuracy: 0.01)
    XCTAssertLessThan(wake.path.last!.x, 8)
    wake.advance([0, 5], dt: 1 / 60)
    XCTAssertTrue(wake.path.allSatisfy { $0 == [0, 5] })
    wake.reset()
    XCTAssertTrue(wake.path.isEmpty)
  }
}
