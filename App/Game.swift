import Combine
import RealityKit
import SwiftUI
import UIKit

enum Screen { case menu, swim, pause, genes, molt, lost, photo, lineage, family }

@MainActor final class Game: NSObject, ObservableObject {
  let store = NurseryStore()
  @Published var nursery = false
  @Published private(set) var collection = CollectionBook(
    data: UserDefaults.standard.data(forKey: "exodus.collection"))
  @Published var previewDye: Dye?
  private func keep(_ book: CollectionBook) {
    guard collection != book, let data = try? JSONEncoder().encode(book) else { return }
    UserDefaults.standard.set(data, forKey: "exodus.collection")
    collection = book
  }
  private func recordGoals(_ run: World) {
    var book = collection
    book.observe(run)
    keep(book)
  }
  func wear(_ dye: Dye?) {
    guard screen == .menu, nursery else { return }
    var book = collection
    book.wear(dye)
    keep(book)
    if book.equipped != nil { store.equipped = false }
    previewDye = nil
  }
  var world = World(seed: 2026)
  func follow(_ gene: Gene?) {
    guard screen == .pause, loadFailure == nil else { return }
    var next = world
    next.track(gene)
    if write(next, fresh: false) {
      world = next
      objectWillChange.send()
    }
  }

  func redeem(_ culture: Culture) -> Int? {
    guard screen == .pause, nursery, loadFailure == nil else { return nil }
    var next = world
    guard let amount = next.exchange(culture), write(next, fresh: false) else { return nil }
    world = next
    objectWillChange.send()
    return amount
  }

  // Write the crop and its claim together. On I/O failure neither is applied.
  func harvest(_ culture: Culture, puzzle: inout Incubator?) -> Int? {
    guard screen == .pause, nursery, loadFailure == nil else { return nil }
    var next = world
    var attempt = puzzle
    let gain: Int?
    if attempt != nil {
      guard attempt?.culture == culture else { return nil }
      gain = attempt?.settle(&next, owned: store.cultures)
    } else {
      gain = next.firstDose(culture, owned: store.cultures)
    }
    guard let gain, write(next, fresh: false) else { return nil }
    puzzle = attempt
    world = next
    objectWillChange.send()
    return gain
  }

  #if DEBUG && targetEnvironment(simulator)
    var sceneForCheck: OceanRenderer? { renderer }
    private let check =
      ProcessInfo.processInfo.arguments.contains("--genesis-check") ? SimulatorCheck() : nil
  #endif
  @Published var journalPage = JournalPage.missions
  @Published var screen = Screen.menu {
    didSet {
      if screen != .swim && screen != .molt { cadence.interrupt() }
      if screen != .genes { illustration = nil }
      if oldValue == .photo && screen != .photo {
        cancelCapture()
        closePlate()
      }
      if screen == .menu { orbit = 0 }
    }
  }
  @Published var familyDepth = 0
  @Published var eggIndex = 0
  @Published var generation = 0 {
    didSet { if screen == .lineage { illustration = world.ancestor(generation) } }
  }
  @Published var guidance = !UserDefaults.standard.bool(forKey: "hideSeedGuide") {
    didSet { UserDefaults.standard.set(!guidance, forKey: "hideSeedGuide") }
  }
  @Published var study = MutationStudy(DNA()) {
    didSet { illustration = screen == .genes ? study.projection(of: world) : nil }
  }
  private(set) var illustration: World?
  @Published var error: String?
  @Published var saved = false
  private var profile = FrameGuide()
  var cadence = Cadence()
  private var nextPowerCheck: TimeInterval = 0
  @Published private(set) var energySaving = false
  var effectiveHigh: Bool { high && !energySaving }
  @Published var high = !UserDefaults.standard.bool(forKey: "eco") {
    didSet {
      UserDefaults.standard.set(!high, forKey: "eco")
      cadence.interrupt()
      link?.preferredFramesPerSecond = effectiveHigh ? 60 : 30
    }
  }
  @Published var audio = !UserDefaults.standard.bool(forKey: "mute") {
    didSet {
      UserDefaults.standard.set(!audio, forKey: "mute")
      if !audio { activeSynth?.stop() }
    }
  }
  @Published var scoreVolume =
    UserDefaults.standard.object(forKey: "score.volume") as? Float ?? 0.75
  {
    didSet { UserDefaults.standard.set(scoreVolume, forKey: "score.volume") }
  }
  @Published var haptics = !UserDefaults.standard.bool(forKey: "quiet") {
    didSet { UserDefaults.standard.set(!haptics, forKey: "quiet") }
  }
  @Published var photoRig = PhotoRig()
  @Published private(set) var plate: FilmSession?

