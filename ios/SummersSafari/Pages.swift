import SwiftUI

struct Caption: View {
    let text: String
    /// Set this where a change of text must not move what's below.
    var height: CGFloat?
    var body: some View {
        Text(text)
            .font(.system(size: 26, weight: .bold, design: .rounded)).foregroundStyle(Color.ink)
            .multilineTextAlignment(.center).minimumScaleFactor(0.7)
            .padding(.horizontal, 20).padding(.vertical, 14)
            .frame(maxWidth: .infinity).frame(height: height)
            .background(.white.opacity(0.94), in: RoundedRectangle(cornerRadius: 26))
    }
}

/// A line for the grown-up. Written, never spoken, so the child hears it from them.
struct GrownUpNote: View {
    let text: String
    var body: some View {
        Label { Text(text).fixedSize(horizontal: false, vertical: true) } icon: { Image(systemName: "figure.and.child.holdinghands") }
            .font(.system(size: 17, weight: .medium, design: .rounded)).foregroundStyle(Color.ink)
            .padding(.horizontal, 16).padding(.vertical, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.sun, in: RoundedRectangle(cornerRadius: 20))
    }
}

private func pause(_ seconds: Double) async { try? await Task.sleep(for: .seconds(seconds)) }

struct Framed: ViewModifier {
    func body(content: Content) -> some View {
        content.clipShape(RoundedRectangle(cornerRadius: 36))
            .overlay(RoundedRectangle(cornerRadius: 36).strokeBorder(.white, lineWidth: 7))
            .shadow(color: .black.opacity(0.22), radius: 10, y: 6)
    }
}

struct HelloPage: View {
    let line: String
    let done: () -> Void
    @EnvironmentObject private var voice: Voice
    @State private var here = false

    var body: some View {
        VStack(spacing: 20) {
            Spacer(minLength: 0)
            Pip(talking: voice.talking).frame(maxHeight: 380)
                .offset(x: here ? 0 : -420)
            Caption(text: line)
        }
        .task {
            withAnimation(.spring(duration: 1.1, bounce: 0.25)) { here = true }
            await pause(0.9)
            await voice.say(line)
            if !Task.isCancelled { done() }
        }
    }
}

struct LearnPage: View {
    let line, picture: String
    let sound: String?
    let done: () -> Void
    @EnvironmentObject private var voice: Voice
    @State private var close = false
    @State private var bursts = 0

    var body: some View {
        VStack(spacing: 16) {
            AnimalPhoto(picture: picture, close: close, bursts: bursts, roars: sound != nil)
            HStack(alignment: .bottom, spacing: 8) {
                Pip(talking: voice.talking).frame(width: 92)
                Caption(text: line)
            }
        }
        .task {
            withAnimation(.easeInOut(duration: 7)) { close = true }
            await pause(0.7)
            await voice.say(line)
            guard !Task.isCancelled else { return }
            if let sound { bursts += 1; voice.tap(.heavy); await pause(voice.play(sound)) }
            await pause(0.4)
            if !Task.isCancelled { done() }
        }
    }
}

/// A photo that drifts closer, and shakes or sways when the animal does something.
struct AnimalPhoto: View {
    let picture: String
    var close = false
    let bursts: Int
    let roars: Bool
    @Environment(\.accessibilityReduceMotion) private var still

    var body: some View {
        let still = still, roars = roars
        Picture(name: picture)
            .scaleEffect(still ? 1 : close ? 1.05 : 1)
            .keyframeAnimator(initialValue: 0.0, trigger: bursts) { view, p in
                // p runs 0 to 1 once per burst, fading out as it goes.
                let fade = 1 - p
                view.rotationEffect(.degrees(still || p == 0 ? 0 : sin(p * .pi * (roars ? 22 : 8)) * (roars ? 2.5 : 9) * fade))
                    .offset(x: still || p == 0 || roars ? 0 : sin(p * .pi * 8) * 34 * fade)
                    .scaleEffect(p == 0 ? 1 : 1 + 0.16 * sin(p * .pi))
            } keyframes: { _ in
                LinearKeyframe(0, duration: 0.01)
                LinearKeyframe(1, duration: roars ? 1.3 : 1.8)
                LinearKeyframe(0, duration: 0.01)
            }
            .overlay { if bursts > 0, !still { Burst(rings: roars).id(bursts) } }
            .modifier(Framed())
            .aspectRatio(1, contentMode: .fit)
            .frame(maxHeight: .infinity)
    }
}

