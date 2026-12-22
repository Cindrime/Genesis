import Foundation

@testable import GenesisCore

/// Editorial cuts in a single run. Frames are sampled every two fixed steps.
struct Moment {
  let world: World
  let frame: Int
  let chapter: Int
  let cues: [Sound]
  var shot: Shot
}
struct Route {
  static let rate = 30
  var shots: [Moment] = []
  var outro = [Moment]()
  var timeline = ""
  init() {
    var p = Swimmer(2026)
    var sounds: [Sound] = [.molt]
    var tape = [(world: World, sounds: [Sound])]()
    var apex = 0
    var combat = 0
    var landStart = 0
    var legs = 0
    var bones = 0
    var breaks = [Titan: Int]()
    while !p.finished {
      if p.frames.isMultiple(of: 2) {
        tape.append((p.w, sounds))
        sounds.removeAll(keepingCapacity: true)
      }
      p.tick()
      sounds += p.cues
      let w = p.w
      let f = p.frames & ~1
      if w.player.dna.total >= 8 && combat == 0 { combat = f }
      if w.player.dna.stage == 3 && apex == 0 { apex = f }
      if let g = w.ocean.giant, g.released && breaks[g.kind] == nil { breaks[g.kind] = f }
      if let shore = w.shore {
        if landStart == 0 { landStart = f + (p.frames % 2) * 2 }
        if legs == 0 && shore.adaptation >= 2 { legs = f }
        if bones == 0 && shore.adaptation >= 3 { bones = f }
      }
    }
    guard breaks.count == 4, let mother = breaks[.mother], let levi = breaks[.leviathan],
      let dev = breaks[.devourer], let elder = breaks[.ancient], p.w.shore?.settled == true
    else { fatalError("Pilot route drift. Recheck the seed and gameplay inputs.") }
    let finish = tape.count * 2
    let sections = [
      0..<484, combat..<(combat + 242), (apex - 48)..<(apex + 162),
      (mother - 264)..<(mother + 62), (levi - 232)..<(levi + 54), (dev - 232)..<(dev + 54),
      (elder - 176)..<(elder + 136), (landStart - 164)..<landStart, landStart..<finish,
    ]
    var center = V3.zero
    var last: Float = 0
    var growth = 0
    for (chapter, span) in sections.enumerated() {
      for f in stride(from: span.lowerBound, to: span.upperBound, by: 2) {
        let w = tape[f / 2].world
        let sounds = tape[f / 2].sounds
        let u = Float(f - span.lowerBound) / Float(span.count)
        func progress(_ a: Int, _ b: Int) -> Float { smooth(Float(a), Float(b), Float(f)) }
        let body = w.player
        let height = w.onLand ? w.bodyY(0, at: Float(f) / 60) : 0
        let position = v3(body.pos, height)
        var target = position
        var shot = Shot(8.8, 1, 0)
        switch chapter {
        case 0:
          let reveal = progress(55, 152)
          let pull = progress(280, 387)
          shot = Shot(3.43 + 0.93 * reveal + 1.55 * pull, 0.82 + 0.34 * u, -0.52 + 0.94 * u)
          shot.shift = V(0.205 * (1 - progress(66, 155)), -0.034)
          shot.isolate = f < 96
        case 1:
          shot = Shot(8.2 + 1.6 * u, 1.08, -0.19 + 0.39 * u)
        case 2:
          shot = Shot(7.46 - 1.42 * sin(Float.pi * u), 0.84 + 0.24 * u, 0.43 - 0.64 * u)
        case 3, 4, 5, 6:
          let zoom: Float = [Float(11.9), 13.1, 12.3, 15.2][chapter - 3]
          let angle: Float = chapter % 2 == 0 ? 1 : -1
          shot = Shot(
            zoom - 1.94 * sin(Float.pi * u), 1.01 + 0.085 * sin(Float.pi * u),
            angle * (-0.18 + 0.39 * u))
          if let g = w.ocean.giant {
            target += v3((g.pos - body.pos).limited(6)) * (0.39 * (1 - g.retreat))
          }
        case 7:
          shot = Shot(10.3 - 3.1 * u, 1.14 - 0.37 * u, 0.24 - 0.41 * u)
        default:
          let rise = progress(landStart + 44, landStart + 210)
          let crawl = progress(legs - 16, legs + 120) - progress(bones - 28, bones + 138)
          let nest = progress(finish - 224, finish)
          let orbit = -0.035 - 0.79 * crawl + 0.53 * nest
          shot = Shot(
            7.28 + 1.88 * rise - 2.03 * crawl - 1.76 * nest,
            0.087 + 0.47 * rise - 0.27 * crawl - 0.37 * nest, orbit)
          shot.shift = V(0, 0.11 * (1 - rise) + 0.04 * crawl + 0.06 * nest)
          if let land = w.shore, !land.alphaDefeated && land.adaptation == 3 {
            target += v3((Shore.nest - body.pos).limited(2)) * 0.26
          }
        }
        if body.transforming && !w.onLand { shot.isolate = true }
        if f == span.lowerBound {
          center = target
          last = height
        }
        center += (target - center) * 0.46
        last += (height - last) * 0.21
        center.y = last
        shot.focus = center
        let first = chapter == 0 ? 0.24 : 0.048
        let end = chapter == sections.count - 1 ? 0.055 : 0.048
        let local = Float(f - span.lowerBound) / 60
        let remaining = Float(span.upperBound - f) / 60
        shot.fade = min(smooth(0, Float(first), local), smooth(0, Float(end), remaining))
        shots.append(Moment(world: w, frame: f, chapter: chapter, cues: sounds, shot: shot))
        if body.dna.total > growth { growth = body.dna.total }
      }
    }
    precondition(
      growth == 9 && p.w.homecoming != nil && p.w.trophies.count == 4 && p.w.shore?.settled == true
        && !p.w.dead, "Route drift. Recheck driver/cuts against this Core.")
    precondition(shots.count == sections.map({ $0.count / 2 }).reduce(0, +))
    // A final orbital view of the settled state. No synthetic movements,
    // input or rewards are inserted after the last actual simulation tick.
    for i in 0..<72 {
      let u = Float(i) / 71
      var camera = Shot(6.7 + 1.4 * u, 0.12 + 0.07 * u, -0.23 + 0.38 * u)
      camera.shift = V(0.184, 0.075)
      camera.fade = smooth(0, 0.12, u) * (1 - smooth(0.78, 1, u))
      outro.append(
        Moment(
          world: p.w, frame: finish + 2 * i, chapter: 9, cues: i == 0 ? p.cues : [], shot: camera))
    }
    timeline =
      "seed=2026 fixedSteps=\(p.frames) worldTick=\(p.w.tick) outputFrames=\(shots.count+outro.count) kills=\(p.w.kills) mutations=\(growth) trophies=\(p.w.trophies.count) homecoming=true settled=true"
  }
}
