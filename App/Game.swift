import SwiftUI
import RealityKit
import Combine

enum Screen { case menu, swim, pause, genes, molt, lost }

@MainActor final class Game: NSObject, ObservableObject {
    var world = World(seed:2026)
    @Published var screen = Screen.menu
    @Published var error: String?
    @Published var saved = false
    @Published var high = !UserDefaults.standard.bool(forKey:"eco") {
        didSet { UserDefaults.standard.set(!high,forKey:"eco"); link?.preferredFramesPerSecond = high ? 60 : 30 }
    }
    @Published var audio = !UserDefaults.standard.bool(forKey:"mute") {
        didSet { UserDefaults.standard.set(!audio,forKey:"mute"); if !audio { synth.stop() } }
    }
    @Published var haptics = !UserDefaults.standard.bool(forKey:"quiet") {
        didSet { UserDefaults.standard.set(!haptics,forKey:"quiet") }
    }
    var input = Input()
    var orbit: Float = 0
    private let synth = Synth()
    private var renderer: OceanRenderer?
    private var link: CADisplayLink?
    private var previous: CFTimeInterval = 0
    private var accumulator: Float = 0
    private var nextSave = 600
    private let file = URL.documentsDirectory.appending(path:"ocean-v1.json")
    override init() {
        super.init()
        if let data = try? Data(contentsOf:file),let run = Archive.restore(data),!run.dead {
            saved = true
            world = run
        }
    }
    func attach(_ view: ARView) {
        do { renderer = try OceanRenderer(view) }
        catch { DispatchQueue.main.async { self.error = error.localizedDescription }; return }
        link?.invalidate()
        let display = CADisplayLink(target:self,selector:#selector(frame(_:)))
        display.preferredFramesPerSecond = high ? 60 : 30
        display.add(to:.main,forMode:.common)
        link = display
    }
    func save() {
        do {
            try Archive.pack(world).write(to:file,options:.atomic)
            saved = !world.dead
            nextSave = world.tick+600
        } catch { self.error = error.localizedDescription }
    }
    func start(fresh: Bool) {
        if fresh { world = World(seed:UInt64.random(in:1...UInt64.max)); save() }
        screen = .swim
        input = Input()
        nextSave = world.tick+600
    }
    func pause() {
        if screen == .swim || screen == .genes || screen == .molt {
            input = Input()
            screen = world.dead ? .lost : .pause
            save()
        }
        synth.stop()
    }
    func evolve(_ gene: Gene) {
        guard world.evolve(gene) else { return }
        screen = .molt
        orbit = 0
        synth.play(.molt,audio:audio,haptic:haptics)
        save()
    }
    @objc func frame(_ display: CADisplayLink) {
        let dt = min(0.066,Float(display.timestamp-previous))
        previous = display.timestamp
        guard screen != .pause && screen != .lost else { return }
        if screen == .swim {
            accumulator += dt
            while accumulator >= 1/60 {
                for event in world.step(input) { synth.play(event,audio:audio,haptic:haptics) }
                input.dash = false
                accumulator -= 1/60
            }
            if world.dead && world.player.remaining == 0 { screen = .lost; save() }
            else if world.tick >= nextSave { save() }
            if world.tick%3 == 0 { objectWillChange.send() }
        } else if screen == .molt {
            world.animals[0].remaining = max(0,world.player.remaining-dt)
            orbit = world.player.progress*2*Float.pi
            if world.player.remaining == 0 { screen = .swim; input = Input() }
        }
        do { try renderer?.draw(world,mode:screen,high:high,dt:dt,orbit:orbit) }
        catch { self.error = error.localizedDescription; link?.invalidate() }
    }
}

struct OceanView: UIViewRepresentable {
    let game: Game
    func makeUIView(context: Context) -> ARView {
        let view = ARView(frame:.zero,cameraMode:.nonAR,automaticallyConfigureSession:false)
        game.attach(view)
        return view
    }
    func updateUIView(_ uiView: ARView,context: Context) {}
}