/// Sound rings for a roar, or bubbles for a swish.
private struct Burst: View {
    let rings: Bool
    @State private var start = Date()
    var body: some View {
        TimelineView(.animation) { timeline in
            let t = timeline.date.timeIntervalSince(start)
            Canvas { g, size in
                guard t < 2 else { return }
                if rings {
                    for i in 0..<4 {
                        let p = (t - Double(i) * 0.2) / 1.1
                        guard p > 0, p < 1 else { continue }
                        let r = p * size.width * 0.7
                        g.stroke(Path(ellipseIn: CGRect(x: size.width / 2 - r, y: size.height / 2 - r, width: 2 * r, height: 2 * r)),
                                 with: .color(Color.sun.opacity(1 - p)), lineWidth: 12)
                    }
                } else {
                    for i in 0..<22 {
                        let d = Double(i), r = 6 + Double(i % 5) * 4
                        let x = size.width * (d * 0.618).truncatingRemainder(dividingBy: 1) + sin(t * 5 + d) * 10
                        let y = size.height * 0.95 - t * (130 + 24 * Double(i % 6))
                        let o = max(0, 1 - t / 2), box = CGRect(x: x - r, y: y - r, width: 2 * r, height: 2 * r)
                        g.fill(Path(ellipseIn: box), with: .color(.white.opacity(0.3 * o)))
                        g.stroke(Path(ellipseIn: box), with: .color(.white.opacity(o)), lineWidth: 3)
                    }
                }
            }
        }
        .allowsHitTesting(false)
    }
}

/// She makes the animal roar or swish by tapping it.
struct PlayPage: View {
    let line, picture: String
    let sound, parent: String?
    let done: () -> Void
    @EnvironmentObject private var voice: Voice
    @State private var bursts = 0
    @State private var hint = false
    @State private var asked = false

    var body: some View {
        VStack(spacing: 14) {
            Button {
                voice.hush()
                bursts += 1
                voice.tap(.heavy)
                if let sound { voice.play(sound) }
                done()
            } label: {
                AnimalPhoto(picture: picture, bursts: bursts, roars: sound != nil)
                    .overlay(alignment: .bottomTrailing) {
                        if asked, bursts == 0 {
                            Image(systemName: "hand.tap.fill").font(.system(size: 62)).foregroundStyle(.white)
                                .shadow(color: .black.opacity(0.5), radius: 5).padding(26)
                                .scaleEffect(hint ? 0.82 : 1.1)
                                .onAppear { withAnimation(.easeInOut(duration: 0.6).repeatForever()) { hint = true } }
                                .accessibilityHidden(true)
                        }
                    }
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            Caption(text: line)
            if let parent { GrownUpNote(text: parent) }
        }
        .task {
            await pause(0.6)
            await voice.say(line)
            guard !Task.isCancelled else { return }
            asked = true
            // Nobody gets stuck: the arrow comes anyway after a while.
            await pause(9)
            if !Task.isCancelled { done() }
        }
    }
}

struct AskPage: View {
    let round: Lesson.Round
    /// A third picture that the curriculum's two choices don't include.
    var extra: String?
    let parent: String?
    let done: () -> Void
    @EnvironmentObject private var voice: Voice
    @State private var choices: [Lesson.Choice] = []
    @State private var picked: Lesson.Choice?
    @State private var nudge = false
    @State private var words: String?

