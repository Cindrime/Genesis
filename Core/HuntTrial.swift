#if DEBUG
  // Shared by XCTest and the simulator. No stage hard-codes an injury or
  // a held target. The same attack, dash, timing and save paths as play run here.
  enum HuntTrial: String, CaseIterable {
    case huntAim, huntRelease, huntClasp, huntCoil, huntCaught, huntSlip, huntPerfect
    case huntShell, huntEye, huntJaw, huntBank, huntFin, huntRebuilt
    case huntVenom, huntFever, huntCure
    enum Failure: Error { case setup, archive }

    var portrait: Bool {
      switch self {
      case .huntShell, .huntEye, .huntJaw, .huntBank, .huntFin, .huntRebuilt, .huntClasp:
        return true
      default: return false
      }
    }

    static var dodge: Input { Input(move: [1, 0], dash: true) }

    func scene() throws -> World {
      var w = World(seed: 114)
      w.tick = 605
      w.clock = Float(w.tick) / 60
      w.food = []
      w.animals = [w.player]
      w.mass = 100
      let kit: [Gene]
      switch self {
      case .huntAim, .huntRelease, .huntClasp: kit = [.tendril, .fin]
      case .huntShell, .huntEye, .huntJaw, .huntBank, .huntFin, .huntRebuilt:
        kit = [.fin, .shell, .volt, .repair]
      default: kit = [.fin]
      }
      for gene in kit {
        guard w.evolve(gene) else { throw Failure.setup }
      }
      w.animals[0].play(.idle, 0.1)
      w.mass = 3
      switch self {
      case .huntAim, .huntRelease:
        w.animals += [Animal(.dart, [2.85, 0]), Animal(.grazer, [1.75, -1.65])]
        var events = [Sound]()
        for _ in 0..<50 { w.prepareCombat(Input(move: [1, 0], charge: true), 1 / 60, &events) }
        w.animals[0].yaw = -.pi / 2
        w.animals[0].intent = .zero
        if self == .huntRelease {
          guard w.step(Input()).contains(.bite) else { throw Failure.setup }
          for _ in 0..<7 { _ = w.step(Input()) }
        }
      case .huntClasp:
        w.animals.append(Animal(.warden, [0.2, -2.04]))
        w.animals[1].yaw = .pi
        w.attack(0)
        for _ in 0..<7 { _ = w.step(Input()) }
      case .huntCoil, .huntCaught, .huntSlip:
        w.animals.append(Animal(.stalker, [-3.96, 0]))
        w.think(1)
        w.predate(1, dt: 1 / 60)
        guard w.springing == 1 else { throw Failure.setup }
        for _ in 0..<(self == .huntCoil ? 22 : 64) { _ = w.step(Input()) }
        if self == .huntSlip { _ = w.step(Self.dodge) }
      case .huntPerfect:
        w.animals.append(Animal(.frenzy, [0, -2.55]))
        w.animals[1].yaw = .pi
        w.predate(1, dt: 1 / 60)
        for _ in 0..<26 { _ = w.step(Input()) }
        guard w.incoming == 1 else { throw Failure.setup }
      case .huntShell, .huntEye, .huntJaw, .huntBank, .huntFin, .huntRebuilt:
        let contact: V
        switch self {
        case .huntEye: contact = [-0.8, -0.6]
        case .huntJaw: contact = [0.15, -1]
        case .huntBank: contact = [-0.8, 0.6]
        case .huntFin: contact = [1, 0.3]
        default: contact = [-1, 0]
        }
        w.hurt(0, 35, -contact.unit * 3, contact: contact)
        if self == .huntRebuilt {
          for _ in 0..<540 { w.recover(0, 1 / 60) }
        }
        w.animals[0].play(.idle, 0.1)
      case .huntVenom, .huntFever, .huntCure:
        w.animals.append(Animal(self == .huntVenom ? .warden : .siphon, [-1.4, 0]))
        w.animals.append(Animal(.grazer, [0.82, -0.77]))
        w.attack(1)
        w.shareFever()
        w.food = [[2.3, 0.5]]
        if self == .huntCure {
          w.food = [w.player.pos]
          guard w.step(Input()).contains(.feed) else { throw Failure.setup }
        }
      }
      guard let run = try Archive.restore(Archive.pack(w)) else { throw Failure.archive }
      return run
    }
  }
#endif
