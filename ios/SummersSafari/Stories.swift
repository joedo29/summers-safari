import SwiftUI

/// A picture book. Each page is one picture (`Cartoon/story-<id>-<page>.webp`) and a few short sentences.
/// Every sentence is its own line, so it can light up while Pip reads it and a parent can record it.
struct Story: Identifiable {
    let id, title: String
    let color: UInt32
    /// The page whose picture is on the cover.
    let cover: Int
    let pages: [[String]]
    /// Something to talk about together at the end.
    let talk: String

    func picture(_ page: Int) -> String { "story-\(id)-\(page + 1)" }
    static let end = "The end! What a good story!"
    var spokenLines: [String] {
        var seen = Set<String>()
        return ([title] + pages.flatMap { $0 } + [Self.end]).filter { seen.insert($0).inserted }
    }

    /// Short versions for toddlers of public-domain stories. Nobody gets hurt or eaten in them.
    /// To add one: add it here, draw its pictures (art-tools/prompts.py) and record its lines (voice/make.py).
    static let all = [
        Story(id: "hen", title: "The Little Red Hen", color: 0xD6453D, cover: 7, pages: [
            ["Once there was a little red hen.", "She lived on a farm with a cat, a pig and a rat."],
            ["One day, she found some wheat seeds.", "“Who will help me plant the seeds?”"],
            ["“Not I,” said the cat.", "“Not I,” said the pig.", "“Not I,” said the rat."],
            ["“Then I will,” said the little red hen.", "And she did!"],
            ["The wheat grew tall and gold.", "“Who will help me cut the wheat?”"],
            ["“Not I,” said the cat, the pig and the rat.", "“Then I will,” said the little red hen.", "And she did!"],
            ["She made the wheat into bread, all by herself.", "Sniff, sniff! It smelled so good!"],
            ["“Who will help me eat the bread?”", "“I will!” said the cat, the pig and the rat."],
            ["“You did not help me,” said the little red hen.", "So she ate the bread with her baby chicks.", "Yum, yum, yum!"],
        ], talk: "Who helped the little red hen? What could we do together to help at home today?"),
        Story(id: "bears", title: "The Three Bears", color: 0xB9722E, cover: 0, pages: [
            ["Once there were three bears.", "A great big bear, a middle bear, and a little tiny bear."],
            ["They made porridge for breakfast.", "But it was too hot!", "So they went for a walk."],
            ["A girl named Goldilocks came to their house.", "Nobody was home, so she went inside."],
            ["She tasted the porridge.", "“Too hot! Too cold! Mmm, just right!”", "And she ate it all up."],
            ["She sat in the chairs.", "“Too hard! Too soft! Ah, just right!”", "Then, crack! The little chair broke."],
            ["She tried the beds.", "“Too high! Too low! Oh, just right!”", "And she fell fast asleep."],
            ["The three bears came home.", "“Somebody ate my porridge!” said the little tiny bear.", "“And somebody broke my chair!”"],
            ["“Somebody is in my bed!” said the little tiny bear.", "“And here she is!”"],
            ["Goldilocks woke up. “Oh my!” she said.", "And she ran all the way home."],
        ], talk: "Which one was just right for Goldilocks? What should we do before we go into someone's house?"),
        Story(id: "pigs", title: "The Three Little Pigs", color: 0xE0559A, cover: 0, pages: [
            ["Once there were three little pigs.", "They each wanted to build a house."],
            ["The first little pig made a house of straw.", "That was quick!"],
            ["The second little pig made a house of sticks.", "That was quick too!"],
            ["The third little pig made a house of bricks.", "It took a long, long time."],
            ["Along came a wolf. Knock, knock, knock!", "“Little pig, little pig, let me come in!”"],
            ["“No, no! Not by the hair of my chinny chin chin!”", "“Then I'll huff, and I'll puff, and I'll blow your house in!”"],
            ["He huffed and he puffed.", "Whoosh! Down came the straw house.", "Whoosh! Down came the stick house."],
            ["The two little pigs ran to the brick house.", "“Come in! You are safe here.”"],
            ["The wolf huffed, and he puffed, and he huffed, and he puffed.", "But the brick house did not fall down!"],
            ["The wolf was all out of puff, so he went home.", "And the three little pigs danced and danced!"],
        ], talk: "Which house was the strongest? Can you huff and puff like the wolf?"),
        Story(id: "lion", title: "The Lion and the Mouse", color: 0xD98A00, cover: 7, pages: [
            ["A big lion was fast asleep."],
            ["A little mouse ran by.", "Oops! She ran right over his nose!"],
            ["The lion woke up.", "He put his big paw on the little mouse."],
            ["“Please let me go,” said the mouse.", "“One day, I will help you.”"],
            ["The lion laughed.", "“You are so little! But okay, you can go.”"],
            ["Then one day, the lion got stuck in some ropes.", "“Help! Help!” he called."],
            ["The little mouse heard him.", "Nibble, nibble, nibble!", "She bit right through the ropes."],
            ["The lion was free!", "“Thank you, little mouse. You are a good friend.”", "Even a little friend can be a big help."],
        ], talk: "How did the little mouse help the big lion? Who did you help today?"),
        Story(id: "hare", title: "The Hare and the Tortoise", color: 0x3FA34D, cover: 1, pages: [
            ["Once there was a hare who was very fast.", "And there was a tortoise who was very slow."],
            ["“You are so slow!” laughed the hare.", "“Let's have a race,” said the tortoise."],
            ["“Ready, set, go!” said the fox."],
            ["Zoom! The hare ran far, far ahead."],
            ["“I have lots of time,” said the hare.", "So he lay down and took a nap."],
            ["But the tortoise kept going.", "Step, step, step."],
            ["He walked right past the sleeping hare.", "Step, step, step."],
            ["The hare woke up. Oh no!", "He ran as fast as he could.", "But he was too late!"],
            ["The tortoise won the race!", "He was slow, but he never stopped.", "Hooray for the tortoise!"],
        ], talk: "Who won the race? Let's walk slowly like a tortoise, then run fast like a hare!"),
    ]
}

