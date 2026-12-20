import XCTest
@testable import GenesisCore
final class Interactions: XCTestCase {
    func arena(_ genes: [Gene]) -> World {
        var world = World(seed:9)
        world.animals = [world.player]
        world.food = []
        for g in genes { world.animals[0].dna.ranks[g.rawValue] += 1 }
        return world
    }
    func testEscapeAndCamouflage() {
        var w = arena([.veil,.veil])
        w.animals.append(Animal(.stalker,[4,0]))
        w.think(1)
        XCTAssertLessThan(w.animals[1].intent.length,0.9)
        w.animals[0].dna = DNA()
        w.think(1)
        XCTAssertEqual(w.animals[1].intent,[-1,0])
        w.animals.append(Animal(.grazer,[0,1]))
        w.think(2)
        XCTAssertEqual(w.animals[2].action,.escape)
        XCTAssertGreaterThan(w.animals[2].intent.y,0)
    }
    func testShockAndPull() {
        var w = arena([.volt,.tendril])
        w.animals += [Animal(.warden,[2,0]),Animal(.stalker,[-2,0])]
        w.attack(0)
        XCTAssertLessThan(w.animals[1].hp,43)
        XCTAssertLessThan(w.animals[2].hp,32)
        XCTAssertLessThan(w.animals[1].vel.x,0)
        XCTAssertEqual(w.player.energy,91)
        w.attack(0)
        XCTAssertEqual(w.player.energy,91)
    }
    func testThornsShellAndMetabolism() {
        var w = arena([.thorn,.shell,.repair])
        w.animals.append(Animal(.stalker,[1,0]))
        w.attack(1)
        XCTAssertEqual(w.animals[1].hp,26)
        XCTAssertGreaterThan(w.player.hp,93)
        let hit = w.player.hp
        w.animals.removeLast()
        for _ in 0..<60 { _ = w.step(Input()) }
        XCTAssertGreaterThan(w.player.hp,hit+2)
        XCTAssertLessThan(w.player.energy,98)
    }
    func testBurstCostsAndSenses() {
        var a = arena([.fin,.antenna]), b = arena([])
        let cmd = Input(move:[0,-1],dash:true)
        for _ in 0..<15 { _ = a.step(cmd); _ = b.step(cmd) }
        XCTAssertLessThan(a.player.pos.y,b.player.pos.y)
        XCTAssertLessThan(a.player.energy,b.player.energy)
        XCTAssertGreaterThan(a.player.dna.sight,b.player.dna.sight)
    }
    func testAttachmentGrowthAndNormals() {
        var m = Anatomy(parts:Morph.larva(fins:1),detailed:false)
        m.budding.insert(4)
        m.pose(0,.molt,0,0)
        let start = m.vertices.last!.p
        m.pose(0,.molt,1,0)
        let delta = m.vertices.last!.p-start
        XCTAssertGreaterThan(abs(delta.z),0.7)
        for i in stride(from:0,to:m.indices.count,by:3) {
            let a = m.vertices[Int(m.indices[i])].p
            let b = m.vertices[Int(m.indices[i+1])].p
            let c = m.vertices[Int(m.indices[i+2])].p
            XCTAssertTrue(a != b && b != c && c != a)
        }
        XCTAssertTrue(m.vertices.allSatisfy { abs($0.n.x*$0.n.x+$0.n.y*$0.n.y+$0.n.z*$0.n.z-1) < 0.001 })
    }
}
