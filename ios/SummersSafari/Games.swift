import SwiftUI

/// Hands-on practice between the pages of a lesson. Nothing can be failed:
/// a wrong try gets a kind word, and the arrow always comes in the end.
struct Game {
    let ask: String
    let kind: Kind
    let end: String
    init(_ ask: String, _ kind: Kind, _ end: String) { self.ask = ask; self.kind = kind; self.end = end }

    /// A picture is the name of a photo. A thing is the name of a cutout, or an emoji.
    enum Kind {
        /// Slide an animal along a winding path with one finger.
        case path(traveler: String, goal: String, bends: Double, color: UInt32)
        /// Slide something around a shape.
        case trace(Shape, traveler: String, color: UInt32)
        /// Drag three pieces of food into the mouth.
        case feed(mouth: String, food: String, sound: String?)
        /// A photo cut into four.
        case puzzle(picture: String)
        /// One at a time: which side does it belong on?
        case sort(Bin, Bin, [SortItem])
        /// Hear an animal, then choose who it was.
        case listen([ListenRound])
        /// Pop things as they float by.
        case pop([String], count: Int, bubbles: Bool)
        /// Someone is peeking out from behind one of four covers.
        case hide(String, behind: String)
        /// Turn over cards to find pairs.
        case memory([String])
        /// Drag each animal onto its shadow.
        case shadow([String])
        /// Join things that go together.
        case match([(String, String)])
        /// Rub a messy picture clean.
        case wipe(picture: String, Mess)
        /// Join the dots in number order.
        case dots(Shape, reveals: String)
        /// Small, medium, big.
        case order(String)
        /// Touch each one to count, then choose the number.
        case count(String, Int)
        /// Slide the catcher under falling things.
        case `catch`(String, with: String)
        /// Which one is different?
        case odd([(String, String)])
        /// What comes next in the row?
        case pattern([(row: [String], next: String)])
        /// Tap the lit drum to play a song.
        case music(Song, drum: String)
        /// Decorate a picture any way she likes.
        case sticker(picture: String, [String])
        /// Tap one stepping stone after another.
        case hop(String, on: String, to: String)
        /// Move a light through the dark to find who is there.
        case light([String])
        /// Tap until it opens.
        case hatch(String, inside: String)
        /// Lead an animal around to collect things.
        case gather(String, String)
        /// Pull things up out of the ground.
        case pull(String, Ground)
        /// Find the door with the right number.
        case doors([String], order: [Int])
        /// Change the top and the bottom until they match.
        case mix([String], target: String)
        /// Hold a button down to make something grow.
        case hold(from: String, to: String, button: String)
        /// Get up and move with the animal.
        case move(String, Motion)
        /// Touch all of one kind in a busy picture.
        case findAll(String, among: [String])
        /// Color an animal in with a finger.
        case paint(String)
        /// Look at what happened to a friend, then choose the face that goes with it.
        case feel([FeelRound])
        /// Tap an animal when it pops up.
        case peek(String, from: String)

        var name: String { String(String(describing: self).prefix { $0 != "(" }) }
    }

    enum Shape: String { case circle, square, triangle, star, heart, wave, zigzag, spiral, house, diamond, fish, moon, oval, rectangle, hexagon,
        letterA, letterB, letterC, letterD, letterE, letterF, letterG, letterH, letterI, letterJ, letterK, letterL,
        letterM, letterN, letterO, letterP, letterQ, letterR, letterS, letterT, letterU, letterV, letterW, letterX, letterY, letterZ }
    enum Mess { case mud, snow, fog, sand, dirt, suds }
    enum Ground { case soil, sand, leaves }
    enum Motion { case stomp, jump, sway, spin, stretch, waddle }
}

struct Bin { let label: String; let color: UInt32; var sea = false }
struct SortItem {
    let thing: String
    let first: Bool
    let fact, question: String
    static func sea(_ n: String) -> SortItem { .init(thing: n, first: true, fact: "The \(n) lives in the sea.", question: "Where does the \(n) live?") }
    static func land(_ n: String) -> SortItem { .init(thing: n, first: false, fact: "The \(n) lives on the land.", question: "Where does the \(n) live?") }
    static func item(_ thing: String, _ n: String, _ is_: String, first: Bool) -> SortItem {
        .init(thing: thing, first: first, fact: "The \(n) is \(is_).", question: "Where does the \(n) go?")
    }
}
extension SortItem {
    static func feels(_ face: String, first: Bool) -> SortItem {
        .init(thing: face, first: first, fact: "This bear is \(face).", question: "Where does this one go?")
    }
    static func starts(_ thing: String, _ n: String, _ letter: String, first: Bool) -> SortItem {
        .init(thing: thing, first: first, fact: "\(n.capitalized) starts with \(letter).", question: "Where does the \(n) go?")
    }
}
/// "Oh no! The ice cream fell down. How does the bunny feel?" The first round's question is the game's own.
struct FeelRound {
    let picture, who, feeling: String
    let others: [String]
    var ask = ""
}
struct ListenRound { let animal, sound: String; let others: [String] }

