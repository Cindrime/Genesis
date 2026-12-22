import Foundation

/// A read-only interaction graph generated with the game's own tap and settle.
/// No StoreKit account, live transaction or persistent game data.
@main enum Preview {
  struct Node: Encodable {
    let board: Int
    let step: Int
    let result: String
    let next: [Int]
  }

  struct Dose: Encodable {
    let name: String
    let basic, improved: Int
    let effects: String

    init(_ type: Culture) {
      name = type.name
      var values: [Int] = []
      for owned in [Set<Culture>(), [type]] {
        var life = World(seed: 2026)
        var attempt = Incubator(.echo, type, seed: 33)
        attempt.begin()
        for i in attempt.sequence { attempt.tap(i) }
        guard let gain = attempt.settle(&life, owned: owned), gain == life.mass else {
          fatalError("Missing grant")
        }
        values.append(gain)
      }
      basic = values[0]
      improved = values[1]
      effects = type.extra
    }
  }

  struct Deck: Encodable {
    var doses = Culture.allCases.map(Dose.init)
    var starts: [Int] = []
    var codes: [[Int]] = []
    var echoes: [Int] = []
    var nodes: [Node] = []
    private var indices: [String: Int] = [:]
    enum CodingKeys: String, CodingKey { case doses, starts, codes, echoes, nodes }

    mutating func add(_ puzzle: Incubator) -> Int {
      let echo = puzzle.mode == .echo
      let code = echo ? String(describing: puzzle.sequence) : String(puzzle.cells)
      let key = "\(code)/\(puzzle.progress)/\(puzzle.phase)"
      if let old = indices[key] { return old }
      var next: [Int] = []
      if puzzle.phase == .play {
        for i in 0..<(echo ? 4 : 6) {
          var child = puzzle
          child.tap(i)
          next.append(add(child))
        }
      }
      let index = nodes.count
      nodes.append(Node(board: puzzle.cells, step: puzzle.progress,
                        result: String(describing: puzzle.phase), next: next))
      indices[key] = index
      return index
    }

    mutating func generate() {
      var boards = Set<Int>()
      for seed in 0..<512 {
        let p = Incubator(.current, .amber, seed: UInt64(seed))
        if boards.insert(p.cells).inserted {
          let start = add(p)
          starts.append(start)
        }
        if codes.count < 64 {
          var e = Incubator(.echo, .amber, seed: UInt64(seed))
          e.begin()
          codes.append(e.sequence)
          let start = add(e)
          echoes.append(start)
        }
      }
      precondition(starts.count > 10 && !nodes.isEmpty)
    }
  }
  static func main() throws {
    var deck = Deck()
    deck.generate()
    let encoder = JSONEncoder()
    encoder.outputFormatting = .sortedKeys
    let data = try encoder.encode(deck)
    let template = try String(contentsOfFile: "Tools/Vivaio/trials.html", encoding: .utf8)
    print(template.replacingOccurrences(of: "__SWIFT_GRAPH__", with: String(decoding: data, as: UTF8.self)))
  }
}
