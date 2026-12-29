#if DEBUG && targetEnvironment(simulator)
  import Foundation

  /// Each version owns deterministic scene setups and runtime assertions.
  /// Only the simulator build may run them. The screenshots come from simctl.
  @MainActor protocol ChapterCheck {
    static var stages: [String] { get }
    static func prepare(_ stage: String, _ game: Game) throws
    static func verify(_ stage: String, _ game: Game) throws -> String
    static func settled(_ stage: String, _ game: Game, _ elapsed: Float) -> Bool
    static func frozen(_ stage: String) -> Bool
  }
  extension ChapterCheck {
    static func settled(_ stage: String, _ game: Game, _ elapsed: Float) -> Bool {
      elapsed >= 1.1
    }
    static func frozen(_ stage: String) -> Bool { true }
  }

  @MainActor enum Chapters {
    static func selected() -> (any ChapterCheck.Type)? {
      let args = ProcessInfo.processInfo.arguments
      if args.contains("--chapter-17") { return CovenantCheck.self }
      if args.contains("--chapter-18") { return ProvinceCheck.self }
      if args.contains("--chapter-11") { return TissueCheck.self }
      if args.contains("--chapter-12") { return OceanCheck.self }
      if args.contains("--chapter-13") { return GeneTreeCheck.self }
      if args.contains("--chapter-14") { return HuntCheck.self }
      if args.contains("--chapter-15") { return FoodWebCheck.self }
      if args.contains("--chapter-16") { return BroodCheck.self }
      if args.contains("--chapter-19") { return CinemaCheck.self }
      if args.contains("--chapter-20") { return AwakeningCheck.self }
      if args.contains("--chapter-21") { return ExodusCheck.self }
      return nil
    }
  }
#endif
