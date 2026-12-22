#if GENESIS_REPLAY || (GENESIS_REFERENCE && targetEnvironment(simulator))
import Foundation

#if GENESIS_REPLAY
@testable import GenesisCore
#endif

extension ReferenceScene {
  /// Approximate the submerged Metal layers with depth-tested samples.
  /// Only decorative pulses use render time. The world fixes all event positions.
  func conditions(_ w: World, time: Float) {
    let sea = w.pelagic
    let pos = w.player.pos
    let range = image.lens.distance * 2
    let shade = sea.umbra(at: pos)
    if shade > 0 {
      let light = w.player.dna[.volt] * 0.21 + w.player.dna[.antenna] * 0.1
      let transmission = 1 - shade * max(0.1, 0.67 - light)
      image.rgb.withUnsafeMutableBufferPointer { pixels in
        for i in pixels.indices { pixels[i] *= transmission }
      }
    }

    for zone in Province.allCases {
      guard let bed = w.regions?[zone], (zone.center - pos).length < range + Province.radius else {
        continue
      }
      let phase = bed.phase
      let ink: RGB
      switch phase {
      case .resting: ink = zone.pigment * 0.44
      case .bloom: ink = zone.pigment
      case .bleached: ink = [0.57, 0.16, 0.055]
      case .extinct: ink = [0.12, 0.16, 0.21]
      }
      // Trace the eight curved lobes and the necklace of 32 peripheral pearls.
      let reach: Float = phase == .bloom ? 0.67 : 0.45
      let t: Float = phase == .extinct ? 0 : time
      for i in 0..<384 {
        let a = Float(i) * (2 * Float.pi / 384)
        let r = 0.23 + reach * (0.5 + 0.5 * cos(8 * a))
        let tide = 0.13 * sin(3 * a + t * 0.52) + 0.05 * cos(9 * a - t * 0.83)
        let theta = a - 0.5 * r - tide / 8
        let point = zone.center + V(cos(theta), sin(theta)) * (r * Province.radius)
        let pulse = 0.72 + 0.28 * cos(9 * r - 1.6 * t)
        if phase != .extinct || sin(a * 17) > 0 {
          image.beam(v3(point, -0.83), 0.21, ink * (0.19 * pulse))
        }
        if i % 12 == 0 {
          let tip = zone.center + V(cos(a), sin(a)) * (0.92 * Province.radius)
          image.beam(v3(tip, -0.83), 0.095, ink * pulse, hard: 0.2)
        }
      }
    }

    if sea.schoolPower > 0 && (sea.school - pos).length < range + PelagicWeather.schoolLength {
      let side = V(-sea.heading.y, sea.heading.x)
      for i in 0..<43 {
        let a = Float(i) * 2.399963
        let r = sqrt((Float(i) + 0.25) / 43) * 0.89
        let along = sea.heading * (cos(a) * PelagicWeather.schoolLength)
        let across = side * (sin(a) * PelagicWeather.schoolWidth)
        let p = sea.school + (along + across) * r
        let light = RGB(1, 0.66, 0.15) * sea.shoal(at: p)
        let y = -0.55 + 0.12 * sin(a * 3.2)
        image.beam(v3(p, y), 0.34, light * 0.14)
        image.beam(v3(p, y), 0.097, light, hard: 0.35)
        let tail = p - sea.heading * 0.13 + side * (0.05 * sin(a + time * 6))
        image.beam(v3(tail, y), 0.085, light * 0.55)
      }
    }

    guard sea.stormPower > 0, (sea.eye - pos).length < range + PelagicWeather.outerRadius else {
      return
    }
    image.halo(sea.eye, PelagicWeather.eyeRadius, RGB(0.28, 0.68, 0.55) * sea.stormPower,
               haze: 0, level: -0.41)
    for i in 0..<400 {
      let r = PelagicWeather.eyeRadius + Float(i / 4) * 0.046
      let a = Float(i % 4) * (Float.pi / 2) - 0.715 * r + 0.32 * time
      let p = sea.eye + V(cos(a), sin(a)) * r
      image.beam(v3(p, -0.41), 0.54, RGB(0.078, 0.014, 0.09) * sea.storm(at: p))
    }
    let t = sea.clock.truncatingRemainder(dividingBy: 72)
    for i in 0..<144 {
      let n = Float(i)
      let r = 3.96 + 1.83 * sin(n * 2.384 + t * 0.3)
      let a = n * 2.399963 + t * (1.42 / r)
      let p = sea.eye + V(cos(a), sin(a)) * r
      let size = 0.157 + 0.083 * cos(n * 5 + t * 1.7)
      image.beam(v3(p, 0.42 * sin(t * 2.1 + n)), size, RGB(0.82, 0.22, 0.92) * sea.storm(at: p))
    }
  }
}
#endif
