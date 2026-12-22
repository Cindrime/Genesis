import Foundation

/// The original photo camera is the centre detent. Changing elevation rotates
/// around the swimmer while keeping its distance to the lens constant.
struct PhotoRig: Equatable {
  enum Placement: Int, CaseIterable {
    case center, left, right
    var name: String { ["Centro", "Terzo sinistro", "Terzo destro"][rawValue] }
    var horizontal: Float { self == .center ? 0 : (self == .left ? -1 : 1) / 6 }
  }

  static let home: Float = atan2(1, 0.84)
  static let range: ClosedRange<Float> = 0.26...1.34
  static let distance: Float = sqrt(1 + 0.84 * 0.84)
  var placement: Placement = .center
  private(set) var elevation = Self.home
  var tilt: Float { cos(elevation) / sin(elevation) }
  var altitude: Float { sin(elevation) * Self.distance }
  var degrees: Int { Int((elevation * 180 / .pi).rounded()) }

  mutating func raise(to angle: Float) {
    guard angle.isFinite else { return }
    elevation = min(Self.range.upperBound, max(Self.range.lowerBound, angle))
  }

  mutating func shift() {
    placement = Placement(rawValue: placement.rawValue + 1) ?? .center
  }

  /// PerspectiveCamera uses a vertical 49° FoV. Move the camera along its
  /// instantaneous right axis, keeping the selected third stable while orbiting.
  func offset(orbit: Float, zoom: Float, aspect: Float) -> V3 {
    let width = 2 * tan(49 * Float.pi / 360) * Self.distance * zoom * aspect
    return V3(cos(orbit), 0, -sin(orbit)) * (-placement.horizontal * width)
  }
}

enum FilmTone: String, CaseIterable, Sendable {
  case original = "Naturale", nocturne = "Notte", amber = "Ambra", bloom = "Corallo", silver = "Argento"

  /// Linear RGB rows for CIColorMatrix. The monochrome mix uses Rec. 709 luma.
  var rows: (V3, V3, V3) {
    switch self {
    case .original: return ([1, 0, 0], [0, 1, 0], [0, 0, 1])
    case .nocturne: return ([0.65, 0.02, 0.18], [0.03, 0.61, 0.15], [0.04, 0.22, 1.1])
    case .amber: return ([0.95, 0.48, 0.06], [0.12, 0.77, 0.04], [0.11, 0.02, 0.49])
    case .bloom: return ([1.04, 0.16, 0.16], [0, 0.75, 0.14], [0.18, 0.12, 0.9])
    case .silver:
      let luma: V3 = [0.2126, 0.7152, 0.0722]
      return (luma, luma, luma)
    }
  }
  var vignette: Float {
    switch self {
    case .original: return 0
    case .nocturne: return 0.92
    case .amber: return 0.44
    case .bloom: return 0.32
    case .silver: return 0.65
    }
  }
}

/// Output coordinates use Core Image's bottom-left origin. Focus is recorded
/// in normalized UI coordinates, so a draft and a full-size print agree.
struct FilmRecipe: Equatable, Sendable {
  var tone = FilmTone.original
  var ev: Float = 0
  var softness: Float = 0
  private(set) var focal = V(0.5, 0.5)

  mutating func focus(_ point: V) {
    guard point.x.isFinite && point.y.isFinite else { return }
    focal = V(min(1, max(0, point.x)), min(1, max(0, point.y)))
  }

  func focusPixel(_ size: V) -> V { V(focal.x, 1 - focal.y) * size }
  func radius(_ shortSide: Float) -> Float { min(1, max(0, softness)) * shortSide * 0.014 }
  var stops: Float { min(1.5, max(-1.5, ev)) }
  var natural: Bool { tone == .original && stops == 0 && softness == 0 }
}

enum TitleGarden {
  /// Spiraling mantle with two counter-wound whorls. One mesh for all 89 fronds.
  static func rosette() -> Seascape {
    var mesh = Seascape()
    for ring in 0...1 {
      let count = ring == 0 ? 55 : 34
      let handedness: Float = ring == 0 ? 1 : -1
      for i in 0..<count {
        let start = 2 * Float.pi * Float(i) / Float(count)
        let phase = Float(i) * 2.399963
        let reach: Float = (ring == 0 ? 2.42 : 1.23) + 0.32 * sin(phase) + 0.21 * cos(5 * start)
        let root: Float = ring == 0 ? 1.73 : 1.45
        mesh.grid(4, 17) { u, t in
          let bulge = sin(t * .pi)
          let fold = sin(.pi * u)
          let ribbon = (u - 0.5) * (0.008 + 0.13 * bulge) * (1 - 0.38 * t)
          let a = start + handedness * (0.84 * t + 0.19 * sin(5.4 * t)) + ribbon
          let r = root + reach * t + 0.14 * fold * bulge
          let h = -0.15 * t + bulge * (0.26 * cos(phase + 2.3 * t) + 0.15 * fold)
          return [r * cos(a), h, r * sin(a)]
        }
      }
    }
    return mesh
  }
}
