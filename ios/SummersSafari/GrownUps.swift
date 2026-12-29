import AVFoundation
import SwiftUI

extension Bundle {
    /// The name under the icon.
    var name: String { object(forInfoDictionaryKey: "CFBundleDisplayName") as? String ?? "this app" }
}

/// A sum to type in, which keeps toddlers out.
struct GrownUpsButton: View {
    @State private var asking = false
    @State private var open = false
    @State private var sum = (3, 4)
    @State private var answer = ""
    /// A small round lock, for the top of the map.
    var compact = false
    var color = Color.ink

    var body: some View {
        Button { sum = (Int.random(in: 4...9), Int.random(in: 6...9)); answer = ""; asking = true } label: {
            if compact {
                Image(systemName: "lock.fill").font(.system(size: 20, weight: .bold)).foregroundStyle(.white)
                    .frame(width: 56, height: 56).crisp(Circle(), fill: color)
                    .accessibilityLabel("Grown-ups")
            } else {
                Label("Grown-ups", systemImage: "gearshape.fill")
                    .font(.system(size: 17, weight: .bold, design: .rounded)).foregroundStyle(Color.ink)
                    .padding(.horizontal, 16).frame(height: 46)
                    .crisp(Capsule())
            }
        }
        .buttonStyle(Squish())
        .alert("For grown-ups: what is \(sum.0) × \(sum.1)?", isPresented: $asking) {
            TextField("Answer", text: $answer).keyboardType(.numberPad)
            Button("Open") { if Int(answer) == sum.0 * sum.1 { open = true } }
            Button("Cancel", role: .cancel) {}
        }
        .sheet(isPresented: $open) { VoiceSettings() }
    }
}

struct VoiceSettings: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var phase
    @StateObject private var voice = Voice()
    @AppStorage(Voice.voiceKey) private var chosen = ""
    @State private var status = AVSpeechSynthesizer.personalVoiceAuthorizationStatus
    @State private var mine: [AVSpeechSynthesisVoice] = []
    @State private var changes = 0
    @State private var erasing = false
    #if !STORE
    @AppStorage(Watched.key) private var watched = ""
    #endif

    var body: some View {
        NavigationStack {
            List {
                #if STORE
                Section {
                    Link("Privacy policy", destination: URL(string: "https://www.soldiertomillionaire.com/apps/hello-pip#privacy")!)
                    Link("Help and contact", destination: URL(string: "https://www.soldiertomillionaire.com/apps/hello-pip")!)
                } header: { Text("About") } footer: {
                    Text("Hello Pip has no ads and collects no information. Progress and recordings stay on this device.")
                }
                #else
                Section {
                    let count = Watched.ids(watched).count
                    LabeledContent("Watched", value: "\(count) of \(Library.lessons.count)")
                    Button("Let every video play once more") { watched = "" }.disabled(count == 0)
                } header: { Text("Videos") } footer: {
                    Text("The video at the end of each lesson plays only once. After that, the lesson ends without it.")
                }
                #endif
                Section {
                    learned
                } header: { Text("Teach Pip your voice") } footer: {
                    Text("Your device learns your voice from a few minutes of reading, then Pip uses it for every line, including lessons added later. The learning happens on this device. Each parent can do this on their own device.")
                }
                Section {
                    ForEach(Story.all) { story in
                        NavigationLink { ReadAloud(title: story.title, lines: story.spokenLines) { changes += 1 } } label: { progress(story.title, story.picture(story.cover), story.spokenLines) }
                    }
                } header: { Text("Read the stories yourself") } footer: {
                    Text("Record a story and your child can hear it in your voice, even when you're away.")
                }
                .id("stories \(changes)")
                Section {
                    ForEach(Library.lessons) { lesson in
                        NavigationLink { ReadAloud(title: lesson.animal, lines: lesson.spokenLines) { changes += 1 } } label: { progress(lesson.animal, lesson.animal.lowercased(), lesson.spokenLines) }
                    }
                } header: { Text("Read the lessons yourself") } footer: {
                    Text("Read each line from the screen. Your real recording always plays first. Lines you skip use the voice chosen above.")
                }
                .id(changes)
                Section { Button("Erase all my recordings", role: .destructive) { erasing = true } }
            }
            .navigationTitle("Grown-ups")
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
            .confirmationDialog("Erase every line you recorded on this device? This can't be undone.", isPresented: $erasing, titleVisibility: .visible) {
                Button("Erase recordings", role: .destructive) { Recordings.deleteAll(); changes += 1 }
            }
        }
        .onAppear(perform: refresh)
        .onChange(of: phase) { refresh() }
        .onReceive(NotificationCenter.default.publisher(for: AVSpeechSynthesizer.availableVoicesDidChangeNotification).receive(on: RunLoop.main)) { _ in refresh() }
        .onDisappear { voice.stopAll() }
    }

    @ViewBuilder private var learned: some View {
        if status == .unsupported {
            Text("This device can't learn a voice. It needs an iPhone 12 or newer, or a recent iPad or Mac. You can still read the lines yourself below.")
        } else if !mine.isEmpty {
            Picker("Pip speaks with", selection: $chosen) {
                Text("Pip's own voice").tag("")
                ForEach(mine, id: \.identifier) { Text($0.name).tag($0.identifier) }
            }
            .pickerStyle(.inline).labelsHidden()
            Button { Task { await voice.say(Voice.hello) } } label: {
                Label("Hear it", systemImage: "play.circle.fill")
            }
        } else {
            step(1, "Open the Settings app, then Accessibility, then Personal Voice.")
            step(2, "Tap Create a Personal Voice and read the sentences it shows you. A quiet room works best.")
            step(3, "Wait for the notification that your voice is ready. Keep the device charging.")
            step(4, "On that same screen, turn on Allow Apps to Request to Use.")
            if status == .denied {
                Text("This app isn't allowed to use your voice yet. Check step 4, then allow \(Bundle.main.name) on that screen.").foregroundStyle(.red)
            }
            Button { AVSpeechSynthesizer.requestPersonalVoiceAuthorization { _ in Task { @MainActor in refresh() } } } label: {
                Label("I did it. Use my voice", systemImage: "checkmark.circle.fill").font(.headline)
            }
            if status == .authorized { Text("No finished voice found yet. It can take a while to get ready.").foregroundStyle(.secondary) }
        }
    }

    private func step(_ n: Int, _ text: String) -> some View {
        Label { Text(text) } icon: { Image(systemName: "\(n).circle.fill").foregroundStyle(.orange) }
    }

    private func progress(_ title: String, _ picture: String, _ lines: [String]) -> some View {
        let done = lines.filter { Recordings.file(for: $0) != nil }.count
        return HStack {
            Picture(name: picture).frame(width: 44, height: 44).clipShape(Circle())
            Text(title)
            Spacer()
            Text(done == lines.count ? "All done" : "\(done) of \(lines.count)").foregroundStyle(.secondary)
        }
    }

    private func refresh() {
        status = AVSpeechSynthesizer.personalVoiceAuthorizationStatus
        let before = mine.isEmpty
        mine = Voice.personalVoices()
        // The first time a voice turns up, use it.
        if before, let first = mine.first, !UserDefaults.standard.bool(forKey: "usedPersonalVoice") {
            UserDefaults.standard.set(true, forKey: "usedPersonalVoice")
            chosen = first.identifier
        }
    }
}

