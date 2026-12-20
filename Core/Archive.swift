import Foundation
struct Archive: Codable {
    let version: Int
    let world: World
    static func pack(_ world: World) throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = .sortedKeys
        return try encoder.encode(Archive(version:1,world:world))
    }
    static func restore(_ data: Data) -> World? {
        guard let a = try? JSONDecoder().decode(Self.self,from:data),
              a.version == 1, a.world.animals.first?.kind == .genesis,
              a.world.animals.allSatisfy({ $0.dna.ranks.count == 8 && $0.dna.ranks.allSatisfy { (0...2).contains($0) } && $0.duration > 0 }) else { return nil }
        return a.world
    }
}
