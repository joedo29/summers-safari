import AVFoundation
import CryptoKit
import os
import UIKit

/// Speech, animal sounds, the finishing tune and little taps you can feel.
@MainActor
final class Voice: NSObject, ObservableObject, AVSpeechSynthesizerDelegate {
    @Published private(set) var talking = false
    private(set) var saying: String?
    private let synth = AVSpeechSynthesizer()
    private var current: AVSpeechUtterance?
    private var player: AVAudioPlayer?
    private var recording: AVAudioPlayer?

    /// The parent's learned voice, if they chose it on the grown-ups' screen.
    private static func learned() -> AVSpeechSynthesisVoice? {
        guard let id = UserDefaults.standard.string(forKey: voiceKey), !id.isEmpty else { return nil }
        return personalVoices().first { $0.identifier == id }
    }

    /// Pip's own voice: one sound file per line, named after the words.
    nonisolated static func pip(_ text: String) -> URL? {
        let name = SHA256.hash(data: Data(text.utf8)).prefix(8).map { String(format: "%02x", $0) }.joined()
        return Bundle.main.url(forResource: name, withExtension: "m4a", subdirectory: "PipVoice")
    }
    nonisolated static let hello = "Hello! It's so good to see you. Let's go on a safari together!"
    /// Shows a new family that the words can be heard again.
    nonisolated static let hint = "Tap here to hear me again!"
    static let voiceKey = "personalVoice"

    /// Voices the phone has learned from its owner. Empty until they allow this app to use them.
    static func personalVoices() -> [AVSpeechSynthesisVoice] {
        guard AVSpeechSynthesizer.personalVoiceAuthorizationStatus == .authorized else { return [] }
        return AVSpeechSynthesisVoice.speechVoices().filter { $0.voiceTraits.contains(.isPersonalVoice) }
    }

    private static let standard: AVSpeechSynthesisVoice? = {
        let voices = AVSpeechSynthesisVoice.speechVoices().filter { $0.language == "en-US" && $0.voiceTraits.isEmpty }
        let best = voices.max { $0.quality.rawValue < $1.quality.rawValue }
        if let best, best.quality != .default { return best }
        return voices.first { $0.name == "Samantha" } ?? AVSpeechSynthesisVoice(language: "en-US")
    }()

    override init() {
        super.init()
        synth.delegate = self
        Self.useSpeaker()
    }

    /// Plays even when the phone's silent switch is on.
    static func useSpeaker() {
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
        try? AVAudioSession.sharedInstance().setActive(true)
    }

    /// Speaks a line and returns when it is finished, or at once if the page is left.
    func say(_ text: String) async {
        guard !Task.isCancelled else { return }
        hush()
        saying = text
        // A parent's own recording of this line comes first, then their learned voice, then Pip.
        let mine = Self.learned()
        if let file = Recordings.file(for: text) ?? (mine == nil ? Self.pip(text) : nil), let take = try? AVAudioPlayer(contentsOf: file) {
            recording = take
            talking = true
            take.play()
            while recording === take, take.isPlaying, !Task.isCancelled { try? await Task.sleep(for: .milliseconds(50)) }
            if recording === take { hush() }
            return
        }
        #if DEBUG
        if mine == nil { Logger(subsystem: "SummersSafari", category: "voice").error("NO VOICE FOR: \(text, privacy: .public)") }
        #endif
        let line = AVSpeechUtterance(string: text.replacingOccurrences(of: "ROAR", with: "roar"))
        line.voice = mine ?? Self.standard
        line.rate = mine == nil ? 0.42 : 0.45
        line.pitchMultiplier = mine == nil ? 1.12 : 1
        current = line
        talking = true
        synth.speak(line)
        // A device voice can stall, so never wait much longer than the line should take.
        let limit = Date().addingTimeInterval(4 + Double(text.split(separator: " ").count) * 0.8)
        while current === line, !Task.isCancelled, Date() < limit { try? await Task.sleep(for: .milliseconds(50)) }
        if current === line { hush() }
    }

    /// For a tap on the words. Many quick taps don't keep starting the line over.
    func again(_ text: String) {
        guard saying != text else { return }
        stopAll()
        Task { await say(text) }
    }

    func hush() {
        saying = nil
        current = nil
        recording?.stop()
        recording = nil
        talking = false
        synth.stopSpeaking(at: .immediate)
    }

    func stopAll() { hush(); player?.stop() }

    nonisolated func speechSynthesizer(_ s: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        let id = ObjectIdentifier(utterance)
        Task { @MainActor in
            if let c = self.current, ObjectIdentifier(c) == id { self.current = nil; self.saying = nil; self.talking = false }
        }
    }

    @discardableResult
    func play(_ name: String) -> TimeInterval {
        guard let url = Bundle.main.url(forResource: name, withExtension: "mp3", subdirectory: "sounds")
            ?? Bundle.main.url(forResource: name, withExtension: "mp3") else { return 0 }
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

    private var notes: [AVAudioPlayer] = []
    /// One music-box note, for the drums.
    func note(_ pitch: Double) {
        guard let p = try? AVAudioPlayer(data: Self.music([(pitch, 0)], seconds: 1.1)) else { return }
        p.volume = 0.7
        notes = notes.suffix(3) + [p]
        p.play()
    }

    /// A short original music-box tune, made here so there is no file to license.
    private static let tuneData = music([(523.25, 0), (659.25, 0.18), (783.99, 0.36), (1046.5, 0.54), (783.99, 0.8), (1046.5, 0.98), (1318.5, 1.2)], seconds: 2.4)

    private static func music(_ notes: [(Double, Double)], seconds: Double) -> Data {
        let rate = 22_050.0
        var samples = [Double](repeating: 0, count: Int(rate * seconds))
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
    }
}
