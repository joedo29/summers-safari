import SwiftUI

/// Hands-on practice between the pages of a lesson. Nothing can be failed:
/// a wrong drop slides back with a kind word, and the arrow always comes in the end.
enum Game {
    /// Drag three pieces of food into the mouth, counting each one.
    case feed(ask: String, mouth: String, food: Food, sound: String?, end: String)
    /// A photo cut into four.
    case puzzle(ask: String, picture: String, end: String)
    /// One animal at a time: does it live in the sea or on the land?
    case sort(ask: String, animals: [SortAnimal], end: String)
    /// Hear an animal, then choose who it was.
    case listen(ask: String, rounds: [ListenRound], end: String)
    /// Slide an animal along a winding path with one finger.
    case path(ask: String, traveler: String, goal: String, bends: Double, color: Color, end: String)
}

struct SortAnimal {
    let name: String
    let sea: Bool
    var fact: String { "The \(name) lives \(sea ? "in the sea" : "on the land")." }
}
struct ListenRound { let animal, sound: String; let others: [String] }
enum Food { case meat, leaf }

extension Game {
    static let tryAnother = "Hmm, try another spot."
    static let fits = ["It fits!", "That's the spot!", "One more piece!"]
    static func count(_ n: Int, end: String) -> String { n == 3 ? "Three! \(end)" : ["One!", "Two!"][n - 1] }
    static func sorted(_ animals: [SortAnimal], upTo next: Int, end: String) -> String {
        next == animals.count ? end : "Yes! \(animals[next - 1].fact) Where does the \(animals[next].name) live?"
    }
    static func misplaced(_ animal: SortAnimal) -> String { "\(animal.fact) Try again!" }
    static func heard(_ rounds: [ListenRound], _ i: Int, end: String) -> String { "Yes, the \(rounds[i].animal)! " + (i + 1 == rounds.count ? end : "Listen again.") }
    static func misheard(_ round: ListenRound) -> String { "Listen one more time." }

    var ask: String {
        switch self {
        case .feed(let ask, _, _, _, _), .puzzle(let ask, _, _), .sort(let ask, _, _), .listen(let ask, _, _), .path(let ask, _, _, _, _, _): ask
        }
    }

    var lines: [String] {
        switch self {
        case .feed(_, _, _, _, let end): [ask] + (1...3).map { Game.count($0, end: end) }
        case .puzzle(_, _, let end): [ask, Game.tryAnother] + Game.fits + [end]
        case .sort(_, let animals, let end):
            [ask] + (1...animals.count).map { Game.sorted(animals, upTo: $0, end: end) } + animals.map(Game.misplaced)
        case .listen(_, let rounds, let end): [ask, Game.misheard(rounds[0])] + rounds.indices.map { Game.heard(rounds, $0, end: end) }
        case .path(_, _, _, _, _, let end): [ask, end]
        }
    }
}

/// Something to say. A new line replaces the one being spoken.
struct Line: Equatable {
    let text: String
    var finishes = false
    private let id = UUID()
    init(_ text: String, finishes: Bool = false) { self.text = text; self.finishes = finishes }
}

struct GamePage: View {
    let game: Game
    let done: () -> Void
    @EnvironmentObject private var voice: Voice
    @State private var line: Line?
    /// True once the instructions have been spoken.
    @State private var asked = false