/// One line at a time, in big letters: tap, read, tap.
struct ReadAloud: View {
    let title: String
    let changed: () -> Void
    private let lines: [String]
    @StateObject private var voice = Voice()
    @StateObject private var recorder = Recorder()
    @State private var index: Int
    @State private var takes = 0

    init(title: String, lines: [String], changed: @escaping () -> Void) {
        self.title = title
        self.changed = changed
        self.lines = lines
        // Pick up where they left off.
        _index = State(initialValue: lines.firstIndex { Recordings.file(for: $0) == nil } ?? 0)
    }

    var body: some View {
        let line = lines[index], saved = Recordings.file(for: line) != nil
        VStack(spacing: 18) {
            ProgressView(value: Double(lines.filter { Recordings.file(for: $0) != nil }.count), total: Double(lines.count)).tint(.green)
            Text("Line \(index + 1) of \(lines.count)").foregroundStyle(.secondary)
            Spacer(minLength: 0)
            Text(line)
                .font(.system(size: 36, weight: .bold, design: .rounded)).foregroundStyle(Color.ink)
                .multilineTextAlignment(.center).minimumScaleFactor(0.6)
                .padding(24).frame(maxWidth: .infinity)
                .background(recorder.recording ? Color.sun : Color.cream, in: RoundedRectangle(cornerRadius: 28))
            Text(recorder.problem ?? (recorder.starting ? "Getting the microphone ready..." : recorder.recording ? "Read it out loud, then tap to stop." : saved ? "Saved." : "Tap the red button, then read the line."))
                .foregroundStyle(recorder.problem == nil ? Color.secondary : Color.red).multilineTextAlignment(.center)
            Spacer(minLength: 0)
            HStack {
                side("Back", "chevron.left", off: index == 0) { index -= 1 }
                Spacer()
                Button {
                    if recorder.recording { recorder.finish(); takes += 1; changed() }
                    else { voice.stopAll(); Task { await recorder.start(line); takes += 1; changed() } }
                } label: {
                    ZStack {
                        Circle().fill(.red.opacity(0.2)).scaleEffect(1 + recorder.level * 0.45)
                        Circle().fill(.red).padding(8)
                        Image(systemName: recorder.recording ? "stop.fill" : "mic.fill").font(.system(size: 36, weight: .bold)).foregroundStyle(.white)
                    }
                    .frame(width: 104, height: 104)
                }
                .disabled(recorder.starting)
                .accessibilityLabel(recorder.recording ? "Stop" : saved ? "Record again" : "Record")
                Spacer()
                side("Next", "chevron.right", off: index == lines.count - 1) { index += 1 }
            }
            HStack(spacing: 14) {
                Button { Task { await voice.say(line) } } label: { Label("Listen", systemImage: "play.fill").frame(maxWidth: .infinity) }
                if saved {
                    Button(role: .destructive) { voice.stopAll(); Recordings.delete(line); takes += 1; changed() } label: { Label("Delete", systemImage: "trash").frame(maxWidth: .infinity) }
                }
            }
            .buttonStyle(.bordered).controlSize(.large).disabled(recorder.recording || recorder.starting)
        }
        .padding(20)
        .navigationTitle(title).navigationBarTitleDisplayMode(.inline)
        .onDisappear { recorder.cancel(); voice.stopAll() }
    }

    private func side(_ name: String, _ icon: String, off: Bool, _ action: @escaping () -> Void) -> some View {
        Button { voice.stopAll(); recorder.problem = nil; action() } label: {
            VStack(spacing: 4) { Image(systemName: icon).font(.title2.bold()); Text(name) }.frame(width: 72, height: 64)
        }
        .disabled(off || recorder.recording || recorder.starting)
    }
}
