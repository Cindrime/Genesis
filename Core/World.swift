import Foundation
enum Sound: Int, CaseIterable { case feed, dash, bite, hit, molt, danger, tide }
struct Input { var move = V.zero; var attack = false; var dash = false }
struct World: Codable {
    var seed: UInt64
    var animals: [Animal] = [Animal(.genesis,.zero)]
    var food: [V] = []
    var clock: Float = 0, tick = 0, mass = 0, kills = 0
    var player: Animal { animals[0] }
    var threats: Bool = false
    static let vents: [V] = [[8,5],[-10,-4],[0,-15],[13,-10],[-6,13]]
    var requiredKills: Int { player.dna.total >= 8 ? 5 : player.dna.total >= 4 ? 2 : 0 }
    var dead: Bool { player.hp <= 0 }
    init(seed: UInt64) {
        self.seed = seed
        for i in 0..<32 {
            let species = Species(rawValue:i%6+1)!
            animals.append(Animal(species,point(minimum:species.strength >= 2 ? 8 : 2)))
        }
        food = [[0,-1.3],[0,-2.7],[0,-4],[0,-5.2]]
        for _ in 0..<96 { food.append(point()) }
    }
    mutating func random() -> Float {
        seed = seed &* 6364136223846793005 &+ 1442695040888963407
        return Float(seed >> 40)/16777216
    }
    mutating func point(minimum: Float = 0) -> V {
        let t = random()*6.283185
        return V(cos(t),sin(t))*sqrt(minimum*minimum+random()*(441-minimum*minimum))
    }
    func current(_ p: V) -> V { V(sin(0.32*p.y+clock*0.23),cos(p.x*0.27))*0.43 }
    @discardableResult mutating func evolve(_ g: Gene) -> Bool {
        let cost = player.dna.price(g)
        guard kills >= requiredKills,!dead,player.dna[g] < 2,mass >= cost else { return false }
        mass -= cost
        animals[0].dna.ranks[g.rawValue] += 1
        animals[0].play(.molt,1.6)
        return true
    }
    mutating func hurt(_ i: Int,_ amount: Float,_ impulse: V) {
        guard animals[i].hp > 0 else { return }
        if i == 0 && impulse.length > 0 {
            guard player.immunity <= 0 else { return }
            animals[0].immunity = 1.1
        }
        let damage = amount*animals[i].dna.armor
        animals[i].hp = max(0,animals[i].hp-damage)
        animals[i].vel += impulse
        if animals[i].hp <= 0 { animals[i].play(.death,1) }
        else if impulse.length > 0 { animals[i].play(.hit,0.29) }
    }
    mutating func attack(_ i: Int) {
        let a = animals[i]
        guard a.hp > 0,a.cooldown <= 0 else { return }
        let volt = a.dna[.volt], cost = 3+volt*6
        if i == 0 {
            guard a.energy >= cost else { return }
            animals[0].energy -= cost
        }
        let reach = a.size+0.45+a.dna[.tendril]*0.68+volt*0.81
        for j in animals.indices where i != j && animals[j].hp > 0 {
            let b = animals[j], d = b.pos-a.pos
            guard d.length < reach+b.size*0.65 else { continue }
            if i != 0 && j == 0 && a.rank < b.rank { continue }
            if i != 0 && (a.rank < 2 || (j != 0 && a.rank <= b.rank)) { continue }
            animals[i].cooldown = i == 0 ? 0.47 : 1.4
            animals[i].play(.bite,0.34)
            let power = i == 0 ? a.dna.power : Float(3+a.rank*2)
            hurt(j,power+volt*5,d.unit*(a.dna[.tendril] > 0 ? -3 : 3))
            if animals[j].hp <= 0 {
                if i == 0 { mass += 2+b.rank; kills += 1 }
                animals[i].energy = min(100,animals[i].energy+9)
            }
            if b.dna[.thorn] > 0 && d.length < a.size+b.size+0.5 {
                hurt(i,6*b.dna[.thorn],-d.unit*2)
                if animals[i].hp <= 0 { return }
            }
            if volt == 0 { return }
        }
        if i == 0 {
            animals[i].play(.bite,0.34)
            animals[i].cooldown = 0.47
        }
    }
    mutating func step(_ input: Input, dt: Float = 1/60) -> [Sound] {
        if dead { animals[0].remaining = max(0,player.remaining-dt); return [] }
        var events = [Sound]()
        tick += 1
        clock += dt
        let before = player
        if tick%480 == 0 { events.append(.tide) }
        animals[0].intent = input.move.limited(1)
        let cost = 14+before.dna[.fin]*3
        if input.dash && before.rest <= 0 && before.energy >= cost {
            animals[0].energy -= cost
            animals[0].boost = 0.34
            animals[0].rest = 1.2
            animals[0].play(.dash,0.36)
            events.append(.dash)
        }
        let regen = 0.54+before.dna[.repair]*1.65
        let healing = before.hp < 100 && before.energy > 22
        let drain = 0.62+before.vel.length*0.32+before.dna[.antenna]*0.27
        animals[0].energy = max(0,player.energy-dt*(drain+(healing ? regen : 0)))
        if healing { animals[0].hp = min(100,before.hp+dt*regen) }
        if player.energy == 0 { hurt(0,dt*3,.zero) }
        if input.attack && player.cooldown <= 0 && !dead {
            attack(0)
            if player.cooldown > 0 { events.append(.bite) }
        }
        var nearby = false
        for i in animals.indices {
            if animals[i].hp <= 0 {
                if i != 0 {
                    animals[i].remaining = max(0,animals[i].remaining-dt)
                    if animals[i].remaining <= 0 {
                        let spot = point(minimum:13)
                        if (spot-player.pos).length > 7 { animals[i] = Animal(animals[i].kind,spot) }
                    }
                }
                continue
            }
            if i > 0 && (tick+i)%12 == 0 { think(i) }
            let flow = current(animals[i].pos)
            animals[i].advance(dt,flow)
            let a = animals[i]
            if i > 0 && a.rank >= 2 && (a.pos-player.pos).length < 5 { nearby = true }
            if i > 0 && a.rank >= 2 && a.action != .escape && (tick+i)%6 == 0 { attack(i) }
            if Self.vents.contains(where:{ ($0-a.pos).length < 1.48 }) {
                hurt(i,dt*12,.zero)
                if i == 0 { nearby = true }
            }
            guard animals[i].hp > 0 else { continue }
            if (i == 0 || (tick+i)%9 == 0),
               let f = food.firstIndex(where:{ ($0-a.pos).length < a.size*0.78+0.26 }) {
                let spot = point()
                food[f] = spot
                animals[i].energy = min(100,animals[i].energy+18)
                animals[i].play(.feed,0.31)
                if i == 0 { mass += 1; events.append(.feed) }
                else { animals[i].hp = min(Float(10+a.kind.strength*11),animals[i].hp+3) }
            }
            for j in 0..<i where animals[j].hp > 0 {
                let delta = a.pos-animals[j].pos
                let overlap = (a.size+animals[j].size)*0.69-delta.length
                if overlap > 0 {
                    let force = delta.unit*overlap*dt*28
                    animals[j].vel -= force
                    animals[i].vel += force
                }
            }
        }
        if nearby && !threats { events.append(.danger) }
        threats = nearby
        if player.hp < before.hp && (before.hp-player.hp > 1 || tick%45 == 0) { events.append(.hit) }
        return events
    }
}