    var body: some View {
        VStack(spacing: 12) {
            Caption(text: line?.text ?? game.ask, height: 118)
            GeometryReader { box in
                switch game {
                case .feed(_, let mouth, let food, let sound, let end): FeedGame(size: box.size, mouth: mouth, food: food, sound: sound, end: end, asked: asked, line: $line)
                case .puzzle(_, let picture, let end): PuzzleGame(size: box.size, picture: picture, end: end, asked: asked, line: $line)
                case .sort(_, let animals, let end): SortGame(size: box.size, animals: animals, end: end, asked: asked, line: $line)
                case .listen(_, let rounds, let end): ListenGame(size: box.size, rounds: rounds, end: end, asked: asked, line: $line)
                case .path(_, let traveler, let goal, let bends, let color, let end):
                    PathGame(size: box.size, traveler: traveler, goal: goal, bends: bends, color: color, end: end, asked: asked, line: $line)
                }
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

}

/// Lets a view be picked up and dropped. `drop` says whether it may stay; if not, it glides home.
private struct Draggable: ViewModifier {
    let home: CGPoint
    var restingScale: CGFloat = 1
    let drop: (CGPoint) -> Bool
    @EnvironmentObject private var voice: Voice
    @State private var offset = CGSize.zero
    @State private var held = false

    func body(content: Content) -> some View {
        content
            .scaleEffect(held ? 1.08 : restingScale)
            .shadow(color: .black.opacity(held ? 0.35 : 0), radius: 10, y: 8)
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
private struct HintHand: View {
    let from, to: CGPoint
    @State private var start = Date()
    @Environment(\.accessibilityReduceMotion) private var still

    var body: some View {
        TimelineView(.animation(paused: still)) { timeline in
            let p = still ? 0 : timeline.date.timeIntervalSince(start).truncatingRemainder(dividingBy: 2.6) / 2.6
            let move = min(1, max(0, (p - 0.15) / 0.6)), eased = move * move * (3 - 2 * move)
            Image(systemName: "hand.point.up.left.fill").font(.system(size: 54)).foregroundStyle(.white)
                .shadow(color: .black.opacity(0.6), radius: 5)
                .opacity(still ? 1 : p < 0.1 ? p * 10 : p > 0.85 ? max(0, (1 - p) / 0.15) : 1)
                .position(x: from.x + (to.x - from.x) * eased + 18, y: from.y + (to.y - from.y) * eased + 24)
        }
        .allowsHitTesting(false).accessibilityHidden(true)
        .zIndex(20)
    }
}

private func near(_ a: CGPoint, _ b: CGPoint, _ distance: CGFloat) -> Bool { hypot(a.x - b.x, a.y - b.y) < distance }

// MARK: - Counting

private struct FeedGame: View {
    let size: CGSize
    let mouth: String
    let food: Food
    let sound: String?
    let end: String
    let asked: Bool
    @Binding var line: Line?
    @EnvironmentObject private var voice: Voice
    @State private var eaten: Set<Int> = []
    @State private var bite = false

    var body: some View {
        let side = min(size.width, size.height - 130)
        let target = CGPoint(x: size.width / 2, y: side / 2)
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
            .position(x: size.width / 2, y: side - 38)
            ForEach(0..<3, id: \.self) { i in
                let home = CGPoint(x: size.width * (0.2 + 0.3 * Double(i)), y: side + 68)
                FoodPiece(food: food).frame(width: 104, height: 92)
                    .contentShape(Rectangle())
                    .scaleEffect(eaten.contains(i) ? 0.01 : 1).opacity(eaten.contains(i) ? 0 : 1)
                    .onTapGesture { feed(i) }
                    .modifier(Draggable(home: home) { p in
                        guard near(p, target, side * 0.48) else { return false }
                        feed(i); return true
                    })
                    .allowsHitTesting(!eaten.contains(i))
                    .accessibilityElement().accessibilityLabel(food == .meat ? "Meat" : "Leaf").accessibilityAddTraits(.isButton)
                    .accessibilityAction { feed(i) }
                    .accessibilityHidden(eaten.contains(i))
            }
            if asked, eaten.isEmpty { HintHand(from: CGPoint(x: size.width * 0.5, y: side + 60), to: target) }
        }
    }

    private func feed(_ i: Int) {
        guard !eaten.contains(i) else { return }
        voice.tap(.heavy)
        withAnimation(.spring(duration: 0.35, bounce: 0.5)) { _ = eaten.insert(i); bite = true }
        withAnimation(.spring(duration: 0.4, bounce: 0.5).delay(0.25)) { bite = false }
        let count = eaten.count
        if count == 3, let sound { voice.play(sound) }
        line = Line(Game.count(count, end: end), finishes: count == 3)
    }
}

private struct FoodPiece: View {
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
    let size: CGSize
    let picture, end: String
    let asked: Bool
    @Binding var line: Line?
    @EnvironmentObject private var voice: Voice
    @State private var placed: Set<Int> = []
    @State private var chosen: Int?
    @State private var tray = [0, 1, 2, 3].shuffled()
    private let traySize: CGFloat = 0.45

    var body: some View {
        // The tray needs half a piece of height below the board.
        let side = min(size.width, (size.height - 34) / (1 + traySize / 2)), half = side / 2
        let left = (size.width - side) / 2
        let spot = { (i: Int) in CGPoint(x: left + half * (CGFloat(i % 2) + 0.5), y: half * (CGFloat(i / 2) + 0.5)) }
        let home = { (i: Int) in CGPoint(x: size.width * (CGFloat(tray.firstIndex(of: i)!) + 0.5) / 4, y: side + 26 + half * traySize / 2) }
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
                .position(x: size.width / 2, y: half)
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
                    .onTapGesture { voice.tap(.light); chosen = i }
                    .modifier(Draggable(home: isPlaced ? spot(i) : home(i), restingScale: isPlaced ? 1 : traySize) { p in
                        _ = drop(i, at: p, spot: spot, half: half)
                        return false // Either way it glides to its current home.
                    })
                    .allowsHitTesting(!isPlaced)
                    .accessibilityElement().accessibilityLabel("Puzzle piece \(i + 1)")
                    .accessibilityAction { _ = drop(i, at: spot(i), spot: spot, half: half) }
            }
            if asked, placed.isEmpty { HintHand(from: home(tray[1]), to: spot(tray[1])) }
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
            voice.tap(.heavy)
            withAnimation(.spring(duration: 0.4, bounce: 0.4)) { _ = placed.insert(i) }
            let left = 4 - placed.count
            line = left == 0 ? Line(end, finishes: true) : Line(Game.fits[placed.count - 1])
            return true
        }
        if (0..<4).contains(where: { near(p, spot($0), half * 0.62) }) { line = Line(Game.tryAnother) }
        return false
    }
}

// MARK: - Sorting

private struct SortGame: View {
    let size: CGSize
    let animals: [SortAnimal]
    let end: String
    let asked: Bool
    @Binding var line: Line?
    @EnvironmentObject private var voice: Voice
    @State private var index = 0
    @State private var glow: Bool?

    var body: some View {
        let homeSize = min(size.height * 0.44, size.width * 0.6)
        let binW = (size.width - 14) / 2, binH = size.height - homeSize - 26
        let start = CGPoint(x: size.width / 2, y: homeSize / 2)
        let bin = { (sea: Bool) in CGPoint(x: sea ? binW / 2 : size.width - binW / 2, y: size.height - binH / 2) }
        ZStack {
            ForEach([true, false], id: \.self) { sea in
                Button { choose(sea) } label: { home(sea).frame(width: binW, height: binH) }
                    .buttonStyle(Squish())
                    .scaleEffect(glow == sea ? 1.06 : 1)
                    .position(bin(sea))
            }
            if index < animals.count {
                Picture(name: animals[index].name)
                    .clipShape(Circle()).overlay(Circle().strokeBorder(.white, lineWidth: 8))
                    .frame(width: homeSize, height: homeSize)
                    .contentShape(Circle())
                    .modifier(Draggable(home: start) { p in
                        guard p.y > size.height - binH - homeSize * 0.15 else { return false }
                        return choose(p.x < size.width / 2)
                    })
                    .id(index)
                    .transition(.asymmetric(insertion: .scale(scale: 0.1).combined(with: .opacity), removal: .scale(scale: 0.1).combined(with: .opacity)))
            }
            if asked, index == 0 { HintHand(from: start, to: bin(animals[0].sea)) }
        }
    }

    private func home(_ sea: Bool) -> some View {
        let here = animals.prefix(index).filter { $0.sea == sea }
        return VStack(spacing: 8) {
            Text(sea ? "Sea" : "Land").font(.system(size: 26, weight: .heavy, design: .rounded)).foregroundStyle(.white)
                .shadow(color: .black.opacity(0.3), radius: 2)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 56))], spacing: 6) {
                ForEach(here, id: \.name) { Picture(name: $0.name).clipShape(Circle()).frame(width: 58, height: 58).transition(.scale) }
            }
            Spacer(minLength: 0)
        }
        .padding(12)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            Canvas { g, s in
                g.fill(Path(CGRect(origin: .zero, size: s)), with: .color(Color(hex: sea ? 0x1679B8 : 0xA9D977)))
                if sea {
                    for row in 0..<3 {
                        var wave = Path()
                        let y = s.height * (0.5 + 0.18 * Double(row))
                        wave.move(to: CGPoint(x: 0, y: y))
                        for x in stride(from: 0.0, through: s.width, by: 4) { wave.addLine(to: CGPoint(x: x, y: y + sin(x / 11 + Double(row)) * 5)) }
                        g.stroke(wave, with: .color(.white.opacity(0.35)), lineWidth: 4)
                    }
                } else {
                    g.fill(Path(ellipseIn: CGRect(x: -s.width * 0.3, y: s.height * 0.66, width: s.width * 1.1, height: s.height)), with: .color(Color(hex: 0x6FB04A)))
                    g.fill(Path(ellipseIn: CGRect(x: s.width * 0.3, y: s.height * 0.76, width: s.width * 1.1, height: s.height)), with: .color(Color(hex: 0x569A38)))
                }
            }
        }
        .modifier(Framed())
        .contentShape(Rectangle())
    }

    @discardableResult
    private func choose(_ sea: Bool) -> Bool {
        guard index < animals.count else { return false }
        let animal = animals[index]
        let right = sea == animal.sea
        voice.tap(right ? .heavy : .light)
        // The right home swells a little, whichever she picked.
        withAnimation(.spring(duration: 0.3, bounce: 0.5)) { glow = animal.sea }
        withAnimation(.spring(duration: 0.4).delay(0.5)) { glow = nil }
        guard right else {
            line = Line(Game.misplaced(animal))
            return false
        }
        withAnimation(.spring(duration: 0.5, bounce: 0.3)) { index += 1 }
        line = Line(Game.sorted(animals, upTo: index, end: end), finishes: index == animals.count)
        return true
    }
}

