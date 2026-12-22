import Foundation
import XCTest

@testable import GenesisCore

final class FilmTests: XCTestCase {
  func testNeutralLensPreservesExistingView() {
    let lens = PhotoRig()
    XCTAssertEqual(lens.placement, .center)
    XCTAssertEqual(lens.tilt, 0.84, accuracy: 1e-5)
    XCTAssertEqual(lens.altitude, 1, accuracy: 1e-5)
    XCTAssertEqual(lens.offset(orbit: 4, zoom: 2, aspect: 2.16), .zero)
  }

  func testVerticalOrbitDoesNotDollyOrReachThePoles() {
    var camera = PhotoRig()
    for i in -240...240 {
      camera.raise(to: Float(i) / 100)
      let y = camera.altitude
      let z = y * camera.tilt
      XCTAssertGreaterThan(y, 0.2)
      XCTAssertGreaterThan(z, 0.2)
      XCTAssertEqual(hypot(y, z), PhotoRig.distance, accuracy: 1e-5)
    }
    XCTAssertEqual(camera.elevation, PhotoRig.range.upperBound)
    camera.raise(to: .nan)
    camera.raise(to: .infinity)
    XCTAssertEqual(camera.elevation, PhotoRig.range.upperBound)
  }

  func testThirdsAreStableOverOrbitAndZoom() {
    var camera = PhotoRig()
    for _ in 0..<3 {
      camera.shift()
      for angle in stride(from: -Float.pi, through: .pi, by: .pi / 12) {
        for aspect: Float in [1.50, 1.77, 2.16] {
          for zoom: Float in [0.6, 1, 2, 8] {
            let aim = camera.offset(orbit: angle, zoom: zoom, aspect: aspect)
            let right = V3(cos(angle), 0, -sin(angle))
            let width = 2 * tan(Float.pi * 49 / 360) * zoom * PhotoRig.distance * aspect
            let screen = -(aim * right).sum() / width
            XCTAssertEqual(screen, camera.placement.horizontal, accuracy: 1e-5)
            XCTAssertEqual(aim.y, 0)
          }
        }
      }
    }
    XCTAssertEqual(camera.placement, .center)
  }

  func testExposureLimitsAndUprightFocusCoordinates() {
    var recipe = FilmRecipe(tone: .original, ev: 0, softness: 0)
    XCTAssertTrue(recipe.natural)
    recipe.focus([0.75, 0.25])
    XCTAssertEqual(recipe.focusPixel([1024, 512]), [768, 384])
    XCTAssertEqual(recipe.focusPixel([2048, 1024]), [1536, 768])
    recipe.focus([.infinity, .nan])
    XCTAssertEqual(recipe.focal, [0.75, 0.25])
    recipe.focus([-1, 2])
    XCTAssertEqual(recipe.focusPixel([100, 50]), [0, 0])
    recipe.softness = 0.75
    XCTAssertEqual(recipe.radius(1080), 2 * recipe.radius(540), accuracy: 0.001)
    recipe.ev = -99
    XCTAssertEqual(recipe.stops, -1.5)
    recipe.ev = 99
    XCTAssertEqual(recipe.stops, 1.5)
    XCTAssertFalse(recipe.natural)
  }

  func testGradesHaveDistinctPalettesAndNeutralMonochrome() {
    let pixel: V3 = [0.14, 0.76, 0.42]
    var swatches = Set<V3>()
    for tone in FilmTone.allCases {
      let rows = tone.rows
      let result = V3((pixel * rows.0).sum(), (pixel * rows.1).sum(), (pixel * rows.2).sum())
      XCTAssertTrue(swatches.insert(result).inserted)
      if tone == .silver {
        XCTAssertEqual(result.x, result.y)
        XCTAssertEqual(result.y, result.z)
      }
      if tone == .original { XCTAssertEqual(result, pixel) }
    }
  }

  func testSingleRosetteMeshHasNoInvalidFaces() {
    let mesh = TitleGarden.rosette()
    XCTAssertEqual(mesh.indices.count / 3, 89 * 4 * 17 * 2)
    XCTAssertLessThan(mesh.vertices.count, 10_000)
    XCTAssertTrue(mesh.indices.allSatisfy { Int($0) < mesh.vertices.count })
    var minRadius: Float = 100
    var maxRadius: Float = 0
    for v in mesh.vertices {
      let radius = hypot(v.p.x, v.p.z)
      minRadius = min(minRadius, radius)
      maxRadius = max(maxRadius, radius)
      XCTAssertTrue(v.p.y.isFinite)
      XCTAssertEqual((v.n * v.n).sum(), 1, accuracy: 1e-3)
    }
    XCTAssertGreaterThan(minRadius, 1.4)
    XCTAssertGreaterThan(maxRadius, 4)
    XCTAssertLessThan(maxRadius, 4.8)
  }
}
