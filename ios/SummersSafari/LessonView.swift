import SwiftUI

enum Page {
    case hello(String)
    case learn(line: String, picture: String, sound: String?)
    case play(line: String, picture: String, sound: String?, parent: String?)
    case ask(Lesson.Round, extra: String?, parent: String?)
    case game(Game)
    case celebrate(String)
    #if !STORE
    case video(Video)
    #endif
    case together(Lesson.Activity)
}

/// One visit to a lesson, with the games picked for it.
struct Visit: Identifiable {
    let id = UUID()
    let lesson: Lesson
    let games: [Game]
    /// For testing: open on the last step.
    let atEnd: Bool
    /// Worked out once, so the steps don't move when the video is watched halfway through a visit.
    let pages: [Page]
    init(_ lesson: Lesson, games: [Game]? = nil, atEnd: Bool = false) {
        self.atEnd = atEnd; self.lesson = lesson; self.games = games ?? GameList.deal(for: lesson.id)
        var video = false
        #if !STORE
        video = !Watched.has(lesson.id)
        #endif
        pages = lesson.pages(self.games, video: video)
    }
}

extension Lesson {
    /// A crying bear is no way to celebrate, so feelings end with the friends who helped.
    var partyPicture: String { Subject.of(id) == .feelings ? step("learn")?.media?.last ?? "happy" : animal.lowercased() }

    func pages(_ games: [Game], video withVideo: Bool = true) -> [Page] {
        let extras = Library.extras[id]!
        var pages: [Page] = []
        // Games go between the other activities, so she switches between looking, answering and doing.
        var games = games
        func addGame() { if !games.isEmpty { pages.append(.game(games.removeFirst())) } }
        if let line = step("hook")?.narration?.first { pages.append(.hello(line)) }
        if let learn = step("learn"), let lines = learn.narration, let media = learn.media {
            for (line, picture) in zip(lines, media) {
                // The animal's sound belongs to the line that names it.
                pages.append(.learn(line: line, picture: picture, sound: line.contains("says") ? learn.soundEffect : nil))
            }
            pages.append(.play(line: extras.playLine, picture: media[0], sound: extras.playSound ?? learn.soundEffect, parent: learn.parentPrompt))
            addGame()
        }
        if let ask = step("interact"), let rounds = ask.rounds {
            for (i, round) in rounds.enumerated() {
                let extra = i < extras.distractors.count ? extras.distractors[i] : nil
                pages.append(.ask(round, extra: extra, parent: i == rounds.count - 1 ? ask.parentPrompt : nil))
                addGame()
            }
        }
        // A look back at the lesson before this one.
        if let i = Library.order.firstIndex(of: id), i > 0, Subject.of(Library.order[i - 1]) == Subject.of(id), let old = Library.lessons.first(where: { $0.id == Library.order[i - 1] })?.reviewPrompt { pages.append(.ask(old, extra: nil, parent: nil)) }
        if let line = step("celebrate")?.narration?.first { pages.append(.celebrate(line)) }
        #if !STORE
        if withVideo, let video = extras.video { pages.append(.video(video)) }
        #endif
        pages.append(.together(parentActivity))
        return pages
    }
}

extension Page {
    /// Every line Pip can say on this page, so a parent can record them.
    var lines: [String] {
        switch self {
        case .hello(let line): [line, Voice.hint]
        case .learn(let line, _, _), .play(let line, _, _, _), .celebrate(let line): [line]
        case .ask(let round, let extra, _):
            [round.prompt] + (round.choices + (extra.map { [Lesson.Choice(media: $0, correct: false)] } ?? [])).map { round.reply(to: $0, extra: extra) }
        case .game(let game): game.lines
        #if !STORE
        case .video: []
        #endif
        case .together: [TogetherPage.goodbye]
        }
    }
}

extension Lesson {
    var spokenLines: [String] {
        var seen = Set<String>()
        return (pages([]).flatMap(\.lines) + GameList.games[id, default: []].flatMap(\.lines)).filter { seen.insert($0).inserted }
    }
}

struct LessonView: View {
    let lesson: Lesson
    let close: (_ finished: Bool) -> Void
    private let pages: [Page]
    @State private var index: Int
    /// The steps she has done, so the arrow is there at once when she comes back to one.
    @State private var finished: Set<Int> = []
    @State private var goingBack = false
    @State private var turned = Date.distantPast
    @StateObject private var voice = Voice()

    init(_ visit: Visit, startAt: Int = 0, close: @escaping (Bool) -> Void) {
        lesson = visit.lesson
        self.close = close
        pages = visit.pages
        _index = State(initialValue: startAt)
    }

    @Environment(\.page) private var shape
    private var columns: Bool {
        guard shape == .wide else { return false }
        switch pages[index] {
        case .ask: return true
        case .game(let game): if case .listen = game.kind { return true } else { return false }
        default: return false
        }
    }
    private var extras: LessonExtras { Library.extras[lesson.id]! }

