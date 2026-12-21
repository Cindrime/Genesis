import Foundation

// PCM excerpts of the generated warning voices, before mixer gain and hardware routing.
func samples(_ sound: Sound, _ name: String) throws {
  let track = sound.render()
  var wav = Data()
  func tag(_ text: String) { wav.append(contentsOf: text.utf8) }
  func put<T: FixedWidthInteger>(_ x: T) {
    withUnsafeBytes(of: x.littleEndian) { wav.append(contentsOf: $0) }
  }
  let bytes = UInt32(track.count * 2)
  tag("RIFF")
  put(bytes + 36)
  tag("WAVEfmt ")
  put(UInt32(16))
  put(UInt16(1))
  put(UInt16(1))
  put(UInt32(44100))
  put(UInt32(88200))
  put(UInt16(2))
  put(UInt16(16))
  tag("data")
  put(bytes)
  for sample in track {
    precondition(sample.isFinite && abs(sample) <= 1)
    put(Int16((sample * 32767).rounded()))
  }
  try wav.write(to: URL(fileURLWithPath: CommandLine.arguments[1]).appendingPathComponent(name))
}

try samples(.ancientWarning, "Ancient.wav")
try samples(.lungeWarning, "Lunge.wav")
