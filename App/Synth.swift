import AVFoundation
import UIKit

@MainActor
final class Synth {
    private let engine = AVAudioEngine()
    private var voices = [AVAudioPlayerNode]()
    private var samples = [AVAudioPCMBuffer]()
    private let feedback = UIImpactFeedbackGenerator(style:.medium)
    init() {
        guard let format = AVAudioFormat(standardFormatWithSampleRate:44100,channels:1) else { return }
        for sound in Sound.allCases {
            let voice = AVAudioPlayerNode()
            engine.attach(voice)
            engine.connect(voice,to:engine.mainMixerNode,format:format)
            let i = sound.rawValue
            let duration: Double = [0.24,0.44,0.22,0.36,1.58,0.9,2.7][i]
            let f: Double = [530,135,190,88,215,132,76][i]
            let sweep: Double = [1.4,-0.6,-0.75,-0.49,2.1,0.28,0.13][i]
            let n = AVAudioFrameCount(duration*44100)
            guard let buffer = AVAudioPCMBuffer(pcmFormat:format,frameCapacity:n),
                  let data = buffer.floatChannelData?[0] else { return }
            buffer.frameLength = n
            var phase = 0.0
            for k in 0..<Int(n) {
                let t = Double(k)/Double(n)
                phase += 2*Double.pi*f*(1+sweep*t)/44100
                let envelope = sin(t*Double.pi)*(1-t)
                var sample = sin(phase+0.38*sin(phase*1.52))+0.32*sin(phase*2.01)
                if sound == .hit || sound == .dash || sound == .bite { sample += Double.random(in:-0.32...0.32) }
                if sound == .molt { sample += sin(phase*1.5)*0.45+sin(phase*1.25)*0.5 }
                data[k] = Float(sample*envelope*0.23)
            }
            samples.append(buffer)
            voices.append(voice)
        }
    }
    func play(_ s: Sound,audio: Bool,haptic: Bool) {
        if haptic && [.hit,.bite,.molt,.feed].contains(s) {
            feedback.impactOccurred(intensity:s == .feed ? 0.32 : 0.86)
        }
        guard audio,voices.indices.contains(s.rawValue) else { return }
        if !engine.isRunning { try? engine.start() }
        guard engine.isRunning else { return }
        let voice = voices[s.rawValue]
        voice.scheduleBuffer(samples[s.rawValue],at:nil,options:.interrupts)
        voice.play()
    }
    func stop() { engine.pause() }
}