extension Game {
    static let tryAnother = "Hmm, try another spot."
    static let fits = ["It fits!", "That's the spot!", "One more piece!"]
    static let notThere = "Not there. Keep looking!"
    static let peekaboo = "Peekaboo! Look again."
    static let notSame = "Not the same. Try again!"
    static let same = "You found two!"
    static let together = "They go together!"
    static let lookAgain = "Look again!"
    static let different = "Yes, that one is different! Look again."
    static let rightNext = "Yes! What comes next here?"
    static let howMany = "How many?"
    static let countAgain = "Let's count them again."
    static let halfway = "That's half! Now the other half."
    static let numbers = ["One", "Two", "Three", "Four", "Five", "Six", "Seven", "Eight", "Nine", "Ten", "Eleven"]

    static func count(_ n: Int, of total: Int, end: String) -> String { "\(numbers[n - 1])!" + (n == total ? " \(end)" : "") }
    static func counting(_ total: Int, _ end: String) -> [String] { (1...total).map { count($0, of: total, end: end) } }
    static func sorted(_ items: [SortItem], upTo next: Int, end: String) -> String {
        next == items.count ? end : "Yes! \(items[next - 1].fact) \(items[next].question)"
    }
    static func misplaced(_ item: SortItem) -> String { "\(item.fact) Try again!" }
    static func heard(_ rounds: [ListenRound], _ i: Int, end: String) -> String { "Yes, the \(rounds[i].animal)! " + (i + 1 == rounds.count ? end : "Listen again.") }
    static func felt(_ rounds: [FeelRound], _ i: Int, end: String) -> String {
        "Yes! The \(rounds[i].who) feels \(rounds[i].feeling). " + (i + 1 == rounds.count ? end : rounds[i + 1].ask)
    }
    static func notFelt(_ round: FeelRound, _ face: String) -> String { "That's the \(face) face. Look at the \(round.who) again." }
    static let misheard = "Listen one more time."
    static func found(_ name: String) -> String { "You found the \(name)!" }
    static func door(_ n: Int) -> String { "Find number \(numbers[n - 1].lowercased())." }
    static func opened(_ name: String, next: Int?, end: String) -> String { "It's the \(name)! " + (next.map(door) ?? end) }

    /// Everything Pip can say in this game.
    var lines: [String] {
        let more: [String] = switch kind {
        case .path, .trace, .wipe, .sticker, .hatch, .hold, .move, .paint, .music: [end]
        case .feed, .gather, .pull, .hop, .catch, .peek:
            Game.counting(kind.total, end)
        case .pop(_, let n, _): Game.counting(n, end)
        case .findAll: [Game.lookAgain] + Game.counting(4, end)
        case .puzzle: [Game.tryAnother] + Game.fits + [end]
        case .sort(_, _, let items): (1...items.count).map { Game.sorted(items, upTo: $0, end: end) } + items.map(Game.misplaced)
        case .listen(let rounds): [Game.misheard] + rounds.indices.map { Game.heard(rounds, $0, end: end) }
        case .feel(let rounds): rounds.indices.flatMap { i in [Game.felt(rounds, i, end: end)] + rounds[i].others.map { Game.notFelt(rounds[i], $0) } }
        case .hide: [Game.notThere, Game.peekaboo, end]
        case .memory: [Game.same, Game.notSame, end]
        case .shadow: [Game.tryAnother] + Game.fits.prefix(2) + [end]
        case .match: [Game.tryAnother, Game.together, end]
        case .dots(let shape, _): (1..<shape.corners.count).map { Game.count($0, of: 99, end: end) } + (1...shape.corners.count).map(Game.door) + [end]
        case .order: [Game.tryAnother] + Game.fits.prefix(2) + [end]
        case .count(_, let n): (1...n).map { Game.count($0, of: 99, end: end) } + [Game.howMany, Game.countAgain, "\(Game.numbers[n - 1])! \(end)"]
        case .odd: [Game.lookAgain, Game.different, end]
        case .pattern: [Game.lookAgain, Game.rightNext, end]
        case .light(let names): names.dropLast().map(Game.found) + names.map { Game.found($0) + " " + end } + names.suffix(1).map(Game.found)
        case .doors(let behind, let order):
            order.map(Game.door) + order.indices.map { Game.opened(behind[order[$0] - 1], next: $0 + 1 < order.count ? order[$0 + 1] : nil, end: end) }
        case .mix: [Game.halfway, end]
        }
        return [ask] + more
    }
}

extension Game.Kind {
    var total: Int {
        switch self {
        case .feed, .pull: 3
        case .gather, .hop, .catch, .peek: 5
        default: 1
        }
    }
}

