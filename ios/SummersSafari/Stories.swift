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
        Story(id: "crow", title: "The Crow and the Pitcher", color: 0x4A5F8A, cover: 2, pages: [
            ["Once there was a crow who was very, very thirsty."],
            ["She looked here. She looked there.", "She could not find any water."],
            ["Then she saw a tall pitcher.", "“Water!” she said."],
            ["But the water was way down low.", "Her beak could not reach it."],
            ["The crow sat down to think.", "Think, think, think."],
            ["“I know!” she said.", "She picked up a little stone."],
            ["Plop! In went one stone.", "Plop! Plop! In went two more."],
            ["Up, up, up came the water!"],
            ["Now the crow could reach it.", "Sip, sip, sip. Ahh!", "What a clever crow!"],
        ], talk: "How did the crow get the water? Let's drop some toys in the bath and watch the water go up!"),
        Story(id: "mice", title: "The Town Mouse and the Country Mouse", color: 0x8A5CB8, cover: 0, pages: [
            ["Once there were two mice who were good friends.", "One lived in the country, and one lived in the town."],
            ["The country mouse had a cozy little nest.", "She ate corn and nuts."],
            ["The town mouse came to visit.", "“Come and see my big house!” she said."],
            ["So the two mice went to the town.", "Oh, the houses were so tall!"],
            ["There was cheese, and cake, and jam!", "“Yum!” said the country mouse."],
            ["Then they heard a sound.", "“Meow!” It was a cat!"],
            ["Quick, quick! The two mice hid in a little hole.", "Shh! They were safe."],
            ["“Thank you for the cake,” said the country mouse.", "“But I like my quiet home best.”"],
            ["So she went back to her cozy little nest.", "Home, sweet home. Good night, little mouse."],
        ], talk: "Where would you like to live, in the town or in the country? What do you love about our home?"),
        Story(id: "wind", title: "The Wind and the Sun", color: 0x2C8FC0, cover: 1, pages: [
            ["One day, the wind said to the sun, “I am the strongest!”"],
            ["“Let's play a game,” said the sun.", "“Do you see that boy in the red coat?”", "“Who can get him to take off his coat?”"],
            ["The wind went first.", "Whoosh! He blew and he blew."],
            ["“Brrr!” said the boy.", "He held his coat very, very tight."],
            ["The wind was all out of puff.", "“You try,” he said to the sun."],
            ["The sun smiled a big, warm smile."],
            ["“Oh, it is so nice and warm!” said the boy.", "And he took off his coat."],
            ["“You did it!” said the wind.", "“I was gentle,” said the sun.", "Being gentle can be very strong."],
        ], talk: "How did the sun help the boy feel warm? Show me a big windy blow, then a soft, gentle touch."),
        Story(id: "dog", title: "The Dog and His Bone", color: 0xC4553B, cover: 0, pages: [
            ["Once there was a dog who had a big, yummy bone."],
            ["He was so happy!", "He walked home with his bone in his mouth."],
            ["He came to a little bridge.", "Step, step, step."],
            ["He looked down at the water.", "There was another dog, with another bone!"],
            ["“I want that bone too!” he said.", "He opened his mouth. Woof!"],
            ["Splash! His bone fell into the water."],
            ["The other dog's bone was gone too!", "He was only looking at himself."],
            ["He went home, and his friend shared a bone with him.", "“Thank you,” said the dog.", "“One bone is just right for me.”"],
        ], talk: "Who was the dog in the water? Let's look in a mirror and wave hello!"),
        Story(id: "stork", title: "The Fox and the Stork", color: 0xE0791F, cover: 0, pages: [
            ["Once a fox asked a stork to come for dinner."],
            ["The fox put the soup on a flat plate.", "Slurp, slurp! He ate it all up."],
            ["But the stork had a long, long beak.", "She could not eat from a flat plate."],
            ["The next day, the stork asked the fox to come for dinner."],
            ["The stork put the soup in a tall jar.", "Sip, sip! Her long beak went right in."],
            ["But the fox could not reach the soup.", "His nose was too big!"],
            ["“Oh, now I see,” said the fox.", "“I am sorry I did not think of you.”"],
            ["So they had dinner together again.", "A plate for the fox, and a jar for the stork.", "And they both said, “Yum!”"],
        ], talk: "Why couldn't the stork eat from the plate? What can we share with a friend?"),
        Story(id: "goose", title: "The Goose and the Golden Eggs", color: 0xC98A00, cover: 1, pages: [
            ["Once a farmer had a big white goose."],
            ["One morning, he looked in her nest.", "Wow! A shiny golden egg!"],
            ["The next day, there was one more golden egg.", "One egg, every day."],
            ["But the farmer wanted more.", "“More eggs, please! More, more, more!”"],
            ["The poor goose was so tired.", "She could not make any more eggs."],
            ["“Oh dear,” said the farmer.", "“I am sorry, little goose. You need to rest.”"],
            ["He gave her a soft bed and a big hug.", "Sleep well, little goose."],
            ["In the morning, there was one golden egg.", "“Thank you!” said the farmer.", "“One is just enough.”"],
        ], talk: "What did the goose need when she was tired? What helps you feel better when you are tired?"),
        Story(id: "grapes", title: "The Fox and the Grapes", color: 0x7B4FB0, cover: 1, pages: [
            ["One sunny day, a hungry fox went for a walk."],
            ["He saw some big purple grapes.", "“Yum, yum!” he said."],
            ["But the grapes were way up high."],
            ["He jumped. Hop!", "He could not reach them."],
            ["He jumped again. Hop, hop, hop!", "He still could not reach them."],
            ["“I don't want them,” said the fox.", "“I think those grapes are yucky.”"],
            ["A little bird heard him.", "“They are not yucky. They are sweet! I can help you.”"],
            ["She dropped some grapes down to him.", "Munch, munch! They were so sweet!", "It is okay to ask for help."],
        ], talk: "Were the grapes really yucky? What can you say when something is too hard to reach?"),
        Story(id: "goats", title: "The Two Goats", color: 0x2E9C8F, cover: 7, pages: [
            ["Once there was a white goat who lived on a hill."],
            ["And there was a brown goat who lived on the other hill."],
            ["In the middle was a little bridge.", "It was very, very thin."],
            ["The white goat walked onto the bridge.", "Clip, clop, clip, clop!"],
            ["The brown goat walked onto the bridge too.", "“Let me go first!” “No, let me go first!”"],
            ["They pushed and they pushed.", "Uh-oh! Splash! They fell into the water."],
            ["The water was not deep, but they were all wet!", "“I am sorry,” said the white goat.", "“I am sorry too,” said the brown goat."],
            ["So they took turns.", "“You go first.” “Thank you! Now you go.”", "And the two goats were friends."],
        ], talk: "What happened when both goats wanted to go first? When do we take turns?"),
        Story(id: "jar", title: "The Boy and the Cookie Jar", color: 0x3E7CC9, cover: 0, pages: [
            ["Once there was a boy who loved cookies."],
            ["“May I have a cookie?” he asked.", "“Yes, you may,” said his mom."],
            ["He put his hand in the cookie jar.", "He took one, two, three, four, five cookies!"],
            ["But, oh no! His hand was stuck!"],
            ["He pulled and he pulled.", "His hand did not come out.", "“Help, Mommy, help!”"],
            ["“You have too many cookies,” said his mom.", "“Let go of some, and try again.”"],
            ["So he let go. Plop, plop, plop!", "And out came his hand, with one cookie."],
            ["He gave half to his mom, and he ate the other half.", "Yum! One cookie was just right."],
        ], talk: "Why was the boy's hand stuck? Make a big fist, then open your hand!"),
        Story(id: "frog", title: "The Frog and the Ox", color: 0x4C9A2A, cover: 0, pages: [
            ["Once there was a little green frog who lived by a pond."],
            ["One day, a great big ox came to drink.", "Slurp, slurp, slurp!"],
            ["“Wow! You are so big!” said the frog.", "“I want to be big too!”"],
            ["So she took a big breath. Puff!", "“Am I as big as you?”", "“Not yet,” said the ox."],
            ["She took a bigger breath. Puff, puff!", "“Am I big now?”", "“Not yet,” said the ox."],
            ["She puffed and she puffed.", "Then, whoosh! Out came all the air!"],
            ["“I cannot jump like you,” said the ox.", "“And I cannot sing like you.”"],
            ["Ribbit! The frog jumped up high.", "“I am little, and I am just right!”"],
        ], talk: "What can a little frog do that a big ox can't? What can you do all by yourself?"),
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
