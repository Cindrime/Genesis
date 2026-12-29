import Foundation

/// Local goals have no StoreKit identifier. A pigment choice only changes the
/// player's base colour and never enters combat, reproduction or replays.
enum Dye: Int, CaseIterable, Codable {
  case sunrise, orchid, comet

  var name: String { ["Alba", "Orchidea", "Cometa"][rawValue] }
  var goal: String {
    [
      "Fonda entrambe le colonie", "Completa le 8 prove in una vita",
      "Stringi tutti e 4 i patti in una vita",
    ][rawValue]
  }
  var color: V3 {
    switch self {
    case .sunrise: return [1, 0.39, 0.09]
    case .orchid: return [0.95, 0.16, 0.65]
    case .comet: return [0.25, 0.38, 1]
    }
  }
}

struct CollectionBook: Codable, Equatable {
  private(set) var colors: [Dye] = []
  private(set) var equipped: Dye?
  private(set) var bestTime: Int?

  init() {}

  init(data: Data?) {
    self.init()
    guard let data, let book = try? JSONDecoder().decode(Self.self, from: data),
      Set(book.colors).count == book.colors.count,
      book.equipped.map({ book.colors.contains($0) }) ?? true,
      book.bestTime.map({ $0 >= 0 }) ?? true,
      book.colors.contains(.sunrise) == (book.bestTime != nil)
    else { return }
    self = book
  }

  mutating func wear(_ dye: Dye?) {
    if let dye, !colors.contains(dye) { return }
    equipped = dye
  }

  mutating func observe(_ world: World) {
    if let finish = (world.shore ?? world.dormantShore)?.brood.finish {
      let seconds = max(0, finish - (world.family?.past.last?.endTick ?? 0)) / 60
      bestTime = min(bestTime ?? seconds, seconds)
      if !colors.contains(.sunrise) { colors.append(.sunrise) }
    }
    if world.trials?.total == Gene.allCases.count && !colors.contains(.orchid) {
      colors.append(.orchid)
    }
    if world.trophies.count == Titan.allCases.count && !colors.contains(.comet) {
      colors.append(.comet)
    }
  }
}
