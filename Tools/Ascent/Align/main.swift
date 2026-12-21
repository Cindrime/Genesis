import Foundation

// CADisplayLink can drain more than one 60 Hz simulation step before a checkpoint.
// Advance only the earlier capture with the exact simulator input and no free resources.
let args = CommandLine.arguments
precondition(args.count == 3)
let input = try Data(contentsOf: URL(fileURLWithPath: args[1]))
guard var world = Archive.restore(input), let tick = Int(args[2]),
      world.tick >= 6754, world.tick <= tick, tick <= 6758 else { fatalError("Invalid capture") }
while world.tick < tick {
  _ = world.step(Input(move: world.seedGuide?.bearing ?? .zero, dive: -1))
}
FileHandle.standardOutput.write(try Archive.pack(world))
