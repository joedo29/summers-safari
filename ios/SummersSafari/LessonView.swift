import SwiftUI

enum Page {
    case hello(String)
    case learn(line: String, picture: String, sound: String?)
    case play(line: String, picture: String, sound: String?, parent: String?)
    case ask(Lesson.Round, parent: String?)
    case celebrate(String)
    case video(Video)
    case together(Lesson.Activity)
}

extension Lesson {
    var pages: [Page] {
        let extras = Library.extras[id]!
        var pages: [Page] = []
        if let line = step("hook")?.narration?.first { pages.append(.hello(line)) }
        if let learn = step("learn"), let lines = learn.narration, let media = learn.media {
            for (line, picture) in zip(lines, media) {
                // The animal's sound belongs to the line that names it.
                pages.append(.learn(line: line, picture: picture, sound: line.contains("says") ? learn.soundEffect : nil))
            }
            pages.append(.play(line: extras.playLine, picture: media[0], sound: learn.soundEffect, parent: learn.parentPrompt))
        }
        if let ask = step("interact"), let rounds = ask.rounds {
            for (i, round) in rounds.enumerated() { pages.append(.ask(round, parent: i == rounds.count - 1 ? ask.parentPrompt : nil)) }
        }
        if let old = Library.lessons.first(where: { $0.id == extras.reviewOf })?.reviewPrompt { pages.append(.ask(old, parent: nil)) }
        if let line = step("celebrate")?.narration?.first { pages.append(.celebrate(line)) }
        pages.append(.video(extras.video))
        pages.append(.together(parentActivity))
        return pages
    }
}

struct LessonView: View {
    let lesson: Lesson
    let close: (_ finished: Bool) -> Void
    private let pages: [Page]
    @State private var index: Int
    @State private var ready = false
    @StateObject private var voice = Voice()

    init(lesson: Lesson, startAt: Int = 0, close: @escaping (Bool) -> Void) {
        self.lesson = lesson
        self.close = close
        pages = lesson.pages
        _index = State(initialValue: startAt)
    }

    private var extras: LessonExtras { Library.extras[lesson.id]! }

    var body: some View {
        ZStack {
            SceneView(kind: extras.scene)
            VStack(spacing: 12) {
                HStack(spacing: 14) {
                    HoldToLeave { voice.stopAll(); close(false) }
                    ProgressTrail(count: pages.count, index: index)
                }
                page
                    .id(index)
                    .transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity),
                                            removal: .move(edge: .leading).combined(with: .opacity)))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                nextButton
            }
            .padding(.horizontal, 20).padding(.bottom, 8)
        }
        .environmentObject(voice)
        .onDisappear { voice.stopAll() }
    }

    @ViewBuilder private var page: some View {
        let done = { withAnimation(.spring(duration: 0.5, bounce: 0.5)) { ready = true } }
        switch pages[index] {
        case .hello(let line): HelloPage(line: line, done: done)
        case .learn(let line, let picture, let sound): LearnPage(line: line, picture: picture, sound: sound, done: done)
        case .play(let line, let picture, let sound, let parent): PlayPage(line: line, picture: picture, sound: sound, parent: parent, done: done)
        case .ask(let round, let parent): AskPage(round: round, parent: parent, done: done)
        case .celebrate(let line): CelebratePage(line: line, picture: lesson.animal.lowercased(), done: done)
        case .video(let video): VideoPage(video: video, color: extras.color, done: done)
        case .together(let activity): TogetherPage(activity: activity, done: done)
        }
    }

    private var nextButton: some View {
        let last = index == pages.count - 1
        return Button {
            voice.stopAll(); voice.tap()
            if last { close(true); return }
            ready = false
            withAnimation(.spring(duration: 0.55, bounce: 0.2)) { index += 1 }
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

/// Leaving takes a one-second hold, so little fingers don't end the lesson by accident.
struct HoldToLeave: View {
    let action: () -> Void
    @State private var pressing = false

    var body: some View {
        Image(systemName: "xmark").font(.system(size: 18, weight: .heavy)).foregroundStyle(Color.ink)
            .frame(width: 46, height: 46).background(.white.opacity(0.85), in: Circle())
            .overlay(Circle().trim(from: 0, to: pressing ? 1 : 0).stroke(Color(hex: 0xE2483A), lineWidth: 5).rotationEffect(.degrees(-90)))
            .contentShape(Circle())
            .onLongPressGesture(minimumDuration: 1, perform: action) { down in
                withAnimation(.linear(duration: down ? 1 : 0.15)) { pressing = down }
            }
            .accessibilityElement().accessibilityLabel("Leave lesson").accessibilityHint("Press and hold")
            .accessibilityAddTraits(.isButton).accessibilityAction { action() }
    }
}

struct ProgressTrail: View {
    let count, index: Int
    var body: some View {
        HStack(spacing: 0) {
            ForEach(0..<count, id: \.self) { i in
                Image(systemName: "pawprint.fill").font(.system(size: 15))
                    .foregroundStyle(i <= index ? Color.sun : .white.opacity(0.55))
                    .shadow(color: .black.opacity(i <= index ? 0.35 : 0), radius: 1)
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