/// What every game needs: room to draw in, and a way to speak.
struct Kit {
    let size: CGSize
    /// True once the instructions have been spoken.
    let asked: Bool
    let end: String
    let voice: Voice
    /// Counts up when she asks for the instructions again.
    let replays: Int
    let speak: (Line) -> Void
    func say(_ text: String) { speak(Line(text)) }
    /// A new thing to do, which is what she hears from now on if she asks again.
    func ask(_ text: String) { speak(Line(text, asks: true)) }
    func finish(_ text: String? = nil) { speak(Line(text ?? end, finishes: true)) }
    func count(_ n: Int, of total: Int) { speak(Line(Game.count(n, of: total, end: end), finishes: n == total)) }
}

/// A cut-out animal, or an emoji.
struct Thing: View {
    let name: String
    init(_ name: String) { self.name = name }
    var body: some View {
        GeometryReader { box in
            let side = min(box.size.width, box.size.height)
            Group {
                if let letter = Picture.letter(name) { Glyph(letter: letter) }
                else if let image = Picture.load(name, from: ["Cutouts"]) { Image(uiImage: image).resizable().scaledToFit() }
                else if name == "meat" || name == "leaf" { FoodPiece(food: name == "leaf" ? .leaf : .meat) }
                else { Text(name).font(.system(size: side * 0.8)).fixedSize() }
            }
            .frame(width: box.size.width, height: box.size.height)
        }
        .accessibilityElement().accessibilityLabel(Picture.letter(name).map { "Letter \($0)" } ?? name)
    }
}
enum Food { case meat, leaf }

/// Something to say. A new line replaces the one being spoken.
struct Line: Equatable {
    let text: String
    var finishes = false
    var asks = false
    private let id = UUID()
    init(_ text: String, finishes: Bool = false, asks: Bool = false) { self.text = text; self.finishes = finishes; self.asks = asks }
}

struct GamePage: View {
    let game: Game
    let done: () -> Void
    @EnvironmentObject private var voice: Voice
    @State private var line: Line?
    /// True once the instructions have been spoken.
    @State private var asked = false
    /// What to do now. It starts as the game's instructions, and some games move on to another question.
    @State private var instruction: String?
    @State private var replays = 0

    var body: some View {
        VStack(spacing: 12) {
            Caption(text: line?.text ?? game.ask, height: 118, replay: replay)
            GeometryReader { box in
                GameBoard(kind: game.kind, kit: Kit(size: box.size, asked: asked, end: game.end, voice: voice, replays: replays) {
                    line = $0
                    if $0.asks { instruction = $0.text }
                })
            }
            .coordinateSpace(name: "game")
        }
        .task {
            try? await Task.sleep(for: .seconds(0.5))
            if !Task.isCancelled, line == nil { line = Line(game.ask) }
            // Nobody gets stuck.
            try? await Task.sleep(for: .seconds(40))
            if !Task.isCancelled { done() }
        }
        .task(id: line) {
            guard let line else { return }
            await voice.say(line.text)
            guard !Task.isCancelled else { return }
            asked = true
            if line.finishes { done() }
        }
    }

    /// Says what to do, even if Pip's last words were "Two!". Once she has finished, it repeats the ending.
    private func replay() {
        let ending = line?.finishes == true
        let words = ending ? line!.text : instruction ?? game.ask
        guard voice.saying != words else { return }
        voice.stopAll()
        line = Line(words, finishes: ending)
        if !ending { replays += 1 }
    }
}

private struct GameBoard: View {
    let kind: Game.Kind
    let kit: Kit
    var body: some View {
        switch kind {
        case .path(let who, let goal, let bends, let color): PathGame(kit: kit, traveler: who, goal: goal, route: .bends(bends), color: Color(hex: color))
        case .trace(let shape, let who, let color): PathGame(kit: kit, traveler: who, goal: nil, route: .shape(shape), color: Color(hex: color))
        case .feed(let mouth, let food, let sound): FeedGame(kit: kit, mouth: mouth, food: food, sound: sound)
        case .puzzle(let picture): PuzzleGame(kit: kit, picture: picture)
        case .sort(let a, let b, let items): SortGame(kit: kit, bins: [a, b], items: items)
        case .listen(let rounds): ListenGame(kit: kit, rounds: rounds)
        case .feel(let rounds): FeelGame(kit: kit, rounds: rounds)
        case .pop(let things, let n, let bubbles): PopGame(kit: kit, things: things, total: n, bubbles: bubbles)
        case .hide(let who, let cover): HideGame(kit: kit, who: who, cover: cover)
        case .memory(let names): MemoryGame(kit: kit, names: names)
        case .shadow(let names): MatchGame(kit: kit, pairs: names.map { ($0, $0) }, shadows: true)
        case .match(let pairs): MatchGame(kit: kit, pairs: pairs, shadows: false)
        case .wipe(let picture, let mess): WipeGame(kit: kit, picture: picture, mess: mess)
        case .dots(let shape, let reveals): DotsGame(kit: kit, shape: shape, reveals: reveals)
        case .order(let thing): OrderGame(kit: kit, thing: thing)
        case .count(let thing, let n): CountGame(kit: kit, thing: thing, total: n)
        case .catch(let thing, let catcher): CatchGame(kit: kit, thing: thing, catcher: catcher)
        case .odd(let rounds): OddGame(kit: kit, rounds: rounds)
        case .pattern(let rounds): PatternGame(kit: kit, rounds: rounds)
        case .music(let song, let drum): MusicGame(kit: kit, song: song, drum: drum)
        case .sticker(let picture, let stickers): StickerGame(kit: kit, picture: picture, stickers: stickers)
        case .hop(let who, let stone, let goal): HopGame(kit: kit, who: who, stone: stone, goal: goal)
        case .light(let names): LightGame(kit: kit, names: names)
        case .hatch(let shell, let inside): HatchGame(kit: kit, shell: shell, inside: inside)
        case .gather(let who, let thing): GatherGame(kit: kit, who: who, thing: thing)
        case .pull(let thing, let ground): PullGame(kit: kit, thing: thing, ground: ground)
        case .doors(let behind, let order): DoorsGame(kit: kit, behind: behind, order: order)
        case .mix(let names, let target): MixGame(kit: kit, names: names, target: target)
        case .hold(let from, let to, let button): HoldGame(kit: kit, from: from, to: to, button: button)
        case .move(let who, let motion): MoveGame(kit: kit, who: who, motion: motion)
        case .findAll(let target, let others): FindAllGame(kit: kit, target: target, others: others)
        case .paint(let who): PaintGame(kit: kit, who: who)
        case .peek(let who, let cover): PeekGame(kit: kit, who: who, cover: cover)
        }
    }
}