// MARK: - Listening

private struct ListenGame: View {
    let size: CGSize
    let rounds: [ListenRound]
    let end: String
    let asked: Bool
    @Binding var line: Line?
    @EnvironmentObject private var voice: Voice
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
            Button { voice.hush(); plays += 1 } label: {
                Image(systemName: "speaker.wave.3.fill").font(.system(size: 44, weight: .bold)).foregroundStyle(.white)
                    .symbolEffect(.bounce, value: waves)
                    .frame(width: 130, height: 92)
                    .background(Color(hex: 0xF29A2E), in: Capsule())
                    .overlay(Capsule().strokeBorder(.white, lineWidth: 5))
            }
            .buttonStyle(Squish()).accessibilityLabel("Hear it again").disabled(!asked || found)
            ForEach(choices, id: \.self) { name in
                let right = name == round.animal
                Button { choose(name) } label: {
                    Picture(name: name).modifier(Framed())
                        .overlay { if found, right { RoundedRectangle(cornerRadius: 36).strokeBorder(Color(hex: 0x47B85A), lineWidth: 11) } }
                        .contentShape(Rectangle())
                }
                .buttonStyle(Squish())
                .opacity(wrong.contains(name) || (found && !right) ? 0.4 : 1)
                .scaleEffect(wrong.contains(name) ? 0.88 : 1)
                .disabled(!asked || found || wrong.contains(name))
            }
        }
        .frame(width: size.width, height: size.height)
        .onAppear { deal() }
        .onChange(of: asked) { plays += 1 }
        .task(id: plays) {
            guard plays > 0 else { return }
            while voice.talking, !Task.isCancelled { try? await Task.sleep(for: .milliseconds(80)) }
            try? await Task.sleep(for: .milliseconds(250))
            guard !Task.isCancelled else { return }
            waves += 1
            voice.play(rounds[index].sound)
        }
    }

    private func deal() { choices = ([rounds[index].animal] + rounds[index].others).shuffled() }

    private func choose(_ name: String) {
        guard !found, !wrong.contains(name) else { return }
        voice.stopAll()
        let right = name == rounds[index].animal
        voice.tap(right ? .heavy : .light)
        withAnimation(.spring(duration: 0.4, bounce: 0.4)) { if right { found = true } else { wrong.insert(name) } }
        guard right else { line = Line(Game.misheard(rounds[index])); plays += 1; return }
        let last = index + 1 == rounds.count
        line = Line(Game.heard(rounds, index, end: end), finishes: last)
        guard !last else { return }
        Task {
            // Leave the answer up while Pip names it.
            try? await Task.sleep(for: .milliseconds(300))
            while voice.talking { try? await Task.sleep(for: .milliseconds(80)) }
            try? await Task.sleep(for: .milliseconds(300))
            withAnimation(.spring(duration: 0.5)) { index += 1; found = false; wrong = []; deal() }
            plays += 1
        }
    }
}