/// The stories, as books on a shelf.
struct Bookshelf: View {
    /// Story ids with a space after each.
    @AppStorage("storiesRead") private var read = ""
    @State private var open: Story?
    let top, bottom: CGFloat
    @Environment(\.page) private var shape

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                Text("Stories").font(.system(size: 30, weight: .heavy, design: .rounded)).foregroundStyle(Color(hex: 0x1F4E8C))
                    .accessibilityAddTraits(.isHeader)
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 18), count: shape == .wide ? 3 : 2), spacing: 22) {
                    ForEach(Story.all) { story in
                        Button { open = story } label: { book(story) }
                            .buttonStyle(Squish())
                            .accessibilityLabel(story.title)
                            .accessibilityValue(ids.contains(story.id) ? "Read" : "Not read yet")
                    }
                }
            }
            .frame(maxWidth: shape == .wide ? 760 : 520).padding(.horizontal, 20)
            .padding(.top, top).padding(.bottom, bottom + 110)
            .frame(maxWidth: .infinity)
        }
        .background(Color(hex: 0xD9E8FA)).ignoresSafeArea(edges: [.top, .bottom])
        .fullScreenCover(item: $open) { story in
            FitScreen {
                StoryView(story: story) { done in
                    if done, !ids.contains(story.id) { read += story.id + " " }
                    open = nil
                }
            }
        }
    }

    private var ids: [String] { read.split(separator: " ").map(String.init) }

    private func book(_ story: Story) -> some View {
        VStack(spacing: 0) {
            Picture(name: story.picture(story.cover)).aspectRatio(1, contentMode: .fit)
                .clipShape(RoundedRectangle(cornerRadius: 16)).padding([.top, .horizontal], 8)
            Text(story.title).font(.system(size: 18, weight: .heavy, design: .rounded)).foregroundStyle(.white)
                .multilineTextAlignment(.center).lineLimit(2).minimumScaleFactor(0.7)
                .padding(.horizontal, 8).frame(maxWidth: .infinity).frame(height: 58)
        }
        .background(Color(hex: story.color), in: RoundedRectangle(cornerRadius: 24))
        .overlay(alignment: .topTrailing) {
            if ids.contains(story.id) {
                Image(systemName: "star.fill").font(.system(size: 17, weight: .bold)).foregroundStyle(.white)
                    .frame(width: 36, height: 36).background(Color.sun, in: Circle())
                    .overlay(Circle().strokeBorder(.white, lineWidth: 3)).offset(x: 6, y: -6)
            }
        }
    }
}