    var body: some View {
        VStack(spacing: 14) {
            Caption(text: words ?? round.prompt)
            ForEach(choices) { choice in
                Button { pick(choice) } label: {
                    Picture(name: choice.media)
                        .modifier(Framed())
                        .overlay {
                            if picked != nil, choice.correct {
                                RoundedRectangle(cornerRadius: 36).strokeBorder(Color(hex: 0x47B85A), lineWidth: 11)
                            }
                        }
                        .contentShape(Rectangle())
                }
                .buttonStyle(Squish())
                .disabled(picked != nil)
                .scaleEffect(scale(choice))
                .opacity(picked != nil && !choice.correct ? 0.45 : 1)
                .rotationEffect(.degrees(nudge && choice.correct && picked == nil ? 2.5 : 0))
                .transition(.scale(scale: 0.2).combined(with: .opacity))
            }
            if let parent { GrownUpNote(text: parent) }
        }
        .task {
            await pause(0.4)
            withAnimation(.spring(duration: 0.6, bounce: 0.4)) { choices = (round.choices + (extra.map { [Lesson.Choice(media: $0, correct: false)] } ?? [])).shuffled() }
            await voice.say(round.prompt)
            await pause(6)
            guard !Task.isCancelled, picked == nil else { return }
            // A quiet clue if she isn't sure.
            withAnimation(.easeInOut(duration: 0.35).repeatForever()) { nudge = true }
            await voice.say(round.prompt)
        }
        // Runs when she picks, and stops with the page.
        .task(id: picked?.id) {
            guard let picked else { return }
            voice.tap(picked.correct ? .heavy : .light)
            await voice.say(reply(to: picked))
            if !Task.isCancelled { done() }
        }
    }

    private func pick(_ choice: Lesson.Choice) {
        voice.hush()
        withAnimation(.spring(duration: 0.6, bounce: 0.5)) {
            picked = choice
            nudge = false
            words = reply(to: choice)
        }
    }

    private func reply(to choice: Lesson.Choice) -> String {
        if choice.correct { return round.praise }
        guard choice.media == extra, let right = round.choices.first(where: \.correct) else { return round.help }
        let name = { (media: String) in media.split(separator: "-").first.map(String.init) ?? media }
        return "That's the \(name(choice.media)). Here's the \(name(right.media))!"
    }

    private func scale(_ choice: Lesson.Choice) -> CGFloat {
        guard picked != nil else { return nudge && choice.correct ? 1.03 : 1 }
        return choice.correct ? 1.03 : 0.82
    }
}

struct CelebratePage: View {
    let line, picture: String
    let done: () -> Void
    @EnvironmentObject private var voice: Voice
    @State private var landed = false

    var body: some View {
        VStack(spacing: 18) {
            Picture(name: picture)
                .frame(width: 230, height: 230).clipShape(Circle())
                .overlay(Circle().strokeBorder(.white, lineWidth: 10))
                .shadow(color: .black.opacity(0.25), radius: 10, y: 6)
                .scaleEffect(landed ? 1 : 0.05).rotationEffect(.degrees(landed ? 0 : -220))
            Pip(mood: .cheer, talking: voice.talking).frame(maxHeight: 250)
            Caption(text: line)
        }
        .overlay { Confetti().padding(-40) }
        .task {
            withAnimation(.spring(duration: 1, bounce: 0.45)) { landed = true }
            voice.tap(.heavy)
            voice.tune()
            await pause(2.4)
            await voice.say(line)
            if !Task.isCancelled { done() }
        }
    }
}

struct TogetherPage: View {
    let activity: Lesson.Activity
    let done: () -> Void
    @EnvironmentObject private var voice: Voice

    var body: some View {
        VStack(spacing: 18) {
            Pip(mood: .cheer, talking: voice.talking).frame(maxHeight: 270)
            Caption(text: "Now let's play! Bye bye!")
            VStack(alignment: .leading, spacing: 10) {
                Text(activity.title).font(.system(size: 24, weight: .heavy, design: .rounded))
                Text(activity.instructions)
                Text("Say: \(activity.say)").italic()
            }
            .font(.system(size: 18, design: .rounded)).foregroundStyle(Color.ink)
            .padding(20).frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.sun, in: RoundedRectangle(cornerRadius: 26))
        }
        .task {
            await pause(0.5)
            await voice.say("Now let's play! Bye bye!")
            if !Task.isCancelled { done() }
        }
    }
}