// MARK: - Path

private struct PathGame: View {
    let size: CGSize
    let traveler, goal: String
    let bends: Double
    let color: Color
    let end: String
    let asked: Bool
    @Binding var line: Line?
    @EnvironmentObject private var voice: Voice
    @State private var progress = 0.0
    @State private var held = false

    private func point(_ u: Double) -> CGPoint {
        let margin = 52.0
        return CGPoint(x: size.width / 2 - cos(.pi * bends * u) * (size.width / 2 - margin),
                       y: margin + u * (size.height - 2 * margin))
    }
    /// Where the traveler stops, so it doesn't cover who it came to see.
    private var beside: CGPoint {
        let end = point(1)
        return CGPoint(x: end.x + (end.x < size.width / 2 ? 92 : -92), y: end.y)
    }
    private func trail(to end: Double) -> Path {
        Path { p in
            p.move(to: point(0))
            for i in 1...120 where Double(i) / 120 <= end { p.addLine(to: point(Double(i) / 120)) }
            p.addLine(to: point(end))
        }
    }

    var body: some View {
        ZStack {
            trail(to: 1).stroke(.white.opacity(0.9), style: StrokeStyle(lineWidth: 54, lineCap: .round, lineJoin: .round))
            trail(to: 1).stroke(Color.ink.opacity(0.35), style: StrokeStyle(lineWidth: 5, lineCap: .round, dash: [1, 17]))
            if progress > 0 { trail(to: progress).stroke(color, style: StrokeStyle(lineWidth: 40, lineCap: .round, lineJoin: .round)) }
            badge(goal, 104).scaleEffect(progress >= 1 ? 1.15 : 1).position(point(1))
            badge(traveler, 88)
                .scaleEffect(held ? 1.12 : 1)
                .position(progress < 1 ? point(progress) : beside)
                .gesture(
                    DragGesture(minimumDistance: 0, coordinateSpace: .named("game"))
                        .onChanged { g in
                            if !held { voice.tap(.light); withAnimation(.spring(duration: 0.2)) { held = true } }
                            follow(g.location)
                        }
                        .onEnded { _ in withAnimation(.spring(duration: 0.3)) { held = false } }
                )
                .allowsHitTesting(progress < 1)
                .accessibilityElement().accessibilityLabel(traveler).accessibilityHint("Moves along the path")
                .accessibilityAction { advance(to: progress + 0.25) }
            if asked, progress == 0, !held { HintHand(from: point(0), to: point(0.5 / bends)) }
        }
    }

    private func badge(_ name: String, _ side: CGFloat) -> some View {
        Picture(name: name).clipShape(Circle()).overlay(Circle().strokeBorder(.white, lineWidth: 6))
            .frame(width: side, height: side).contentShape(Circle())
            .shadow(color: .black.opacity(0.3), radius: 5, y: 3)
    }

    /// Moves to the nearest point just ahead, so cutting across a bend doesn't count.
    private func follow(_ finger: CGPoint) {
        let ahead = stride(from: progress, through: min(1, progress + 0.08), by: 0.004)
        guard let best = ahead.min(by: { gap($0, finger) < gap($1, finger) }), gap(best, finger) < 85 else { return }
        advance(to: best)
    }
    private func gap(_ u: Double, _ p: CGPoint) -> CGFloat { hypot(point(u).x - p.x, point(u).y - p.y) }

    private func advance(to u: Double) {
        guard progress < 1, u > progress else { return }
        if Int(u * 12) > Int(progress * 12) { voice.tap(.light) }
        progress = u
        if u > 0.95 {
            withAnimation(.spring(duration: 0.5, bounce: 0.5)) { progress = 1; held = false }
            voice.tap(.heavy)
            line = Line(end, finishes: true)
        }
    }
}