/// Lets a view be picked up and dropped. `drop` says whether it may stay; if not, it glides home.
struct Draggable: ViewModifier {
    let home: CGPoint
    var restingScale: CGFloat = 1
    let drop: (CGPoint) -> Bool
    @EnvironmentObject private var voice: Voice
    @State private var offset = CGSize.zero
    @State private var held = false

    func body(content: Content) -> some View {
        content
            .scaleEffect(held ? 1.14 : restingScale)
            .position(x: home.x + offset.width, y: home.y + offset.height)
            .zIndex(held ? 10 : 1)
            .gesture(
                DragGesture(minimumDistance: 4, coordinateSpace: .named("game"))
                    .onChanged { g in
                        if !held {
                            voice.tap(.light)
                            withAnimation(.spring(duration: 0.25)) { held = true }
                        }
                        offset = g.translation
                    }
                    .onEnded { g in
                        let stays = drop(CGPoint(x: home.x + g.translation.width, y: home.y + g.translation.height))
                        withAnimation(.spring(duration: 0.5, bounce: 0.35)) {
                            held = false
                            if !stays { offset = .zero }
                        }
                    }
            )
    }
}

/// A hand that shows the move until she has made it once.
struct HintHand: View {
    let from, to: CGPoint
    @State private var start = Date()
    @Environment(\.accessibilityReduceMotion) private var still

    var body: some View {
        TimelineView(.animation(paused: still)) { timeline in
            let p = still ? 0 : timeline.date.timeIntervalSince(start).truncatingRemainder(dividingBy: 2.6) / 2.6
            let move = min(1, max(0, (p - 0.15) / 0.6)), eased = move * move * (3 - 2 * move)
            Hand(symbol: "hand.point.up.left", size: 54)
                .opacity(still ? 1 : p < 0.1 ? p * 10 : p > 0.85 ? max(0, (1 - p) / 0.15) : 1)
                .position(x: from.x + (to.x - from.x) * eased + 18, y: from.y + (to.y - from.y) * eased + 24)
        }
        .allowsHitTesting(false).accessibilityHidden(true)
        .zIndex(20)
    }
}

func near(_ a: CGPoint, _ b: CGPoint, _ distance: CGFloat) -> Bool { hypot(a.x - b.x, a.y - b.y) < distance }

// MARK: - Counting

private struct FeedGame: View {
    let kit: Kit
    let mouth, food: String
    let sound: String?
    @State private var eaten: Set<Int> = []
    @State private var bite = false

