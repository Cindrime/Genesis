import XCTest
@testable import GenesisCore
final class Geometry: XCTestCase {
    func testSwimmer() {
        var mesh = Anatomy(parts:Morph.larva(fins:1),detailed:true)
        XCTAssertGreaterThan(mesh.vertices.count,Anatomy(parts:Morph.larva(fins:0),detailed:true).vertices.count)
        XCTAssertEqual(Int(mesh.indices.max()!),mesh.vertices.count-1)
        let initial = mesh.vertices.map(\.p)
        for action in Motion.allCases {
            mesh.pose(1.1,action,0.55,0.1)
            XCTAssertTrue(mesh.vertices.allSatisfy { $0.p.x.isFinite && $0.n.y.isFinite })
            XCTAssertNotEqual(initial[100]-initial[1320],mesh.vertices[100].p-mesh.vertices[1320].p)
        }
    }
}
