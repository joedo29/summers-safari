import AVFoundation
import UIKit

/// Speech, animal sounds, the finishing tune and little taps you can feel.
@MainActor
final class Voice: NSObject, ObservableObject, AVSpeechSynthesizerDelegate {
    @Published private(set) var talking = false
    private let synth = AVSpeechSynthesizer()
    private var current: AVSpeechUtterance?
    private var player: AVAudioPlayer?

    private static let voice: AVSpeechSynthesisVoice? = {
        let novelty = AVSpeechSynthesisVoice.speechVoices().filter { $0.language == "en-US" && !$0.voiceTraits.contains(.isNoveltyVoice) }
        let best = novelty.max { $0.quality.rawValue < $1.quality.rawValue }
        if let best, best.quality != .default { return best }
        return novelty.first { $0.name == "Samantha" } ?? AVSpeechSynthesisVoice(language: "en-US")
    }()

    override init() {
        super.init()
        synth.delegate = self
        // Plays even when the phone's silent switch is on.
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
        try? AVAudioSession.sharedInstance().setActive(true)
    }

    /// Speaks a line and returns when it is finished, or at once if the page is left.
    func say(_ text: String) async {
        guard !Task.isCancelled else { return }
        synth.stopSpeaking(at: .immediate)
        let line = AVSpeechUtterance(string: text.replacingOccurrences(of: "ROAR", with: "roar"))
        line.voice = Self.voice
        line.rate = 0.42
        line.pitchMultiplier = 1.12
        current = line
        talking = true
        synth.speak(line)
        // A device voice can stall, so never wait much longer than the line should take.
        let limit = Date().addingTimeInterval(4 + Double(text.split(separator: " ").count) * 0.8)
        while current === line, !Task.isCancelled, Date() < limit { try? await Task.sleep(for: .milliseconds(50)) }
        if current === line { hush() }
    }

    func hush() {
        current = nil
        talking = false
        synth.stopSpeaking(at: .immediate)
    }

    func stopAll() { hush(); player?.stop() }

    nonisolated func speechSynthesizer(_ s: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        let id = ObjectIdentifier(utterance)
        Task { @MainActor in
            if let c = self.current, ObjectIdentifier(c) == id { self.current = nil; self.talking = false }
        }
    }

    @discardableResult
    func play(_ name: String) -> TimeInterval {
        guard let url = Bundle.main.url(forResource: name, withExtension: "mp3", subdirectory: "sounds") else { return 0 }
        player = try? AVAudioPlayer(contentsOf: url)
        player?.play()
        return player?.duration ?? 0
    }

    func tune() {
        player = try? AVAudioPlayer(data: Self.tuneData)
        player?.volume = 0.5
        player?.play()
    }

    func tap(_ style: UIImpactFeedbackGenerator.FeedbackStyle = .medium) { UIImpactFeedbackGenerator(style: style).impactOccurred() }

    /// A short original music-box tune, made here so there is no file to license.
    private static let tuneData: Data = {
        let rate = 22_050.0
        let notes: [(Double, Double)] = [(523.25, 0), (659.25, 0.18), (783.99, 0.36), (1046.5, 0.54), (783.99, 0.8), (1046.5, 0.98), (1318.5, 1.2)]
        var samples = [Double](repeating: 0, count: Int(rate * 2.4))
        for (f, at) in notes {
            for i in Int(at * rate)..<samples.count {
                let t = Double(i) / rate - at
                samples[i] += (sin(2 * .pi * f * t) + 0.3 * sin(4 * .pi * f * t)) * exp(-4 * t) * min(1, t * 200) * 0.25
            }
        }
        var d = Data()
        func put<T: FixedWidthInteger>(_ v: T) { withUnsafeBytes(of: v.littleEndian) { d.append(contentsOf: $0) } }
        let bytes = UInt32(samples.count * 2)
        d.append(contentsOf: "RIFF".utf8); put(36 + bytes); d.append(contentsOf: "WAVEfmt ".utf8)
        put(UInt32(16)); put(UInt16(1)); put(UInt16(1)); put(UInt32(rate)); put(UInt32(rate) * 2); put(UInt16(2)); put(UInt16(16))
        d.append(contentsOf: "data".utf8); put(bytes)
        for s in samples { put(Int16(max(-1, min(1, s)) * 32_000)) }
        return d
    }()
}
