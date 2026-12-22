import AVFoundation
import CryptoKit

/// A parent's own takes of Pip's lines. They stay on this device.
enum Recordings {
    private static let folder: URL = {
        let url = URL.applicationSupportDirectory.appending(path: "voice", directoryHint: .isDirectory)
        try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }()

    /// Named by the words, so a line shared by several lessons is recorded once.
    static func place(for line: String) -> URL {
        let name = SHA256.hash(data: Data(line.utf8)).prefix(12).map { String(format: "%02x", $0) }.joined()
        return folder.appending(path: name + ".m4a")
    }
    static func file(for line: String) -> URL? {
        let url = place(for: line)
        return FileManager.default.fileExists(atPath: url.path) ? url : nil
    }
    static func delete(_ line: String) { try? FileManager.default.removeItem(at: place(for: line)) }
    static func deleteAll() {
        for file in (try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)) ?? [] { try? FileManager.default.removeItem(at: file) }
    }
}

@MainActor
final class Recorder: ObservableObject {
    @Published private(set) var recording = false
    @Published private(set) var starting = false
    @Published private(set) var level: CGFloat = 0
    @Published var problem: String?
    private var recorder: AVAudioRecorder?
    private var line = ""
    private var attempt = 0
    // Recorded here first, so a stopped or failed take never replaces a good one.
    private let draft = URL.temporaryDirectory.appending(path: "take.m4a")

    func start(_ line: String) async {
        guard !starting, !recording else { return }
        problem = nil
        starting = true
        attempt += 1
        let mine = attempt
        guard await AVAudioApplication.requestRecordPermission() else {
            starting = false
            problem = "The microphone is off for this app. Turn it on in Settings > Apps > \(Bundle.main.name)."
            return
        }
        let r = await Self.open(draft)
        // They left the page while the microphone was waking up.
        guard mine == attempt else { r?.stop(); Voice.useSpeaker(); return }
        starting = false
        guard let r else { end(); problem = "That didn't record. Please try again."; return }
        recorder = r
        self.line = line
        recording = true
        while recording, r.isRecording {
            r.updateMeters()
            level = CGFloat(max(0, min(1, (r.averagePower(forChannel: 0) + 50) / 45)))
            try? await Task.sleep(for: .milliseconds(60))
        }
        if recording, recorder === r { finish() }
    }

    /// Waking the microphone can be slow, so it happens away from the screen's own work.
    private nonisolated static func open(_ file: URL) async -> AVAudioRecorder? {
        let session = AVAudioSession.sharedInstance()
        guard (try? session.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])) != nil,
              (try? session.setActive(true)) != nil,
              let r = try? AVAudioRecorder(url: file, settings: [
                AVFormatIDKey: kAudioFormatMPEG4AAC, AVSampleRateKey: 44_100, AVNumberOfChannelsKey: 1,
                AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue,
              ]) else { return nil }
        r.isMeteringEnabled = true
        return r.record(forDuration: 30) ? r : nil
    }

    func finish() {
        guard recording, let r = recorder else { return }
        let length = r.currentTime
        end()
        guard length == 0 || length > 0.3 else { problem = "That was too short. Tap, read the line, then tap again."; return }
        let place = Recordings.place(for: line)
        do {
            if FileManager.default.fileExists(atPath: place.path) { _ = try FileManager.default.replaceItemAt(place, withItemAt: draft) }
            else { try FileManager.default.moveItem(at: draft, to: place) }
        } catch { problem = "That couldn't be saved. The device may be full." }
    }

    func cancel() {
        attempt += 1
        starting = false
        if recording { end() }
    }

    private func end() {
        recorder?.stop()
        recorder = nil
        recording = false
        level = 0
        Voice.useSpeaker()
    }
}
