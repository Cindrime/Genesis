import XCTest

@testable import GenesisCore

final class LineageTests: XCTestCase {
  func testFoundingGeneSurvivesConvergence() throws {
    var forms = [[Tissue]]()
    for first in Gene.allCases {
      var w = World(seed: 43)
      w.mass = 2000
      w.kills = 7
      let plan = [first] + Gene.allCases.filter { $0 != first } + Gene.allCases
      for g in plan {
        XCTAssertNil(w.imprint)
        XCTAssertTrue(w.evolve(g))
      }
      XCTAssertEqual(w.imprint, first)
      let loaded = try XCTUnwrap(Archive.restore(Archive.pack(w)))
      XCTAssertEqual(loaded.imprint, first)
      XCTAssertFalse(forms.contains(first.crown))
      forms.append(first.crown)
      w.mutations = Array(plan.dropFirst())
      XCTAssertNil(w.imprint)
    }
  }

  func testCrownFitsNativeBounds() {
    var dna = DNA()
    dna.ranks = Array(repeating: 2, count: 8)
    for path in FinPath.allCases {
      dna.finPath = path
      for gene in Gene.allCases {
        for high in [false, true] {
          var mesh = Anatomy(parts: dna.anatomy() + gene.crown, detailed: high)
          XCTAssertLessThan(mesh.vertices.count, high ? 16000 : 4500)
          mesh.budding = Set(dna.anatomy().count..<mesh.parts.count)
          for motion in Motion.allCases {
            mesh.pose(Float(motion.rawValue) / 30, motion, 0.5, 1)
            XCTAssertTrue(
              mesh.vertices.allSatisfy {
                abs($0.p.x) < 4 && abs($0.p.y) < 4 && abs($0.p.z) < 4
                  && abs(($0.n * $0.n).sum() - 1) < 0.001
              })
          }
        }
      }
    }
  }
}