    var body: some View {
        let side = min(kit.size.width, kit.size.height - 130)
        let target = CGPoint(x: kit.size.width / 2, y: side / 2)
        ZStack {
            Picture(name: mouth).modifier(Framed())
                .frame(width: side, height: side)
                .scaleEffect(bite ? 1.07 : 1)
                .position(target)
            // The numbers light up as she counts.
            HStack(spacing: 10) {
                ForEach(0..<3, id: \.self) { i in
                    Text("\(i + 1)").font(.system(size: 26, weight: .black, design: .rounded))
                        .foregroundStyle(i < eaten.count ? Color.ink : .white)
                        .frame(width: 46, height: 46)
                        .background(i < eaten.count ? Color.sun : Color.ink.opacity(0.45), in: Circle())
                        .scaleEffect(i == eaten.count - 1 ? 1.2 : 1)
                }
            }
            .position(x: kit.size.width / 2, y: side - 38)
            ForEach(0..<3, id: \.self) { i in
                let home = CGPoint(x: kit.size.width * (0.2 + 0.3 * Double(i)), y: side + 68)
                Thing(food).frame(width: 104, height: 92)
                    .contentShape(Rectangle())
                    .scaleEffect(eaten.contains(i) ? 0.01 : 1).opacity(eaten.contains(i) ? 0 : 1)
                    .onTapGesture { feed(i) }
                    .modifier(Draggable(home: home) { p in
                        guard near(p, target, side * 0.48) else { return false }
                        feed(i); return true
                    })
                    .allowsHitTesting(!eaten.contains(i))
                    .accessibilityElement().accessibilityLabel(food).accessibilityAddTraits(.isButton)
                    .accessibilityAction { feed(i) }
                    .accessibilityHidden(eaten.contains(i))
            }
            if kit.asked, eaten.isEmpty { HintHand(from: CGPoint(x: kit.size.width * 0.5, y: side + 60), to: target) }
        }
    }

    private func feed(_ i: Int) {
        guard !eaten.contains(i) else { return }
        kit.voice.tap(.heavy)
        withAnimation(.spring(duration: 0.35, bounce: 0.5)) { _ = eaten.insert(i); bite = true }
        withAnimation(.spring(duration: 0.4, bounce: 0.5).delay(0.25)) { bite = false }
        let count = eaten.count
        if count == 3, let sound { kit.voice.play(sound) }
        kit.count(count, of: 3)
    }
}

struct FoodPiece: View {
    let food: Food
    var body: some View {
        Canvas { g, size in
            let s = min(size.width / 120, size.height / 106)
            var c = g
            c.translateBy(x: (size.width - 120 * s) / 2, y: (size.height - 106 * s) / 2); c.scaleBy(x: s, y: s)
            if food == .leaf {
                c.fill("M10 92C6 40 40 8 112 10C114 70 78 104 28 88Z", 0x47A34F)
                c.stroke("M12 98C36 66 62 44 96 24M44 66L40 42M62 50L60 28M50 62L76 66M68 46L92 48", 0xBFE8A6, 5)
                return
            }
            c.fill("M16 48C14 16 50 2 78 12C108 22 118 52 104 74C92 96 64 92 50 98C28 106 10 84 16 48Z", 0xFFE3D3)
            c.fill("M26 50C24 26 52 14 76 22C100 30 106 54 95 69C84 84 62 81 48 87C32 93 22 74 26 50Z", 0xD9453F)
            c.stroke("M40 66C48 54 46 44 54 36M74 70C80 60 78 50 86 42", 0xF28B80, 5)
            c.dot(64, 50, 13, Color(hex: 0xFFF6EC)); c.dot(64, 50, 6, Color(hex: 0xE9C9B4))
        }
    }
}

// MARK: - Puzzle

private struct PuzzleGame: View {
    let kit: Kit
    let picture: String
    @State private var placed: Set<Int> = []
    @State private var chosen: Int?
    @State private var tray = [0, 1, 2, 3].shuffled()
    private let traySize: CGFloat = 0.45

    var body: some View {
        // The tray needs half a piece of height below the board.
        let side = min(kit.size.width, (kit.size.height - 34) / (1 + traySize / 2)), half = side / 2
        let left = (kit.size.width - side) / 2
        let spot = { (i: Int) in CGPoint(x: left + half * (CGFloat(i % 2) + 0.5), y: half * (CGFloat(i / 2) + 0.5)) }
        let home = { (i: Int) in CGPoint(x: kit.size.width * (CGFloat(tray.firstIndex(of: i)!) + 0.5) / 4, y: side + 26 + half * traySize / 2) }
        ZStack {
            // A faint picture shows where things go.
            Picture(name: picture).opacity(0.3).background(.white)
                .overlay {
                    Path { p in
                        p.move(to: CGPoint(x: half, y: 0)); p.addLine(to: CGPoint(x: half, y: side))
                        p.move(to: CGPoint(x: 0, y: half)); p.addLine(to: CGPoint(x: side, y: half))
                    }.stroke(Color.ink.opacity(0.5), style: StrokeStyle(lineWidth: 3, dash: [9, 7]))
                }
                .clipShape(RoundedRectangle(cornerRadius: 20))
                .frame(width: side, height: side)
                .position(x: kit.size.width / 2, y: half)
                .gesture(SpatialTapGesture(coordinateSpace: .named("game")).onEnded { tap in
                    // Tapping a piece and then its place works too.
                    guard let piece = chosen else { return }
                    _ = drop(piece, at: tap.location, spot: spot, half: half)
                })
            ForEach(0..<4, id: \.self) { i in
                let isPlaced = placed.contains(i)
                piece(i, side: side)
                    .overlay(RoundedRectangle(cornerRadius: isPlaced ? 4 : 18).strokeBorder(chosen == i ? Color.sun : .white, lineWidth: isPlaced ? 1.5 : 6))
                    .clipShape(RoundedRectangle(cornerRadius: isPlaced ? 4 : 18))
                    .onTapGesture { kit.voice.tap(.light); chosen = i }
                    .modifier(Draggable(home: isPlaced ? spot(i) : home(i), restingScale: isPlaced ? 1 : traySize) { p in
                        _ = drop(i, at: p, spot: spot, half: half)
                        return false // Either way it glides to its current home.
                    })
                    .allowsHitTesting(!isPlaced)
                    .accessibilityElement().accessibilityLabel("Puzzle piece \(i + 1)")
                    .accessibilityAction { _ = drop(i, at: spot(i), spot: spot, half: half) }
            }
            if kit.asked, placed.isEmpty { HintHand(from: home(tray[1]), to: spot(tray[1])) }
        }
    }

