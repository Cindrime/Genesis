import Foundation
for cue in Sound.allCases {
  let track = cue.render() + [Float](repeating: 0, count: 11025)
  track.withUnsafeBytes { FileHandle.standardOutput.write(Data($0)) }
}