  func develop() {
    guard screen == .photo, !capturing, let exposure, plate == nil else { return }
    plate = FilmSession(source: exposure)
  }

  func closePlate() {
    plate?.discard()
    plate = nil
  }

  @Published var magnification: Float = 1
  @Published private(set) var exposure: URL?
  @Published var photoGuides = true
  @Published var photoVitals = false
  @Published private var shot = PhotoRequest()
  private let photoVault = PhotoVault()
  var capturing: Bool { shot.busy }
  @Published private(set) var mutation: Gene?
  var input = Input()
  var orbit: Float = 0
  enum Launch { case warming, ready, delayed }
  @Published private(set) var launch = Launch.warming
  private let light = FirstLightProbe()
  func retryLight() {
    light.reset()
    launch = .warming
  }
  func proceed() { launch = .ready }
  // The title and StoreKit can present before constructing the audio graph.
  // Stop operations must not start an engine just to silence an idle menu.
  private var activeSynth: Synth?
  private var synth: Synth {
    if let activeSynth { return activeSynth }
    let engine = Synth()
    engine.onOutputSuspended = { [weak self] in
      guard let self, self.audio, [.swim, .molt, .genes].contains(self.screen) else { return }
      self.pause()
    }
    activeSynth = engine
    return engine
  }
  #if DEBUG && targetEnvironment(simulator)
    var hydrophoneForCheck: (AcousticMix, Int, Int) { synth.hydrophoneForCheck }
  #endif
  #if GENESIS_REFERENCE && targetEnvironment(simulator)
    let reference = ReferenceOutput()
    func connectReference(_ image: UIImageView) {
      reference.view = image
      previous = 0
      link?.invalidate()
      let display = CADisplayLink(target: self, selector: #selector(frame(_:)))
      display.preferredFramesPerSecond = 30
      display.add(to: .main, forMode: .common)
      link = display
      #if DEBUG
        LaunchTrace.report("Swift CPU reference renderer")
      #endif
    }
    func disconnectReference(_ image: UIImageView) {
      guard reference.view === image else { return }
      link?.invalidate()
      link = nil
      reference.view = nil
      activeSynth?.stop()
    }
  #endif
  private weak var view: ARView?
  private var renderer: OceanRenderer?
  private var link: CADisplayLink?
  private var previous: CFTimeInterval = 0
  private var accumulator: Float = 0
  private var lastRefresh = 0
  private var nextSave = 600
  private let slot = SaveWriter(SaveSlot(directory: .documentsDirectory))
  @Published private(set) var loadFailure: SaveSlot.Failure?
  override init() {
    super.init()
    photoVault.prune()
    switch slot.load() {
    case .missing, .ended: return
    case .blocked(let failure):
      error = failure.localizedDescription
      loadFailure = failure
      return
    case .familyEnd(let run, let recovered):
      world = run
      if recovered { error = "Nido recuperato dalla copia di sicurezza." }
    case .ready(let run): world = run
    case .recovered(let run):
      world = run
      error = "Partita recuperata dalla copia di sicurezza."
    }
    recordGoals(world)
    saved = true
    mutation = world.player.dna.lastTrait?.family ?? world.history.last
    world.cancelCharge()
  }
  func attach(_ view: ARView) {
    previous = 0
    cadence.interrupt()
    self.view = view
    light.reset()
    #if DEBUG && targetEnvironment(simulator)
      LaunchTrace.report("ARView ready")
    #endif
    do { renderer = try OceanRenderer(view) } catch {
      #if DEBUG && targetEnvironment(simulator)
        LaunchTrace.fail("OceanRenderer: " + error.localizedDescription)
      #endif
      DispatchQueue.main.async { self.error = error.localizedDescription }
      return
    }
    #if DEBUG && targetEnvironment(simulator)
      LaunchTrace.report("Scene built")
    #endif
    link?.invalidate()
    let display = CADisplayLink(target: self, selector: #selector(frame(_:)))
    display.preferredFramesPerSecond = effectiveHigh ? 60 : 30
    display.add(to: .main, forMode: .common)
    link = display
  }
  func detach(_ target: ARView) {
    guard view === target else { return }
    cadence.interrupt()
    cancelCapture()
    link?.invalidate()
    link = nil
    light.reset()
    renderer = nil
    activeSynth?.stop()
  }
  private func acknowledge(_ mirrored: Bool) {
    if !mirrored { error = "Partita salvata senza copia di sicurezza. Verifica lo spazio libero." }
  }
  private func autosave() {
    guard loadFailure == nil, !world.dead else { return }
    let accepted = slot.schedule(world) { [weak self] result in
      guard let self else { return }
      switch result {
      case .success(let mirrored): self.acknowledge(mirrored)
      case .failure(let failure):
        self.error = failure.localizedDescription
        self.nextSave = self.world.tick + 120
      }
    }
    nextSave = world.tick + (accepted ? 600 : 120)
  }
  private func write(_ run: World, fresh: Bool) -> Bool {
    do {
      let mirrored = try slot.save(run, fresh: fresh)
      recordGoals(run)
      saved = !run.dead || run.closedNest
      loadFailure = nil
      acknowledge(mirrored)
      return true
    } catch {
      self.error = error.localizedDescription
      return false
    }
  }
  func save() {
    guard loadFailure == nil else { return }
    nextSave = world.tick + (write(world, fresh: false) ? 600 : 120)
  }
  func start(fresh: Bool) {
    if !fresh && world.dead { openFamily(); return }
    synth.resumeByUser()
    if fresh {
      var candidate = World(seed: UInt64.random(in: 1...UInt64.max))
      candidate.animals[0].play(.molt, 1.6)
      guard write(candidate, fresh: true) else { return }
      cadence = Cadence()
      world = candidate
      mutation = nil
      synth.play(.molt, audio: audio, haptic: haptics)
    }
    orbit = 0
    accumulator = 0
    screen = world.player.transforming ? .molt : .swim
    input = Input()
    nextSave = world.tick + 600
    lastRefresh = world.tick
  }
  private func suspendControls() {
    input = Input()
    world.cancelCharge()
    activeSynth?.stop()
  }
  func trimHidden() { renderer?.trimHidden() }
  func pause() {
    cadence.interrupt()
    previous = 0
    nextPowerCheck = 0
    cancelCapture()
    if screen == .swim || screen == .genes || screen == .molt || screen == .lineage || screen == .photo {
      suspendControls()
      journalPage = .missions
      screen = world.dead ? .lost : .pause
      save()
    }
    activeSynth?.stop()
  }
  func gallery() {
    guard screen == .pause, world.ancestor(world.history.count) != nil else { return }
    suspendControls()
    orbit = 0
    screen = .lineage
    generation = world.history.count
  }
  func lab() {
    guard !world.dead else { return }
    world.shore?.molting = false
    suspendControls()
    orbit = 0
    screen = .genes
    study = MutationStudy(world.player.dna, imprint: world.imprint)
  }
  func photo() {
    suspendControls()
    cancelCapture()
    exposure = nil
    photoGuides = true
    photoVitals = false
    resetPhoto()
    screen = .photo
  }
  func resetPhoto() {
    photoRig = PhotoRig()
    orbit = 0
    magnification = 1
  }
  func framePhoto(_ pose: PhotoPose) {
    photoRig = PhotoRig()
    let lens = pose.lens(heading: world.player.yaw)
    orbit = lens.orbit
    magnification = lens.zoom
  }
  func cancelCapture() {
    if capturing { shot.cancel() }
  }
  func capture() {
    #if GENESIS_REFERENCE && targetEnvironment(simulator)
      guard screen == .photo, plate == nil, let image = reference.view?.image,
        let data = image.jpegData(compressionQuality: 0.96), let token = shot.begin()
      else { return }
      defer { _ = shot.finish(token) }
      do { exposure = try photoVault.store(data, token: token) }
      catch { self.error = error.localizedDescription }
    #else
    guard screen == .photo, plate == nil, let view, let ticket = shot.begin() else { return }
    DispatchQueue.main.asyncAfter(deadline: .now() + 8) { [weak self] in
      guard let self, self.capturing, self.shot.finish(ticket) else { return }
      self.error = "Scatto non disponibile. Riprova."
    }
    view.snapshot(saveToHDR: false) { [weak self] image in
      Task { @MainActor in
        guard let self, self.screen == .photo, self.shot.finish(ticket) else { return }
        guard let bits = image?.jpegData(compressionQuality: 0.96) else {
          self.error = "Scatto non disponibile. Riprova."
          return
        }
        do {
          self.exposure = try self.photoVault.store(bits, token: ticket)
        } catch { self.error = error.localizedDescription }
      }
    }
    #endif
  }
  func specialize(_ trait: Trait) {
    guard screen == .genes, world.specialize(trait) else { return }
    mutation = trait.family
    screen = .molt
    synth.play(.molt, audio: audio, haptic: haptics)
    save()
  }
  func evolve(_ gene: Gene, fins: FinPath) {
    guard screen == .genes, world.evolve(gene, fins: fins) else { return }
    mutation = gene
    screen = .molt
    synth.play(.molt, audio: audio, haptic: haptics)
    save()
  }
  @objc func frame(_ display: CADisplayLink) {
    let dt = previous == 0 ? Float(1.0 / 60) : min(0.066, Float(display.timestamp - previous))
    previous = display.timestamp
    #if DEBUG && targetEnvironment(simulator)
      if check?.waiting(self, dt: dt) == true { cadence.interrupt(); return }
    #endif
    if display.timestamp >= nextPowerCheck {
      nextPowerCheck = display.timestamp + 2
      let info = ProcessInfo.processInfo
      let hot = info.thermalState == .critical || info.thermalState == .serious
      let reduced = profile.reduced(
        at: display.timestamp, hot: hot, lowPower: info.isLowPowerModeEnabled)
      if energySaving != reduced {
        cadence.interrupt()
        if reduced { trimHidden() }
        energySaving = reduced
        display.preferredFramesPerSecond = effectiveHigh ? 60 : 30
      }
    }
    cadence.sample(
      display.timestamp, high: effectiveHigh, active: screen == .swim || screen == .molt)
    guard screen != .pause && screen != .lost else { return }
    if screen == .photo && plate != nil { return }
    let stepTime = screen == .swim ? dt * world.combatScale : dt
    if screen == .swim {
      #if DEBUG && targetEnvironment(simulator)
        if check?.staticSwim != true { accumulator += stepTime }
      #else
        accumulator += stepTime
      #endif
      while accumulator >= 1 / 60 {
        #if DEBUG && targetEnvironment(simulator)
          check?.steer(self)
        #endif
        let wasAlive = !world.dead
        let previousFinish = world.homecoming
        let rooted = world.shore?.settled == true
        let pacts = world.trophies.count
        let colonies = world.shore?.clutch?.pools.count ?? 0
        let cues = world.step(input)
        if !cues.isEmpty {
          let scene = Hydrophone(world)
          for event in cues {
            synth.play(event, audio: audio, haptic: haptics, pan: scene.pan(for: event))
          }
        }
        if (wasAlive && world.dead) || (previousFinish == nil && world.homecoming != nil)
          || (!rooted && world.shore?.settled == true)
          || world.trophies.count > pacts
          || (wasAlive && world.trials?.completedAt == world.tick)
          || (world.shore?.clutch?.pools.count ?? 0) > colonies { save() }
        input.dash = false
        accumulator -= 1 / 60
        if world.shore?.clutch?.finish == world.tick {
          suspendControls()
          journalPage = .missions
          screen = .pause
          return
        }
      }
      if world.dead && world.player.remaining == 0 {
        suspendControls()
        screen = .lost
        if saved { save() }
      } else if world.tick >= nextSave {
        autosave()
      }
      if world.tick - lastRefresh >= 3 {
        lastRefresh = world.tick
        objectWillChange.send()
      }
    } else if screen == .molt {
      world.animals[0].remaining = max(0, world.player.remaining - dt)
      if world.player.remaining == 0 {
        world.animals[0].play(.idle, 0.1)
        world.shore?.molting = false
        screen = .swim
        input = Input()
        save()
      }
    }
    if screen == .swim || screen == .molt {
      synth.update(world, dt: dt, audio: audio, haptic: haptics, volume: scoreVolume)
    }
    #if GENESIS_REFERENCE && targetEnvironment(simulator)
      if reference.draw(illustration ?? world, self, dt: stepTime) {
        if screen == .menu && launch == .warming { launch = .ready }
      } else {
        error = "Immagine di riferimento non disponibile."
      }
    #else
    do {
      renderer?.aurora = store.glow && previewDye == nil
      renderer?.dye = previewDye ?? (store.glow ? nil : collection.equipped)
      if screen == .family {
        renderer?.familyDepth = familyDepth
        renderer?.eggIndex = eggIndex
        if let bounds = view?.bounds, bounds.height > 0 {
          renderer?.familyAspect = Float(bounds.width / bounds.height)
        }
      }
      if screen == .photo {
        renderer?.photoRig = photoRig
        if let bounds = view?.bounds, bounds.height > 0 {
          renderer?.photoAspect = Float(bounds.width / bounds.height)
        }
      }
      try renderer?.draw(
        illustration ?? world, mode: screen == .lineage ? .genes : screen, high: effectiveHigh, dt: stepTime, orbit: orbit,
        magnification: magnification, guidance: guidance
      )
      #if DEBUG && targetEnvironment(simulator)
        if let count = renderer?.frame {
          if count == 1 { LaunchTrace.report("First pose submitted") }
          if count == 2 || count == 10 || count == 30 { LaunchTrace.report("Pose \(count) submitted") }
        }
      #endif
      if screen == .menu, launch == .warming, let view {
        light.check(view, now: display.timestamp) { [weak self] lit in
          guard let self, self.screen == .menu, self.launch == .warming else { return }
          self.launch = lit ? .ready : .delayed
        }
      }
    } catch {
      #if DEBUG && targetEnvironment(simulator)
        LaunchTrace.fail("Frame: " + error.localizedDescription)
      #endif
      self.error = error.localizedDescription
      suspendControls()
      link?.invalidate()
    }
    #endif
  }
}

extension Game {
  func openFamily() {
    guard screen == .pause || (world.closedNest && (screen == .menu || screen == .lost)) else { return }
    suspendControls()
    screen = .family
    selectFamily(0)
  }

  func selectFamily(_ offset: Int) {
    guard screen == .family, let branch = world.familyBranch(offset) else { return }
    familyDepth = offset
    eggIndex = branch.chosen ?? branch.eggs.firstIndex(where: \.ripe) ?? 0
    orbit = 0
  }

  func dismissFamily() {
    guard screen == .family else { return }
    orbit = 0
    if world.dead {
      screen = .menu
    } else {
      screen = .pause
      // The pause panel has no frame loop. Restore the actual ocean behind it.
      do {
        try renderer?.draw(world, mode: .swim, high: effectiveHigh, dt: 0, orbit: 0, guidance: guidance)
      } catch {
        self.error = error.localizedDescription
      }
    }
  }

  func payForBrood() {
    guard screen == .family, familyDepth == 0, loadFailure == nil else { return }
    var next = world
    guard next.tendNest(), write(next, fresh: false) else { return }
    world = next
    eggIndex = max(0, (next.family?.eggs.count ?? 0) - 1)
    synth.play(.feed, audio: audio, haptic: haptics)
  }

  func hatchSelected() {
    guard screen == .family, familyDepth == 0, loadFailure == nil,
      let next = world.hatch(eggIndex), write(next, fresh: true)
    else { return }
    cadence = Cadence()
    world = next
    mutation = nil
    start(fresh: false)
    synth.play(.molt, audio: audio, haptic: haptics)
  }
}

struct OceanView: UIViewRepresentable {
  let game: Game
  func makeCoordinator() -> Game { game }
  func makeUIView(context: Context) -> ARView {
    let view = ARView(frame: .zero, cameraMode: .nonAR, automaticallyConfigureSession: false)
    game.attach(view)
    return view
  }
  static func dismantleUIView(_ uiView: ARView, coordinator: Game) { coordinator.detach(uiView) }
  func updateUIView(_ uiView: ARView, context: Context) {}
}

/// Persist both habitats with a single save before switching input contexts.
extension Game {
  func emerge() {
    guard screen == .swim, world.canEmerge else { return }
    var next = world
    if next.emerge() { cross(next, molt: false) }
  }

  func submerge() {
    guard screen == .swim, world.canSubmerge else { return }
    var next = world
    if next.submerge() { cross(next, molt: false) }
  }

  func adapt() {
    guard screen == .swim, world.canAdapt else { return }
    var next = world
    if next.adapt() { cross(next, molt: true) }
  }

  private func cross(_ next: World, molt: Bool) {
    guard loadFailure == nil, write(next, fresh: false) else { return }
    world = next
    nextSave = next.tick + 600
    input = Input()
    if molt {
      orbit = world.player.yaw
      screen = .molt
    }
    synth.play(molt ? .molt : .tide, audio: audio, haptic: haptics)
    objectWillChange.send()
  }
}