/// One story: the cover, its pages, then "The end".
struct StoryView: View {
    let story: Story
    let close: (_ finished: Bool) -> Void
    /// 0 is the cover, and the step after the last page is the end.
    @State private var index: Int
    /// Pip reads each page out loud. Otherwise it's quiet, for a grown-up or child to read.
    @State private var aloud = true
    /// The sentence being read.
    @State private var current: Int?
    @State private var reading: Task<Void, Never>?
    /// Pip has read this page, so the arrow hops.
    @State private var heard = false
    @State private var goingBack = false
    @State private var turned = Date.distantPast
    @StateObject private var voice = Voice()
    @Environment(\.page) private var shape
    @Environment(\.accessibilityReduceMotion) private var still

    init(story: Story, startAt: Int = 0, close: @escaping (Bool) -> Void) {
        self.story = story; self.close = close
        _index = State(initialValue: startAt)
    }

    private var last: Int { story.pages.count + 1 }
    private var lines: [String] { index == 0 ? [story.title] : index == last ? [Story.end] : story.pages[index - 1] }

    var body: some View {
        ZStack {
            Color(hex: story.color).mix(.white, 0.72).ignoresSafeArea()
            VStack(spacing: 12) {
                HStack(spacing: 14) {
                    LeaveButton(what: "story") { quiet(); close(false) }
                    ProgressTrail(count: last + 1, index: index)
                }
                Group {
                    if index == 0 { cover } else if index == last { ending } else { page }
                }
                .id(index)
                .transition(.asymmetric(insertion: .move(edge: goingBack ? .leading : .trailing).combined(with: .opacity),
                                        removal: .move(edge: goingBack ? .trailing : .leading).combined(with: .opacity)))
                .frame(maxWidth: shape == .wide ? 1000 : 600, maxHeight: .infinity).frame(maxWidth: .infinity)
                if index > 0 { controls }
            }
            .padding(.horizontal, 20).padding(.bottom, 8)
        }
        .environmentObject(voice)
        .onAppear { start() }
        .onDisappear { quiet() }
    }

    // MARK: Pages

    private var cover: some View {
        let side = AnyLayout(shape == .wide ? AnyLayout(HStackLayout(spacing: 36)) : AnyLayout(VStackLayout(spacing: 22)))
        return side {
            picture(story.cover)
            VStack(spacing: 18) {
                Text(story.title).font(.system(size: 36, weight: .heavy, design: .rounded)).foregroundStyle(Color.ink)
                    .multilineTextAlignment(.center).minimumScaleFactor(0.6)
                choice("Read to me", "speaker.wave.2.fill", 0xF28C28) { aloud = true; turn(1) }
                choice("I'll read it", "book.fill", 0x2F9B46) { aloud = false; turn(1) }
            }
            .frame(maxWidth: 420).layoutPriority(1)
        }
    }