    private func piece(_ i: Int, side: CGFloat) -> some View {
        Picture(name: picture).frame(width: side, height: side)
            .offset(x: i % 2 == 0 ? side / 4 : -side / 4, y: i / 2 == 0 ? side / 4 : -side / 4)
            .frame(width: side / 2, height: side / 2).clipped()
            .contentShape(Rectangle())
    }

    private func drop(_ i: Int, at p: CGPoint, spot: (Int) -> CGPoint, half: CGFloat) -> Bool {
        chosen = nil
        if near(p, spot(i), half * 0.62) {
            kit.voice.tap(.heavy)
            withAnimation(.spring(duration: 0.4, bounce: 0.4)) { _ = placed.insert(i) }
            let left = 4 - placed.count
            left == 0 ? kit.finish() : kit.say(Game.fits[placed.count - 1])
            return true
        }
        if (0..<4).contains(where: { near(p, spot($0), half * 0.62) }) { kit.say(Game.tryAnother) }
        return false
    }
}

// MARK: - Sorting

private struct SortGame: View {
    let kit: Kit
    let bins: [Bin]
    let items: [SortItem]
    @State private var index = 0
    @State private var glow: Bool?

    var body: some View {
        let homeSize = min(kit.size.height * 0.44, kit.size.width * 0.6)
        let binW = (kit.size.width - 14) / 2, binH = kit.size.height - homeSize - 26
        let start = CGPoint(x: kit.size.width / 2, y: homeSize / 2)
        let bin = { (sea: Bool) in CGPoint(x: sea ? binW / 2 : kit.size.width - binW / 2, y: kit.size.height - binH / 2) }
        ZStack {
            ForEach([true, false], id: \.self) { sea in
                Button { choose(sea) } label: { home(sea).frame(width: binW, height: binH) }
                    .buttonStyle(Squish())
                    .scaleEffect(glow == sea ? 1.06 : 1)
                    .position(bin(sea))
            }
            if index < items.count {
                Thing(items[index].thing).padding(homeSize * 0.16)
                    .background(Color.cream, in: Circle()).overlay(Circle().strokeBorder(.white, lineWidth: 8))
                    .frame(width: homeSize, height: homeSize)
                    .contentShape(Circle())
                    .modifier(Draggable(home: start) { p in
                        guard p.y > kit.size.height - binH - homeSize * 0.15 else { return false }
                        return choose(p.x < kit.size.width / 2)
                    })
                    .id(index)
                    .transition(.asymmetric(insertion: .scale(scale: 0.1).combined(with: .opacity), removal: .scale(scale: 0.1).combined(with: .opacity)))
            }
            if kit.asked, index == 0 { HintHand(from: start, to: bin(items[0].first)) }
        }
    }

    private func home(_ sea: Bool) -> some View {
        let bin = bins[sea ? 0 : 1]
        let here = items.prefix(index).filter { $0.first == sea }
        return VStack(spacing: 8) {
            Text(bin.label).font(.system(size: bin.label.count == 1 ? 58 : 26, weight: .heavy, design: .rounded)).foregroundStyle(Color.ink)
                .padding(.horizontal, 18).padding(.vertical, 6).crisp(Capsule())
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 56))], spacing: 6) {
                ForEach(here, id: \.thing) { Thing($0.thing).frame(width: 58, height: 58).transition(.scale) }
            }
            Spacer(minLength: 0)
        }
        .padding(12)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            Canvas { g, s in
                g.fill(Path(CGRect(origin: .zero, size: s)), with: .color(Color(hex: bin.color)))
                if bin.sea {
                    for row in 0..<3 {
                        var wave = Path()
                        let y = s.height * (0.5 + 0.18 * Double(row))
                        wave.move(to: CGPoint(x: 0, y: y))
                        for x in stride(from: 0.0, through: s.width, by: 4) { wave.addLine(to: CGPoint(x: x, y: y + sin(x / 11 + Double(row)) * 5)) }
                        g.stroke(wave, with: .color(.white.opacity(0.35)), lineWidth: 4)
                    }
                } else {
                    g.fill(Path(ellipseIn: CGRect(x: -s.width * 0.3, y: s.height * 0.66, width: s.width * 1.1, height: s.height)), with: .color(.black.opacity(0.12)))
                    g.fill(Path(ellipseIn: CGRect(x: s.width * 0.3, y: s.height * 0.76, width: s.width * 1.1, height: s.height)), with: .color(.black.opacity(0.14)))
                }
            }
        }
        .modifier(Framed())
        .contentShape(Rectangle())
    }

    @discardableResult
    private func choose(_ sea: Bool) -> Bool {
        guard index < items.count else { return false }
        let item = items[index]
        let right = sea == item.first
        kit.voice.tap(right ? .heavy : .light)
        // The right home swells a little, whichever she picked.
        withAnimation(.spring(duration: 0.3, bounce: 0.5)) { glow = item.first }
        withAnimation(.spring(duration: 0.4).delay(0.5)) { glow = nil }
        guard right else {
            kit.say(Game.misplaced(item))
            return false
        }
        withAnimation(.spring(duration: 0.5, bounce: 0.3)) { index += 1 }
        kit.speak(Line(Game.sorted(items, upTo: index, end: kit.end), finishes: index == items.count, asks: index < items.count))
        return true
    }
}

