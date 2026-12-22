import Foundation

/// A moving school and a rotating biological storm share the simulation clock.
/// The 72 s tide changes heading on each transit. Nothing advances during pause
/// and the field can be reconstructed from old saves without extra RNG calls.
struct PelagicWeather {
  let clock: Float
  let depth: Float
  let heading: V
  let school: V
  let eye: V
  let schoolPower: Float
  let stormPower: Float
  private let darkness: Float

  static let eyeRadius: Float = 1.65
  static let outerRadius: Float = 6.25
  static let schoolLength: Float = 4.1
  static let schoolWidth: Float = 2.45

  private static func ramp(_ a: Float, _ b: Float, _ value: Float) -> Float {
    let v = min(1, max(0, (value - a) / (b - a)))
    return v * v * (3 - 2 * v)
  }

  init(clock: Float, depth: Float) {
    self.clock = clock
    self.depth = depth
    let tide = clock.truncatingRemainder(dividingBy: 288)
    let t = tide.truncatingRemainder(dividingBy: 72)
    let angle = -0.28 + 1.91 * floor(tide / 72)
    heading = V(cos(angle), sin(angle))
    let cross = V(-heading.y, heading.x)
    school = heading * ((t - 20) * 2.16)
    eye = cross * ((52 - t) * 1.83)
    schoolPower = Self.ramp(8, 10, t) * (1 - Self.ramp(30, 32, t))
    stormPower = Self.ramp(36, 39, t) * (1 - Self.ramp(65, 68, t))
    darkness = Self.ramp(48, 120, depth) * (1 - 0.62 * Self.ramp(146, 170, depth))
  }

  // This penumbra is shared with the water-column shader. Both pockets exist
  // even in the Cradle. Far below, only the sanctuary receives scattered light.
  func umbra(at point: V) -> Float {
    let cove = 1 - Self.ramp(2.4, 6.3, (point - V(9, -5)).length)
    let trench = 1 - Self.ramp(2, 6.8, (point - V(-12, 9)).length)
    return max(darkness, max(cove, trench))
  }

  func shoal(at point: V) -> Float {
    guard schoolPower > 0 else { return 0 }
    let delta = point - school
    let x = (delta.x * heading.x + delta.y * heading.y) / Self.schoolLength
    let y = (delta.y * heading.x - delta.x * heading.y) / Self.schoolWidth
    return schoolPower * (1 - Self.ramp(0.52, 1, x * x + y * y))
  }

  func storm(at point: V) -> Float {
    guard stormPower > 0 else { return 0 }
    let d = (point - eye).length
    return stormPower * Self.ramp(Self.eyeRadius, 2.75, d)
      * (1 - Self.ramp(4.5, Self.outerRadius, d))
  }

  func flow(at point: V) -> V {
    let calm = V(sin(0.32 * point.y + clock * 0.23), cos(point.x * 0.27)) * 0.43
    guard stormPower > 0 else { return calm }
    let delta = point - eye
    let radius = delta.length
    guard radius > Self.eyeRadius, radius < Self.outerRadius else { return calm }
    let normal = delta / radius
    return calm + (V(-normal.y, normal.x) * 1.13 + normal * 0.22) * storm(at: point)
  }

  /// The safe eye does not siphon energy. Shells filter spores. Lantern fry
  /// replenish any swimmer that follows them. This is separate from biomatter.
  func energyRate(at point: V, shell: Float) -> Float {
    if schoolPower > 0 { return 4.2 * shoal(at: point) }
    if stormPower > 0 { return -2.35 * storm(at: point) / (1 + 0.6 * shell) }
    return 0
  }

  func sight(_ base: Float, at point: V, antenna: Float) -> Float {
    let dimming = 0.31 * umbra(at: point) + 0.19 * storm(at: point)
    let scale = 1 - dimming / (1 + 1.65 * antenna)
    return min(base, max(3.2, base * scale))
  }
}

extension World {
  var pelagic: PelagicWeather { PelagicWeather(clock: clock, depth: ocean.depth) }

  func pelagicSight(for a: Animal) -> Float {
    pelagic.sight(ocean.sight(for: a.dna), at: a.pos, antenna: a.dna[.antenna]) * a.sightFactor
  }

  var pelagicNotice: String? {
    let field = pelagic
    let pos = player.pos
    if field.stormPower > 0.1 {
      let r = (field.eye - pos).length
      if r <= PelagicWeather.eyeRadius { return "Occhio della tempesta · Al riparo" }
      if r < PelagicWeather.outerRadius { return "Spore viola · Cerca il centro chiaro" }
      if r < PelagicWeather.outerRadius + 2.8 { return "Tempesta biologica · Evita le spore" }
    }
    if field.shoal(at: pos) > 0.05 { return "Banco di lanterne · Energia in arrivo" }
    if field.schoolPower > 0.2 && (field.school - pos).length < 7 {
      return "Migrazione · Segui le lanterne dorate"
    }
    if field.umbra(at: pos) > 0.74 {
      return player.dna[.antenna] > 0 ? "Penombra · Sensori attivi" : "Penombra · Vista ridotta"
    }
    return nil
  }

  mutating func exchangePlankton(_ field: PelagicWeather, dt: Float) {
    guard field.stormPower > 0 || field.schoolPower > 0 else { return }
    for i in animals.indices where animals[i].hp > 0 {
      let rate = field.energyRate(at: animals[i].pos, shell: animals[i].dna[.shell])
      if rate != 0 { animals[i].energy = min(100, max(0, animals[i].energy + dt * rate)) }
    }
  }
}

extension Seascape {
  /// One batched mesh. Narrow, finned larvae form a projected ellipse inside
  /// the same dimensions used by the food exchange. Local +X is downstream.
  static func lanterns(detailed: Bool) -> Self {
    var mesh = Self()
    let count = detailed ? 43 : 17
    for i in 0..<count {
      let angle = Float(i) * 2.399963
      let r = sqrt((Float(i) + 0.25) / Float(count)) * 0.89
      let x = cos(angle) * r * PelagicWeather.schoolLength
      let z = sin(angle) * r * PelagicWeather.schoolWidth
      let y = 0.12 * sin(angle * 3.2)
      let origin = V3(x, y, z)
      let size = 0.81 + 0.21 * cos(angle * 2.17)
      let first = mesh.vertices.count
      mesh.grid(detailed ? 8 : 6, detailed ? 11 : 7) { u, v in
        let a = 2 * Float.pi * u
        let cross = 0.045 * sin(Float.pi * v) + 0.005
        let wing = 0.129 * exp(-55 * (v - 0.38) * (v - 0.38))
        let tail = 0.078 * max(0, 5 * v - 4)
        let fin = abs(cos(a))
        let extent = cross + (wing + tail) * fin * fin
        let sweep = 0.75 * wing * fin - 0.38 * tail * fin
        let along = 0.18 - v * 0.45 - sweep
        return origin + V3(along, sin(a) * cross, cos(a) * extent) * size
      }
      // V may be reflected by the material pipeline. The folded encoding
      // recovers the longitudinal coordinate from either sign convention.
      for j in first..<mesh.vertices.count {
        let uv = mesh.vertices[j].uv
        mesh.vertices[j].uv = [Float(i) + uv.x * 0.75, -uv.y]
      }
    }
    return mesh
  }
}
