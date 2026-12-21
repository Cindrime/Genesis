import Foundation

// Count the vertex data copied by Skin.init and Skin.update in 176c447.
// No RealityKit allocation, GPU event or frame presentation is measured here.
private struct SurfaceKey: Hashable {
  let dna: DNA
  let detailed: Bool
}

private struct Footprint {
  let vertices: Int
  let bytes: Int

  init(_ key: SurfaceKey) {
    let a = Anatomy(parts: key.dna.anatomy(), detailed: key.detailed)
    vertices = a.vertices.count
    bytes = vertices * MemoryLayout<Vertex>.stride + a.indices.count * MemoryLayout<UInt32>.stride
  }
}

struct Budget {
  let high: Bool
  var lifetime: Float?
  private var prior = [Int: Bool]()
  private var windows = [Int: SkinWindow]()
  private var known = [SurfaceKey: Footprint]()
  private var skins = [Int: SurfaceKey]()
  private var frames = 0, builds = 0, first = 0, swaps = 0, repeatBuilds = 0
  private var peakResident = 0, peakHidden = 0, peakVisible = 0
  private var poses = 0, heroVertices = 0, initialBytes = 0, duplicateBytes = 0
  private var copies = [Int]()
  #if UPLOADS
    // CPU-side staging capacity for one reusable source per occupied slot.
    private var peakSource = 0
  #endif

  init(high: Bool, lifetime: Float? = nil) {
    self.high = high
    self.lifetime = lifetime
  }

  mutating func draw(_ w: World, step: Int) {
    // At 30 Hz render after every pair of 60 Hz simulation steps.
    if !high && step % 2 == 0 { return }
    frames += 1
    let hero = w.player
    precondition(w.imprint == nil && hero.dna.total == 9)
    let sight = w.ocean.sight(for: hero.dna)
    if skins.count > 0 {
      for i in prior.keys.filter({ $0 >= w.animals.count }) { prior[i] = nil; windows[i] = nil }
      for i in skins.keys.filter({ $0 >= w.animals.count }) { skins[i] = nil; windows[i] = nil }
    }
    var visible = 0, activeBytes = 0, vertices = 0
    for (i, a) in w.animals.enumerated() {
      let d = (a.pos - hero.pos).length
      let shown = i == 0 || d <= sight + 0.7
      var returning = false
      if let lifetime {
        let decision = windows[i, default: SkinWindow()].advance(
          player: i == 0, visible: shown, distance: d, high: high,
          dt: high ? 1.0 / 60 : 1.0 / 30, lifetime: lifetime)
        switch decision {
        case .absent, .hide: precondition(!shown); continue
        case .release: precondition(!shown); skins[i] = nil; continue
        case .display(let detail, let refresh):
          precondition(shown && detail == (i == 0 || (high && d < (prior[i] == true ? 4.65 : 3.65))))
          returning = refresh
        }
      }
      if !shown { continue }
      let old = skins[i]
      let detailed = i == 0 || (high && d < (prior[i] == true ? 4.65 : 3.65))
      prior[i] = detailed
      let key = SurfaceKey(dna: a.dna, detailed: detailed)
      let rebuild = old != key
      if rebuild {
        builds += 1
        if frames == 1 { first += 1 }
        if let old, old.dna == key.dna { swaps += 1 }
        if known[key] == nil { known[key] = Footprint(key) } else { repeatBuilds += 1 }
        skins[i] = key
      }
      let cost = known[key]!
      if rebuild {
        initialBytes += cost.bytes
        duplicateBytes += cost.vertices * MemoryLayout<Vertex>.stride
      }
      visible += 1
      activeBytes += cost.bytes
      let skip = detailed ? 2 : high ? 3 : 2
      let due = SkinWindow.scheduled(index: i, frame: frames, high: high, detailed: detailed)
      precondition(due == (i == 0 || (frames + i) % skip == 0))
      if rebuild || returning || due {
        if i == 0 { heroVertices += cost.vertices }
        vertices += cost.vertices
        poses += 1
      }
    }
    copies.append(vertices)
    let retained = skins.values.reduce(0) { $0 + known[$1]!.bytes }
    #if UPLOADS
      let stagedVertices = skins.values.reduce(0) { $0 + known[$1]!.vertices }
      peakSource = max(peakSource, stagedVertices * MemoryLayout<Vertex>.stride)
    #endif
    peakVisible = max(peakVisible, visible)
    peakResident = max(peakResident, retained)
    peakHidden = max(peakHidden, retained - activeBytes)
  }

  func report(_ w: World, build: Int, seed: Int) {
    #if UPLOADS
      precondition(lifetime == 1 && MemoryLayout<Vertex>.stride == 48)
      let plumes = (136 + 100 + 184) * 4 * MemoryLayout<Vertex>.stride
      let source = peakSource + plumes
      print("budget,\(build),\(seed),\(high ? 60 : 30),\(w.tick),\(frames),\(peakSource),\(plumes),\(source),\(source * 3),\(w.player.energy),\(w.player.hp)")
    #else
      let sorted = copies.sorted()
      let p95 = sorted[(95 * frames + 99) / 100 - 1]
      let totals: [Int] = [build, seed, high ? 60 : 30, w.tick, frames, first, builds, swaps,
                          repeatBuilds, peakVisible, peakResident, peakHidden, poses, copies.reduce(0, +),
                          heroVertices, p95, sorted.last!, initialBytes, duplicateBytes]
      let prefix = lifetime.map { "trim,\($0)" } ?? "budget"
      print("\(prefix)," + totals.map(String.init).joined(separator: ",") + ",\(w.player.energy),\(w.player.hp)")
    #endif
  }
}