// MARK: - Listening

private struct ListenGame: View {
    let kit: Kit
    let rounds: [ListenRound]
    @Environment(\.page) private var shape
    @State private var index = 0
    @State private var choices: [String] = []
    @State private var wrong: Set<String> = []
    @State private var found = false
    /// Counts up each time the sound should play once Pip has finished talking.
    @State private var plays = 0
    @State private var waves = 0

    var body: some View {
        let round = rounds[index]
        VStack(spacing: 14) {
            Button { kit.voice.hush(); plays += 1 } label: {
                Image(systemName: "speaker.wave.3.fill").font(.system(size: 44, weight: .bold)).foregroundStyle(.white)
                    .symbolEffect(.bounce, value: waves)
                    .frame(width: 130, height: 92)
                    .background(Color(hex: 0xF29A2E), in: Capsule())
                    .overlay(Capsule().strokeBorder(.white, lineWidth: 5))
            }
            .buttonStyle(Squish()).accessibilityLabel("Hear it again").disabled(!kit.asked || found)
            let row = shape == .phone ? AnyLayout(VStackLayout(spacing: 14)) : AnyLayout(HStackLayout(spacing: 22))
            row {
                ForEach(choices, id: \.self) { name in
                    let right = name == round.animal
                    Button { choose(name) } label: {
                        Picture(name: name).modifier(Framed())
                            .overlay { if found, right { RoundedRectangle(cornerRadius: 36).strokeBorder(Color(hex: 0x47B85A), lineWidth: 11) } }
                            .aspectRatio(shape == .phone ? nil : 1, contentMode: .fit)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(Squish())
                    .opacity(wrong.contains(name) || (found && !right) ? 0.4 : 1)
                    .scaleEffect(wrong.contains(name) ? 0.88 : 1)
                    .disabled(!kit.asked || found || wrong.contains(name))
                }
            }
            .frame(maxHeight: .infinity)
        }
        .frame(width: kit.size.width, height: kit.size.height)
        .onAppear { deal() }
        .onChange(of: kit.asked) { plays += 1 }
        .onChange(of: kit.replays) { if kit.asked, !found { plays += 1 } }
        .task(id: plays) {
            guard plays > 0 else { return }
            // Let Pip start talking first.
            try? await Task.sleep(for: .milliseconds(150))
            while kit.voice.talking, !Task.isCancelled { try? await Task.sleep(for: .milliseconds(80)) }
            try? await Task.sleep(for: .milliseconds(250))
            guard !Task.isCancelled else { return }
            waves += 1
            kit.voice.play(rounds[index].sound)
        }
    }

    private func deal() { choices = ([rounds[index].animal] + rounds[index].others).shuffled() }

    private func choose(_ name: String) {
        guard !found, !wrong.contains(name) else { return }
        kit.voice.stopAll()
        let right = name == rounds[index].animal
        kit.voice.tap(right ? .heavy : .light)
        withAnimation(.spring(duration: 0.4, bounce: 0.4)) { if right { found = true } else { wrong.insert(name) } }
        guard right else { kit.say(Game.misheard); plays += 1; return }
        let last = index + 1 == rounds.count
        kit.speak(Line(Game.heard(rounds, index, end: kit.end), finishes: last))
        guard !last else { return }
        Task {
            // Leave the answer up while Pip names it.
            try? await Task.sleep(for: .milliseconds(300))
            while kit.voice.talking { try? await Task.sleep(for: .milliseconds(80)) }
            try? await Task.sleep(for: .milliseconds(300))
            withAnimation(.spring(duration: 0.5)) { index += 1; found = false; wrong = []; deal() }
            plays += 1
        }
    }
}

// MARK: - Path

private struct PathGame: View {
    let kit: Kit
    let traveler: String
    let goal: String?
    let route: Route
    let color: Color
    @State private var progress = 0.0
    @State private var held = false