    var body: some View {
        ZStack {
            SceneView(kind: extras.scene)
            VStack(spacing: 12) {
                HStack(spacing: 14) {
                    LeaveButton { voice.stopAll(); close(false) }
                    ProgressTrail(count: pages.count, index: index)
                }
                page
                    .id(index)
                    .transition(.asymmetric(insertion: .move(edge: goingBack ? .leading : .trailing).combined(with: .opacity),
                                            removal: .move(edge: goingBack ? .trailing : .leading).combined(with: .opacity)))
                    // Wide enough for three pictures side by side; everything else stays in a column.
                    .frame(maxWidth: columns ? 1000 : 600, maxHeight: .infinity)
                    .frame(maxWidth: .infinity)
                ZStack {
                    nextButton
                    HStack { backButton; Spacer() }
                }
            }
            .padding(.horizontal, 20).padding(.bottom, 8)
        }
        .environmentObject(voice)
        .onDisappear { voice.stopAll() }
    }

    @ViewBuilder private var page: some View {
        let here = index
        // A page that is on its way out can't finish the one that took its place.
        let done = { if index == here { withAnimation(.spring(duration: 0.5, bounce: 0.5)) { _ = finished.insert(here) } } }
        switch pages[index] {
        case .hello(let line): HelloPage(line: line, done: done)
        case .learn(let line, let picture, let sound): LearnPage(line: line, picture: picture, sound: sound, done: done)
        case .play(let line, let picture, let sound, let parent): PlayPage(line: line, picture: picture, sound: sound, parent: parent, done: done)
        case .ask(let round, let extra, let parent): AskPage(round: round, extra: extra, parent: parent, done: done)
        case .game(let game): GamePage(game: game, done: done)
        case .celebrate(let line): CelebratePage(line: line, picture: lesson.partyPicture, done: done)
        #if !STORE
        case .video(let video): VideoPage(video: video, lesson: lesson.id, color: extras.color, done: done)
        #endif
        case .together(let activity): TogetherPage(activity: activity, done: done)
        }
    }

    /// Moves one step. Quick extra taps from little fingers are ignored, so she never skips past a step.
    private func turn(_ step: Int) {
        guard Date().timeIntervalSince(turned) > 0.7 else { return }
        turned = Date()
        voice.stopAll(); voice.tap()
        let to = index + step
        guard to < pages.count else { close(true); return }
        guard to >= 0 else { return }
        goingBack = step < 0
        // The page that leaves has to be drawn with the new direction first.
        DispatchQueue.main.async { withAnimation(.spring(duration: 0.55, bounce: 0.2)) { index = to } }
    }

    private var backButton: some View {
        Button { if index > 0 { turn(-1) } } label: {
            Image(systemName: "arrow.left").font(.system(size: 24, weight: .black)).foregroundStyle(Color.ink)
                .frame(width: 64, height: 64)
                .crisp(Circle())
                .contentShape(Circle())
        }
        .buttonStyle(Squish())
        .accessibilityLabel("Back")
        .opacity(index > 0 ? 1 : 0).disabled(index == 0)
    }

    private var nextButton: some View {
        let last = index == pages.count - 1, ready = finished.contains(index)
        return Button {
            // Taps can queue up while the phone is busy and arrive together, before this
            // button is redrawn. So check where we are now, not where we were when it was drawn.
            guard finished.contains(index) else { return }
            turn(1)
        } label: {
            Image(systemName: last ? "checkmark" : "arrow.right")
                .font(.system(size: 36, weight: .black)).foregroundStyle(.white)
                .frame(width: 124, height: 76)
                .background(Color(hex: 0x2F9B46), in: Capsule())
                .overlay(Capsule().strokeBorder(.white, lineWidth: 5))
        }
        .buttonStyle(Squish())
        .accessibilityLabel(last ? "Finish" : "Next")
        .scaleEffect(ready ? 1 : 0.01).opacity(ready ? 1 : 0)
        .disabled(!ready)
        .frame(height: 80)
    }
}

/// Asks before leaving, so a stray tap from little fingers doesn't end the lesson.
struct LeaveButton: View {
    var what = "lesson"
    let leave: () -> Void
    @State private var asking = false

    var body: some View {
        Button { asking = true } label: {
            Image(systemName: "xmark").font(.system(size: 18, weight: .heavy)).foregroundStyle(Color.ink)
                .frame(width: 46, height: 46).crisp(Circle())
                .contentShape(Circle())
        }
        .buttonStyle(Squish())
        .accessibilityLabel("Leave \(what)")
        .alert("Leave the \(what)?", isPresented: $asking) {
            Button(what == "lesson" ? "Keep playing" : "Keep reading", role: .cancel) {}
            Button("Leave", role: .destructive, action: leave)
        }
    }
}

struct ProgressTrail: View {
    let count, index: Int
    var body: some View {
        HStack(spacing: 0) {
            ForEach(0..<count, id: \.self) { i in
                Image(systemName: "pawprint.fill").font(.system(size: 15))
                    .foregroundStyle(i <= index ? Color.sun : .white.opacity(0.55))
                    .scaleEffect(i == index ? 1.5 : 1)
                    .rotationEffect(.degrees(i % 2 == 0 ? 70 : 110))
                    .offset(y: i % 2 == 0 ? -4 : 4)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal, 8).frame(height: 40)
        .background(Color.ink.opacity(0.28), in: Capsule())
        .animation(.spring(duration: 0.5, bounce: 0.5), value: index)
        .accessibilityElement().accessibilityLabel("Step \(index + 1) of \(count)")
    }
}