    private func choice(_ title: String, _ icon: String, _ color: UInt32, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: icon).font(.system(size: 26, weight: .heavy, design: .rounded)).foregroundStyle(.white)
                .frame(maxWidth: .infinity).frame(height: 74).crisp(Capsule(), fill: Color(hex: color))
        }
        .buttonStyle(Squish())
    }

    private var page: some View {
        let side = AnyLayout(shape == .wide ? AnyLayout(HStackLayout(spacing: 28)) : AnyLayout(VStackLayout(spacing: 14)))
        return side {
            picture(index - 1)
            VStack(spacing: 4) {
                ForEach(Array(lines.enumerated()), id: \.offset) { i, line in
                    Text(line)
                        .font(.system(size: 24, weight: .bold, design: .rounded)).foregroundStyle(Color.ink)
                        .multilineTextAlignment(.center).minimumScaleFactor(0.7)
                        .padding(.horizontal, 12).padding(.vertical, 6)
                        .background(current == i ? Color.sun : .clear, in: RoundedRectangle(cornerRadius: 16))
                        .contentShape(Rectangle())
                        .onTapGesture { voice.tap(.light); read([i]) }
                        .accessibilityHint("Tap to hear it")
                }
            }
            .animation(.easeInOut(duration: 0.2), value: current)
            .padding(10).frame(maxWidth: shape == .wide ? 440 : 600)
            .background(.white, in: RoundedRectangle(cornerRadius: 26))
            .layoutPriority(1)
        }
    }

    private var ending: some View {
        VStack(spacing: 18) {
            Pip(mood: .cheer, talking: voice.talking).frame(maxHeight: 270)
            Caption(text: Story.end) { read([0]) }
            VStack(alignment: .leading, spacing: 10) {
                Text("Talk about it").font(.system(size: 24, weight: .heavy, design: .rounded))
                Text(story.talk).font(.system(size: 19, weight: .medium, design: .rounded))
            }
            .foregroundStyle(Color.ink).padding(20).frame(maxWidth: 600, alignment: .leading)
            .background(.white, in: RoundedRectangle(cornerRadius: 26))
        }
        .frame(maxWidth: 600, maxHeight: .infinity)
        .overlay { Confetti().padding(-40) }
    }

    private func picture(_ page: Int) -> some View {
        Picture(name: story.picture(page)).aspectRatio(1, contentMode: .fit).modifier(Framed())
    }

    // MARK: Buttons

    private var controls: some View {
        ZStack {
            Button { turn(1) } label: {
                Image(systemName: index == last ? "checkmark" : "arrow.right")
                    .font(.system(size: 36, weight: .black)).foregroundStyle(.white)
                    .frame(width: 124, height: 76)
                    .background(Color(hex: 0x2F9B46), in: Capsule()).overlay(Capsule().strokeBorder(.white, lineWidth: 5))
            }
            .buttonStyle(Squish()).accessibilityLabel(index == last ? "Finish" : "Next")
            .scaleEffect(heard && !still ? 1.1 : 1)
            .animation(heard && !still ? .easeInOut(duration: 0.6).repeatForever(autoreverses: true) : .default, value: heard)
            HStack {
                small("arrow.left", "Back") { turn(-1) }
                Spacer()
                if index < last { small("speaker.wave.2.fill", "Read this page") { voice.tap(.light); read(Array(lines.indices)) } }
            }
        }
        .frame(height: 84)
    }

    private func small(_ icon: String, _ name: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon).font(.system(size: 24, weight: .black)).foregroundStyle(Color.ink)
                .frame(width: 64, height: 64).crisp(Circle()).contentShape(Circle())
        }
        .buttonStyle(Squish()).accessibilityLabel(name)
    }

    // MARK: Reading

    private func start() {
        if index == last { voice.tune(); read([0], after: 2.2) }
        else if index == 0 || aloud { read(Array(lines.indices), after: 0.7) }
    }

    /// Reads these sentences one after another, lighting each one up.
    private func read(_ which: [Int], after wait: Double = 0) {
        reading?.cancel()
        if wait == 0 { voice.stopAll() }
        let lines = lines
        reading = Task {
            if wait > 0 { try? await Task.sleep(for: .seconds(wait)) }
            for i in which {
                guard !Task.isCancelled else { return }
                current = i
                await voice.say(lines[i])
                guard !Task.isCancelled else { return }
                current = nil
                try? await Task.sleep(for: .seconds(0.3))
            }
            if !Task.isCancelled, index > 0 { heard = true }
        }
    }

    private func quiet() { reading?.cancel(); current = nil; voice.stopAll() }

    /// Quick extra taps from little fingers are ignored, so she never skips a page.
    private func turn(_ step: Int) {
        guard Date().timeIntervalSince(turned) > 0.7 else { return }
        turned = Date()
        quiet(); voice.tap()
        let to = index + step
        guard to <= last else { close(true); return }
        guard to >= 0 else { return }
        heard = false; goingBack = step < 0
        DispatchQueue.main.async {
            withAnimation(.spring(duration: 0.55, bounce: 0.2)) { index = to }
            start()
        }
    }
}