    enum Route { case bends(Double), shape(Game.Shape) }
    private var hintTo: Double { if case .bends(let n) = route { 0.5 / n } else { 0.2 } }

    private func point(_ u: Double) -> CGPoint {
        let margin = 52.0
        switch route {
        case .bends(let bends):
            return CGPoint(x: kit.size.width / 2 - cos(.pi * bends * u) * (kit.size.width / 2 - margin),
                           y: margin + u * (kit.size.height - 2 * margin))
        case .shape(let shape):
            let p = shape.point(u), side = min(kit.size.width, kit.size.height) - 2 * margin
            return CGPoint(x: kit.size.width / 2 + (p.x - 0.5) * side, y: kit.size.height / 2 + (p.y - 0.5) * side)
        }
    }
    /// The parts to draw without lifting. Only some letters have more than one.
    private var strokes: [ClosedRange<Double>] { if case .shape(let shape) = route { shape.strokes } else { [0...1] } }
    /// Where the traveler stops, so it doesn't cover who it came to see.
    private var beside: CGPoint {
        let end = point(1)
        guard goal != nil else { return end }
        return CGPoint(x: end.x + (end.x < kit.size.width / 2 ? 92 : -92), y: end.y)
    }
    private func trail(to end: Double) -> Path {
        Path { p in
            for s in strokes where s.lowerBound < end || s.lowerBound == 0 {
                let stop = min(end, s.upperBound)
                p.move(to: point(s.lowerBound + 1e-6))
                for i in 1...120 where Double(i) / 120 > s.lowerBound && Double(i) / 120 < stop { p.addLine(to: point(Double(i) / 120)) }
                p.addLine(to: point(stop))
            }
        }
    }

    var body: some View {
        ZStack {
            trail(to: 1).stroke(.white.opacity(0.9), style: StrokeStyle(lineWidth: 54, lineCap: .round, lineJoin: .round))
            trail(to: 1).stroke(Color.ink.opacity(0.35), style: StrokeStyle(lineWidth: 5, lineCap: .round, dash: [1, 17]))
            if progress > 0 { trail(to: progress).stroke(color, style: StrokeStyle(lineWidth: 40, lineCap: .round, lineJoin: .round)) }
            if let goal { badge(goal, 104).scaleEffect(progress >= 1 ? 1.15 : 1).position(point(1)) }
            badge(traveler, 88)
                .scaleEffect(held ? 1.12 : 1)
                .position(progress < 1 ? point(progress) : beside)
                .gesture(
                    DragGesture(minimumDistance: 0, coordinateSpace: .named("game"))
                        .onChanged { g in
                            if !held { kit.voice.tap(.light); withAnimation(.spring(duration: 0.2)) { held = true } }
                            follow(g.location)
                        }
                        .onEnded { _ in withAnimation(.spring(duration: 0.3)) { held = false } }
                )
                .allowsHitTesting(progress < 1)
                .accessibilityElement().accessibilityLabel(traveler).accessibilityHint("Moves along the path")
                .accessibilityAction { advance(to: progress + 0.25) }
            if kit.asked, progress == 0, !held { HintHand(from: point(0), to: point(hintTo)) }
        }
    }

    private func badge(_ name: String, _ side: CGFloat) -> some View {
        Group { if Picture.load(name) != nil, goal != nil { Picture(name: name) } else { Thing(name).padding(side * 0.12).background(Color.cream) } }
            .clipShape(Circle()).overlay(Circle().strokeBorder(.white, lineWidth: 6))
            .frame(width: side, height: side).contentShape(Circle())
    }

    /// Moves to the nearest point just ahead, so cutting across a bend doesn't count.
    private func follow(_ finger: CGPoint) {
        // It never runs on into the next stroke by itself.
        let stop = strokes.first { progress < $0.upperBound }?.upperBound ?? 1
        let ahead = stride(from: progress, through: min(stop, progress + 0.08), by: 0.004)
        guard let best = ahead.min(by: { gap($0, finger) < gap($1, finger) }), gap(best, finger) < 85 else { return }
        advance(to: best)
    }
    private func gap(_ u: Double, _ p: CGPoint) -> CGFloat { hypot(point(u).x - p.x, point(u).y - p.y) }

    private func advance(to u: Double) {
        guard progress < 1, u > progress else { return }
        if Int(u * 12) > Int(progress * 12) { kit.voice.tap(.light) }
        progress = u
        // At the end of a stroke, it jumps to where the next one starts.
        if let s = strokes.first(where: { u <= $0.upperBound }), s.upperBound < 1, s.upperBound - u < 0.02 {
            kit.voice.tap(.heavy)
            withAnimation(.spring(duration: 0.35)) { progress = s.upperBound + 1e-6 }
        }
        if u > 0.95 {
            withAnimation(.spring(duration: 0.5, bounce: 0.5)) { progress = 1; held = false }
            kit.voice.tap(.heavy)
            kit.finish()
        }
    }
}
