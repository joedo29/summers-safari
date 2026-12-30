import SwiftUI

// Games played by tapping, choosing, holding or moving your own body.

private func rest(_ seconds: Double) async { try? await Task.sleep(for: .seconds(seconds)) }

/// Waits until Pip has finished, so a new round doesn't cut off the praise.
@MainActor private func quiet(_ voice: Voice) async {
    await rest(0.3)
    while voice.talking, !Task.isCancelled { await rest(0.08) }
    await rest(0.25)
}

private extension View {
    func tile(_ color: Color = .cream) -> some View {
        background(color, in: RoundedRectangle(cornerRadius: 28)).overlay(RoundedRectangle(cornerRadius: 28).strokeBorder(.white, lineWidth: 5))
    }
}

/// A pointing hand that taps, for games with nothing to drag.
private struct TapHint: View {
    @State private var down = false
    var body: some View {
        Hand(symbol: "hand.tap", size: 50)
            .scaleEffect(down ? 0.82 : 1.1).onAppear { withAnimation(.easeInOut(duration: 0.6).repeatForever()) { down = true } }
            .allowsHitTesting(false).accessibilityHidden(true)
    }
}

// MARK: - Popping

struct PopGame: View {
    let kit: Kit
    let things: [String]
    let total: Int
    let bubbles: Bool
    @State private var start = Date()
    @State private var popped: Set<Int> = []
    @Environment(\.accessibilityReduceMotion) private var still

    var body: some View {
        let w = kit.size.width, h = kit.size.height
        TimelineView(.animation(paused: still)) { timeline in
            let t = still ? 3 : timeline.date.timeIntervalSince(start)
            ZStack {
                ForEach(0..<total, id: \.self) { i in
                    let d = Double(i), p = (t / (9 + Double(i % 3) * 1.6) + d * 0.618).truncatingRemainder(dividingBy: 1)
                    let lane = (Double((i * 2) % total) + 0.5) / Double(total)
                    Button { pop(i) } label: {
                        Thing(things[i % things.count]).padding(bubbles ? 18 : 2)
                            .background { if bubbles { Bubble() } }
                            .frame(width: 104, height: 104).contentShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .scaleEffect(popped.contains(i) ? 1.7 : 1).opacity(popped.contains(i) ? 0 : 1)
                    .allowsHitTesting(!popped.contains(i)).accessibilityHidden(popped.contains(i))
                    .position(x: 52 + lane * (w - 104) + sin(t * 1.1 + d * 2) * 12, y: (h + 110) * (1 - p) - 55)
                }
            }
        }
        .clipped()
    }

    private func pop(_ i: Int) {
        guard !popped.contains(i) else { return }
        kit.voice.tap(.heavy)
        withAnimation(.easeOut(duration: 0.25)) { _ = popped.insert(i) }
        kit.count(popped.count, of: total)
    }
}

private struct Bubble: View {
    var body: some View {
        Circle().fill(.white.opacity(0.28)).overlay(Circle().strokeBorder(.white.opacity(0.9), lineWidth: 4))
            .overlay(alignment: .topLeading) { Circle().fill(.white.opacity(0.9)).frame(width: 14, height: 14).offset(x: 24, y: 18) }
    }
}

// MARK: - Peekaboo

struct HideGame: View {
    let kit: Kit
    let who, cover: String
    @State private var round = 0
    @State private var at = Int.random(in: 0..<4)
    @State private var empty: Set<Int> = []
    @State private var found = false

    var body: some View {
        let cell = min(kit.size.width / 2, kit.size.height / 2)
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 0), GridItem(.flexible(), spacing: 0)], spacing: 0) {
            ForEach(0..<4, id: \.self) { i in
                Button { look(i) } label: {
                    ZStack {
                        // A little of the animal shows, so this is looking, not guessing.
                        if i == at { Thing(who).frame(width: cell * 0.66, height: cell * 0.66).offset(x: found ? 0 : cell * 0.17, y: found ? 0 : -cell * 0.17).scaleEffect(found ? 1.25 : 1) }
                        Thing(cover).frame(width: cell * 0.86, height: cell * 0.86).offset(y: cell * 0.06)
                            .offset(y: i == at && found ? cell * 0.5 : 0).opacity(i == at && found ? 0 : empty.contains(i) ? 0.35 : 1)
                            .rotationEffect(.degrees(empty.contains(i) ? 8 : 0))
                    }
                    .frame(width: cell, height: cell).contentShape(Rectangle())
                }
                .buttonStyle(Squish()).disabled(!kit.asked || found || empty.contains(i))
            }
        }
        .frame(width: kit.size.width, height: kit.size.height)
    }

    private func look(_ i: Int) {
        guard !found else { return }
        guard i == at else { withAnimation(.spring(duration: 0.4, bounce: 0.6)) { _ = empty.insert(i) }; kit.voice.tap(.light); kit.say(Game.notThere); return }
        kit.voice.tap(.heavy)
        withAnimation(.spring(duration: 0.5, bounce: 0.5)) { found = true }
        guard round < 2 else { kit.finish(); return }
        kit.say(Game.peekaboo)
        Task {
            await quiet(kit.voice)
            withAnimation(.spring(duration: 0.5)) { found = false; empty = []; round += 1; at = (at + Int.random(in: 1...3)) % 4 }
        }
    }
}

// MARK: - Pairs

struct MemoryGame: View {
    let kit: Kit
    let names: [String]
    @State private var cards: [String] = []
    @State private var open: [Int] = []
    @State private var done: Set<Int> = []

    var body: some View {
        let side = min((kit.size.width - 12) / 2, (kit.size.height - 24) / 3)
        LazyVGrid(columns: [GridItem(.fixed(side), spacing: 12), GridItem(.fixed(side))], spacing: 12) {
            ForEach(cards.indices, id: \.self) { i in
                // All face up until she has heard what to do.
                let up = !kit.asked || open.contains(i) || done.contains(i)
                Button { turn(i) } label: {
                    ZStack {
                        Image(systemName: "pawprint.fill").font(.system(size: 44)).foregroundStyle(.white)
                            .frame(width: side, height: side).tile(Color(hex: 0xF29A2E)).opacity(up ? 0 : 1)
                        Thing(cards[i]).padding(12).frame(width: side, height: side).tile().opacity(up ? 1 : 0)
                            .rotation3DEffect(.degrees(180), axis: (0, 1, 0))
                    }
                    .rotation3DEffect(.degrees(up ? 180 : 0), axis: (0, 1, 0))
                    .animation(.spring(duration: 0.5), value: up)
                }
                .buttonStyle(Squish()).opacity(done.contains(i) ? 0.75 : 1)
                .accessibilityLabel(up ? cards[i] : "Card \(i + 1)")
            }
        }
        .frame(width: kit.size.width, height: kit.size.height)
        .onAppear { if cards.isEmpty { cards = (names + names).shuffled() } }
    }

    private func turn(_ i: Int) {
        guard kit.asked, open.count < 2, !open.contains(i), !done.contains(i) else { return }
        kit.voice.tap(.light)
        open.append(i)
        guard open.count == 2 else { return }
        if cards[open[0]] == cards[open[1]] {
            kit.voice.tap(.heavy)
            done.formUnion(open); open = []
            done.count == cards.count ? kit.finish() : kit.say(Game.same)
        } else {
            kit.say(Game.notSame)
            Task { await rest(1.3); open = [] }
        }
    }
}

// MARK: - Join the dots

struct DotsGame: View {
    let kit: Kit
    let shape: Game.Shape
    let reveals: String
    @State private var next = 0

    var body: some View {
        let side = min(kit.size.width, kit.size.height) - 76, dots = shape.corners, done = next == dots.count
        let at = { (p: CGPoint) in CGPoint(x: kit.size.width / 2 + (p.x - 0.5) * side, y: kit.size.height / 2 + (p.y - 0.5) * side) }
        ZStack {
            RoundedRectangle(cornerRadius: 36).fill(.white.opacity(0.5))
            Path { p in
                for (i, d) in dots.prefix(next).enumerated() { i == 0 ? p.move(to: at(d)) : p.addLine(to: at(d)) }
                if done { p.closeSubpath() }
            }
            .stroke(Color(hex: 0xF29A2E), style: StrokeStyle(lineWidth: 13, lineCap: .round, lineJoin: .round))
            Thing(reveals).frame(width: side * 0.52, height: side * 0.52).scaleEffect(done ? 1 : 0.01).opacity(done ? 1 : 0)
            ForEach(dots.indices, id: \.self) { i in
                Button { join(i) } label: {
                    Text("\(i + 1)").font(.system(size: 32, weight: .black, design: .rounded)).foregroundStyle(Color.ink)
                        .frame(width: 66, height: 66).background(i < next ? Color.sun : .white, in: Circle())
                        .overlay(Circle().strokeBorder(i == next ? Color(hex: 0xF29A2E) : .white, lineWidth: 6))
                }
                .buttonStyle(Squish()).position(at(dots[i]))
            }
            if kit.asked, next == 0 { TapHint().position(x: at(dots[0]).x + 34, y: at(dots[0]).y + 36) }
        }
    }

    private func join(_ i: Int) {
        guard next < shape.corners.count, i >= next else { return }
        guard i == next else { kit.voice.tap(.light); kit.say(Game.door(next + 1)); return }
        kit.voice.tap(.heavy)
        withAnimation(.spring(duration: 0.5, bounce: 0.3)) { next += 1 }
        next == shape.corners.count ? kit.finish() : kit.say(Game.count(next, of: 99, end: ""))
    }
}

// MARK: - Counting

struct CountGame: View {
    let kit: Kit
    let thing: String
    let total: Int
    @State private var counted: [Int] = []
    @State private var wrong: Set<Int> = []
    @State private var won = false
    private var spots: [(Double, Double)] {
        total <= 5 ? [(0.2, 0.16), (0.78, 0.2), (0.5, 0.45), (0.18, 0.76), (0.8, 0.78)]
            : [(0.17, 0.1), (0.5, 0.08), (0.83, 0.1), (0.3, 0.31), (0.7, 0.31), (0.15, 0.53), (0.5, 0.53), (0.85, 0.53), (0.3, 0.76), (0.7, 0.76)]
    }

    var body: some View {
        let w = kit.size.width, h = kit.size.height - 100, all = counted.count == total, side = min(w, h) * (total <= 5 ? 0.32 : 0.2)
        ZStack {
            ForEach(0..<total, id: \.self) { i in
                let number = counted.firstIndex(of: i)
                Button { touch(i) } label: {
                    Thing(thing).frame(width: side, height: side)
                        .overlay(alignment: .topTrailing) {
                            if let number {
                                Text("\(number + 1)").font(.system(size: 26, weight: .black, design: .rounded)).foregroundStyle(Color.ink)
                                    .frame(width: 44, height: 44).background(Color.sun, in: Circle()).transition(.scale)
                            }
                        }
                        .contentShape(Rectangle())
                }
                .buttonStyle(Squish()).scaleEffect(number == counted.count - 1 && !all ? 1.12 : 1)
                .position(x: spots[i].0 * w, y: spots[i].1 * h)
            }
            if all {
                HStack(spacing: 16) {
                    ForEach([total - 1, total, total + 1], id: \.self) { n in
                        Button { answer(n) } label: {
                            Text("\(n)").font(.system(size: 44, weight: .black, design: .rounded)).foregroundStyle(Color.ink)
                                .frame(width: 92, height: 80).tile(won && n == total ? Color.sun : .white)
                        }
                        .buttonStyle(Squish()).opacity(wrong.contains(n) ? 0.35 : 1).disabled(won || wrong.contains(n))
                    }
                }
                .position(x: w / 2, y: h + 52).transition(.move(edge: .bottom).combined(with: .opacity))
            } else if kit.asked, counted.isEmpty { TapHint().position(x: spots[0].0 * w + 24, y: spots[0].1 * h + 40) }
        }
    }

    private func touch(_ i: Int) {
        guard !counted.contains(i) else { return }
        kit.voice.tap(.medium)
        withAnimation(.spring(duration: 0.4, bounce: 0.5)) { counted.append(i) }
        guard counted.count == total else { kit.say(Game.count(counted.count, of: 99, end: "")); return }
        kit.say(Game.count(total, of: 99, end: ""))
        Task { await quiet(kit.voice); if !won { kit.ask(Game.howMany) } }
    }

    private func answer(_ n: Int) {
        if n == total { won = true; kit.voice.tap(.heavy); kit.finish("\(Game.numbers[n - 1])! \(kit.end)") }
        else { wrong.insert(n); kit.voice.tap(.light); kit.say(Game.countAgain) }
    }
}

// MARK: - Which is different, and what comes next

struct OddGame: View {
    let kit: Kit
    let rounds: [(String, String)]
    @State private var index = 0
    @State private var odd = Int.random(in: 0..<4)
    @State private var wrong: Set<Int> = []
    @State private var found = false

    var body: some View {
        let side = min((kit.size.width - 14) / 2, (kit.size.height - 14) / 2)
        LazyVGrid(columns: [GridItem(.fixed(side), spacing: 14), GridItem(.fixed(side))], spacing: 14) {
            ForEach(0..<4, id: \.self) { i in
                Button { choose(i) } label: {
                    Thing(i == odd ? rounds[index].1 : rounds[index].0).padding(16).frame(width: side, height: side)
                        .tile(found && i == odd ? Color.sun : .cream)
                }
                .buttonStyle(Squish()).opacity(wrong.contains(i) ? 0.4 : 1).scaleEffect(found && i == odd ? 1.06 : 1)
                .disabled(!kit.asked || found || wrong.contains(i))
            }
        }
        .frame(width: kit.size.width, height: kit.size.height)
    }

    private func choose(_ i: Int) {
        guard !found else { return }
        guard i == odd else { wrong.insert(i); kit.voice.tap(.light); kit.say(Game.lookAgain); return }
        kit.voice.tap(.heavy)
        withAnimation(.spring(duration: 0.4, bounce: 0.5)) { found = true }
        guard index + 1 < rounds.count else { kit.finish(); return }
        kit.say(Game.different)
        Task {
            await quiet(kit.voice)
            withAnimation(.spring(duration: 0.5)) { index += 1; odd = Int.random(in: 0..<4); wrong = []; found = false }
        }
    }
}

struct PatternGame: View {
    let kit: Kit
    let rounds: [(row: [String], next: String)]
    @State private var index = 0
    @State private var found = false
    @State private var wrong: Set<String> = []

    var body: some View {
        let round = rounds[index], n = CGFloat(round.row.count + 1), side = min(76, (kit.size.width - 6 * n) / n)
        let choices = Array(Set(round.row)).sorted()
        VStack(spacing: 40) {
            HStack(spacing: 6) {
                ForEach(round.row.indices, id: \.self) { i in Thing(round.row[i]).frame(width: side, height: side) }
                Group {
                    if found { Thing(round.next).transition(.scale) }
                    else { Text("?").font(.system(size: 34, weight: .black, design: .rounded)).foregroundStyle(Color.ink) }
                }
                .frame(width: side, height: side)
                .background(Color.sun.opacity(found ? 0.6 : 0.9), in: RoundedRectangle(cornerRadius: 16))
            }
            .padding(.vertical, 22).frame(maxWidth: .infinity).background(.white.opacity(0.75), in: RoundedRectangle(cornerRadius: 28))
            HStack(spacing: 18) {
                ForEach(choices, id: \.self) { c in
                    Button { choose(c) } label: { Thing(c).padding(16).frame(width: choices.count > 2 ? 104 : 144, height: choices.count > 2 ? 104 : 144).tile() }
                        .buttonStyle(Squish()).opacity(wrong.contains(c) || (found && c != round.next) ? 0.4 : 1)
                        .disabled(!kit.asked || found || wrong.contains(c))
                }
            }
        }
        .frame(width: kit.size.width, height: kit.size.height)
    }

    private func choose(_ c: String) {
        guard !found else { return }
        guard c == rounds[index].next else { wrong.insert(c); kit.voice.tap(.light); kit.say(Game.lookAgain); return }
        kit.voice.tap(.heavy)
        withAnimation(.spring(duration: 0.4, bounce: 0.5)) { found = true }
        guard index + 1 < rounds.count else { kit.finish(); return }
        Task {
            await rest(1.1)
            withAnimation(.spring(duration: 0.5)) { index += 1; found = false; wrong = [] }
            kit.ask(Game.rightNext)
        }
    }
}

// MARK: - Music

extension Game {
    /// Old tunes that belong to everyone.
    enum Song {
        case rowYourBoat, oldMacDonald, hotCrossBuns, sleepingBrother, littleLamb
        var notes: [Double] {
            let c = 261.63, d = 293.66, e = 329.63, f = 349.23, g = 392.0, a = 440.0, b = 493.88
            return switch self {
            case .rowYourBoat: [c, c, c, d, e, e, d, e, f, g]
            case .oldMacDonald: [g, g, g, d, e, e, d, b, b, a, a, g]
            case .hotCrossBuns: [e, d, c, e, d, c, c, c, d, d, e, d, c]
            case .sleepingBrother: [c, d, e, c, c, d, e, c, e, f, g]
            case .littleLamb: [e, d, c, d, e, e, e, d, d, d, e, g, g]
            }
        }
    }
}

struct MusicGame: View {
    let kit: Kit
    let song: Game.Song
    let drum: String
    @State private var step = 0
    @State private var hit: Int?
    private let colors: [UInt32] = [0xE5484D, 0xF29A2E, 0xFFC53D, 0x30A46C, 0x3E7BFA]

    var body: some View {
        let notes = song.notes, pads = Array(Set(notes)).sorted(), side = min(kit.size.width * 0.4, kit.size.height / 3 - 10)
        ZStack {
            ForEach(pads.indices, id: \.self) { i in
                let lit = kit.asked && step < notes.count && notes[step] == pads[i]
                Button { play(i, pads) } label: {
                    Thing(drum).padding(side * 0.2).frame(width: side, height: side)
                        .background(Color(hex: colors[i % 5]), in: Circle())
                        .overlay(Circle().strokeBorder(lit ? Color.white : .white.opacity(0.4), lineWidth: lit ? 12 : 5))
                        .contentShape(Circle())
                }
                .buttonStyle(Squish()).scaleEffect(hit == i ? 0.9 : lit ? 1.1 : 0.94).opacity(lit || step >= notes.count ? 1 : 0.7)
                .animation(.spring(duration: 0.3, bounce: 0.5), value: step)
                .position(x: kit.size.width * [0.26, 0.74, 0.5, 0.26, 0.74][i % 5], y: kit.size.height * [0.17, 0.17, 0.5, 0.83, 0.83][i % 5])
                .accessibilityLabel(lit ? "Lit drum" : "Drum \(i + 1)")
            }
        }
    }

    private func play(_ i: Int, _ pads: [Double]) {
        kit.voice.hush()
        kit.voice.note(pads[i]); kit.voice.tap(.medium)
        hit = i
        Task { await rest(0.12); hit = nil }
        // Any drum makes music. The lit one moves the song along.
        guard step < song.notes.count, song.notes[step] == pads[i] else { return }
        step += 1
        if step == song.notes.count { Task { await rest(0.9); kit.finish() } }
    }
}

// MARK: - Hopping

struct HopGame: View {
    let kit: Kit
    let who, stone, goal: String
    @State private var at = 0
    @State private var up = false

    var body: some View {
        let w = kit.size.width, h = kit.size.height
        let spot = { (i: Int) in CGPoint(x: w * (i == 0 || i == 5 ? 0.5 : i % 2 == 1 ? 0.25 : 0.75), y: h - 54 - CGFloat(i) * (h - 118) / 5) }
        ZStack {
            Thing(goal).frame(width: 90, height: 90).position(x: w * 0.5 + 84, y: spot(5).y)
            ForEach(1..<6, id: \.self) { i in
                Button { hop(i) } label: {
                    Thing(stone).frame(width: 106, height: 92).contentShape(Rectangle())
                        .scaleEffect(i == at + 1 ? 1.14 : 0.94).opacity(i < at ? 0.6 : 1)
                }
                .buttonStyle(Squish()).position(spot(i)).accessibilityLabel("Step \(i)")
            }
            Thing(who).frame(width: 96, height: 96).scaleEffect(up ? 1.35 : 1)
                .position(x: spot(at).x, y: spot(at).y - 14).allowsHitTesting(false)
            if kit.asked, at == 0 { TapHint().position(x: spot(1).x + 30, y: spot(1).y + 34) }
        }
    }

    private func hop(_ i: Int) {
        guard i == at + 1 else { return }
        kit.voice.tap(.heavy)
        withAnimation(.spring(duration: 0.45, bounce: 0.25)) { at = i }
        withAnimation(.easeOut(duration: 0.2)) { up = true }
        withAnimation(.easeIn(duration: 0.2).delay(0.2)) { up = false }
        kit.count(i, of: 5)
    }
}

// MARK: - Hatching

struct HatchGame: View {
    let kit: Kit
    let shell, inside: String
    @State private var taps = 0
    @State private var tilt = 0.0
    private var open: Bool { taps >= 6 }

    var body: some View {
        let side = min(kit.size.width, kit.size.height) * 0.86
        Button { knock() } label: {
            ZStack {
                Circle().fill(Color.sun.opacity(0.55)).scaleEffect(open ? 1 : 0.5).opacity(open ? 1 : 0)
                Thing(inside).frame(width: side * 0.62, height: side * 0.62).scaleEffect(open ? 1.1 : 0.2).opacity(open ? 1 : 0)
                Thing(shell).frame(width: side, height: side)
                    .overlay {
                        Canvas { g, s in
                            // Each tap adds a crack.
                            let cracks = ["M100 44L90 66L106 80L96 98", "M60 92L80 100L74 116L96 124", "M140 88L122 102L134 118L114 132", "M84 140L98 128L110 146L124 138", "M74 60L86 76L72 90"]
                            g.scaleBy(x: s.width / 200, y: s.height / 200)
                            for c in cracks.prefix(taps) { g.stroke(c, 0x6B4A2B, 4) }
                        }
                    }
                    .scaleEffect(open ? 1.5 : 1 + Double(taps) * 0.02).opacity(open ? 0 : 1)
                    .rotationEffect(.degrees(tilt), anchor: .bottom)
                if kit.asked, taps == 0 { TapHint().offset(x: side * 0.22, y: side * 0.24) }
            }
            .frame(width: side, height: side).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .frame(width: kit.size.width, height: kit.size.height)
    }

    private func knock() {
        guard !open else { kit.voice.tap(.light); return }
        kit.voice.tap(.medium)
        withAnimation(.spring(duration: 0.4, bounce: 0.5)) { taps += 1 }
        withAnimation(.easeInOut(duration: 0.08).repeatCount(4, autoreverses: true)) { tilt = taps % 2 == 0 ? 6 : -6 }
        withAnimation(.easeOut(duration: 0.15).delay(0.36)) { tilt = 0 }
        if open { kit.voice.tap(.heavy); kit.finish() }
    }
}

// MARK: - Doors

struct DoorsGame: View {
    let kit: Kit
    let behind: [String]
    let order: [Int]
    @State private var step = 0
    private let colors: [UInt32] = [0xE5484D, 0x3E7BFA, 0x30A46C, 0xF29A2E]

    var body: some View {
        let w = (kit.size.width - 16) / 2, h = (kit.size.height - 16) / 2
        LazyVGrid(columns: [GridItem(.fixed(w), spacing: 16), GridItem(.fixed(w))], spacing: 16) {
            ForEach(1...4, id: \.self) { n in
                let open = order.prefix(step).contains(n)
                Button { knock(n) } label: {
                    ZStack {
                        Thing(behind[n - 1]).padding(14).opacity(open ? 1 : 0).background(Color.cream)
                        ZStack(alignment: .trailing) {
                            Color(hex: colors[n - 1])
                            RoundedRectangle(cornerRadius: 12).strokeBorder(.white.opacity(0.5), lineWidth: 5).padding(14)
                            Circle().fill(Color.sun).frame(width: 18, height: 18).padding(.trailing, 24)
                            Text("\(n)").font(.system(size: 76, weight: .black, design: .rounded)).foregroundStyle(.white).frame(maxWidth: .infinity)
                        }
                        .rotation3DEffect(.degrees(open ? -100 : 0), axis: (0, 1, 0), anchor: .leading, perspective: 0.4)
                        .opacity(open ? 0.01 : 1)
                    }
                    .frame(width: w, height: h).clipShape(RoundedRectangle(cornerRadius: 24)).overlay(RoundedRectangle(cornerRadius: 24).strokeBorder(.white, lineWidth: 6))
                }
                .buttonStyle(Squish()).disabled(!kit.asked || open).accessibilityLabel(open ? behind[n - 1] : "Door \(n)")
            }
        }
        .frame(width: kit.size.width, height: kit.size.height)
    }

    private func knock(_ n: Int) {
        guard step < order.count, !order.prefix(step).contains(n) else { return }
        guard n == order[step] else { kit.voice.tap(.light); kit.say(Game.door(order[step])); return }
        kit.voice.tap(.heavy)
        withAnimation(.spring(duration: 0.7, bounce: 0.2)) { step += 1 }
        let next = step < order.count ? order[step] : nil
        kit.speak(Line(Game.opened(behind[n - 1], next: next, end: kit.end), finishes: next == nil, asks: next != nil))
    }
}

// MARK: - Mixed-up animals

struct MixGame: View {
    let kit: Kit
    let names: [String]
    let target: String
    @State private var top = 1
    @State private var bottom = 2
    @State private var done = false

    var body: some View {
        let side = min(kit.size.width, kit.size.height), t = names.firstIndex(of: target)!
        VStack(spacing: done ? 0 : 8) {
            half(names[top], side, upper: true) { turn(&top, other: bottom, t) }
            half(names[bottom], side, upper: false) { turn(&bottom, other: top, t) }
        }
        .modifier(Framed())
        .overlay { if kit.asked, top == 1, bottom == 2 { TapHint().offset(x: side * 0.3, y: -side * 0.12) } }
        .frame(width: kit.size.width, height: kit.size.height)
        // Never starts already right.
        .onAppear { let wrong = names.indices.filter { $0 != t }; top = wrong[0]; bottom = wrong[1] }
    }

    private func half(_ name: String, _ side: CGFloat, upper: Bool, _ tap: @escaping () -> Void) -> some View {
        Button(action: tap) {
            Picture(name: name).frame(width: side, height: side).offset(y: upper ? side / 4 : -side / 4)
                .frame(width: side, height: side / 2 - 4).clipped().contentShape(Rectangle())
                .id(name).transition(.asymmetric(insertion: .move(edge: .trailing), removal: .move(edge: .leading)))
        }
        .buttonStyle(.plain).clipped().disabled(done).accessibilityLabel((upper ? "Top: " : "Bottom: ") + name)
    }

    private func turn(_ half: inout Int, other: Int, _ t: Int) {
        guard !done else { return }
        kit.voice.tap(.light)
        let next = (half + 1) % names.count
        withAnimation(.spring(duration: 0.35)) { half = next }
        if next == t, other == t {
            kit.voice.tap(.heavy)
            withAnimation(.spring(duration: 0.4)) { done = true }
            kit.finish()
        } else if next == t { kit.say(Game.halfway) }
    }
}

// MARK: - Press and hold

struct HoldGame: View {
    let kit: Kit
    let from, to, button: String
    @State private var grown = 0.0
    @State private var pressing = false
    private var done: Bool { grown >= 1 }

    var body: some View {
        let h = kit.size.height, room = min(kit.size.width, h - 150)
        VStack(spacing: 12) {
            ZStack {
                Circle().fill(.white.opacity(0.4)).frame(width: room, height: room)
                Circle().trim(from: 0, to: grown).stroke(Color.sun, style: StrokeStyle(lineWidth: 14, lineCap: .round)).rotationEffect(.degrees(-90)).frame(width: room - 14, height: room - 14)
                Thing(done ? to : from).frame(width: room * (0.24 + 0.5 * grown), height: room * (0.24 + 0.5 * grown)).id(done).transition(.scale)
            }
            .frame(width: kit.size.width, height: room)
            Thing(button).padding(20).frame(width: 124, height: 124)
                .background(Color(hex: pressing ? 0x2F9B46 : 0x47B85A), in: Circle()).overlay(Circle().strokeBorder(.white, lineWidth: 7))
                .scaleEffect(pressing ? 0.88 : 1).animation(.spring(duration: 0.25), value: pressing)
                .contentShape(Circle())
                .gesture(DragGesture(minimumDistance: 0).onChanged { _ in if !pressing { pressing = true; kit.voice.tap(.medium) } }.onEnded { _ in pressing = false })
                .accessibilityAddTraits(.isButton).accessibilityAction { grow(1) }
                .overlay { if kit.asked, grown == 0 { TapHint().offset(x: 38, y: 40) } }
        }
        .frame(width: kit.size.width, height: h)
        .task(id: pressing) {
            var ticks = 0
            while pressing, !done, !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(33))
                ticks += 1
                if ticks % 8 == 0 { kit.voice.tap(.light) }
                grow(0.011)
            }
        }
    }

    private func grow(_ by: Double) {
        guard !done else { return }
        withAnimation(.linear(duration: 0.05)) { grown = min(1, grown + by) }
        if done { kit.voice.tap(.heavy); kit.finish() }
    }
}

// MARK: - Getting up and moving

struct MoveGame: View {
    let kit: Kit
    let who: String
    let motion: Game.Motion
    @State private var start: Date?
    private let seconds = 11.0
    @Environment(\.accessibilityReduceMotion) private var still

    var body: some View {
        let side = min(kit.size.width, kit.size.height)
        TimelineView(.animation) { timeline in
            let t = start.map { min(seconds, timeline.date.timeIntervalSince($0)) } ?? 0, m = still ? (0, 0, 0, 1, 1) : pose(t)
            ZStack {
                Circle().fill(.white.opacity(0.4))
                Circle().stroke(.white.opacity(0.6), lineWidth: 14).padding(7)
                Circle().trim(from: 0, to: t / seconds).stroke(Color.sun, style: StrokeStyle(lineWidth: 14, lineCap: .round)).rotationEffect(.degrees(-90)).padding(7)
                Thing(who).frame(width: side * 0.58, height: side * 0.58)
                    .scaleEffect(x: m.3, y: m.4, anchor: .bottom)
                    .rotationEffect(.degrees(m.2), anchor: motion == .spin ? .center : .bottom)
                    .offset(x: m.0, y: m.1)
            }
        }
        .frame(width: side, height: side).position(x: kit.size.width / 2, y: kit.size.height / 2)
        .task(id: kit.asked) {
            guard kit.asked else { return }
            start = Date()
            for _ in 0..<11 { await rest(1); if Task.isCancelled { return }; kit.voice.tap(.medium) }
            kit.finish()
        }
    }

    /// x, y, turn, width and height at a moment in the dance.
    private func pose(_ t: Double) -> (Double, Double, Double, Double, Double) {
        guard t > 0, t < seconds else { return (0, 0, 0, 1, 1) }
        let beat = abs(sin(t * .pi))
        return switch motion {
        case .stomp: (0, -beat * 26, sin(t * .pi) * 9, 1, 1)
        case .jump: (0, -beat * 70, 0, 1, 1 - 0.14 * (1 - beat))
        case .sway: (sin(t * 2) * 34, 0, sin(t * 2) * 14, 1, 1)
        case .spin: (0, 0, t * 120, 1, 1)
        case .stretch: (0, 0, 0, 1 - 0.1 * beat, 0.9 + 0.35 * beat)
        case .waddle: (sin(t * .pi / 2) * 46, 0, sin(t * .pi * 2) * 11, 1, 1)
        }
    }
}

// MARK: - Finding them all

struct FindAllGame: View {
    let kit: Kit
    let target: String
    let others: [String]
    @State private var tiles: [String] = []
    @State private var found: Set<Int> = []
    @State private var wrong: Int?

    var body: some View {
        let w = kit.size.width / 3, h = kit.size.height / 4, side = min(w, h) - 4
        LazyVGrid(columns: Array(repeating: GridItem(.fixed(w), spacing: 0), count: 3), spacing: 0) {
            ForEach(tiles.indices, id: \.self) { i in
                Button { touch(i) } label: {
                    Thing(tiles[i]).padding(8).frame(width: side, height: side)
                        .background(found.contains(i) ? Color.sun : .white.opacity(0.4), in: Circle())
                        .frame(width: w, height: h).contentShape(Rectangle())
                }
                .buttonStyle(Squish()).rotationEffect(.degrees(wrong == i ? 12 : 0)).scaleEffect(found.contains(i) ? 1.08 : 1)
            }
        }
        .onAppear { if tiles.isEmpty { tiles = (Array(repeating: target, count: 4) + (0..<8).map { others[$0 % others.count] }).shuffled() } }
    }

    private func touch(_ i: Int) {
        guard !found.contains(i), found.count < 4 else { return }
        guard tiles[i] == target else {
            kit.voice.tap(.light); kit.say(Game.lookAgain)
            withAnimation(.spring(duration: 0.15)) { wrong = i }
            withAnimation(.spring(duration: 0.4, bounce: 0.7).delay(0.15)) { wrong = nil }
            return
        }
        kit.voice.tap(.heavy)
        withAnimation(.spring(duration: 0.4, bounce: 0.5)) { _ = found.insert(i) }
        kit.count(found.count, of: 4)
    }
}

// MARK: - Popping up

struct PeekGame: View {
    let kit: Kit
    let who, cover: String
    @State private var up: Int?
    @State private var got = 0
    @State private var turns = 0

    var body: some View {
        let w = kit.size.width / 2, h = kit.size.height / 3, side = min(w, h)
        LazyVGrid(columns: [GridItem(.fixed(w), spacing: 0), GridItem(.fixed(w), spacing: 0)], spacing: 0) {
            ForEach(0..<6, id: \.self) { i in
                ZStack {
                    Ellipse().fill(Color.ink.opacity(0.35)).frame(width: side * 0.9, height: side * 0.24).offset(y: h * 0.32)
                    Thing(who).frame(width: side * 0.74, height: side * 0.74).offset(y: up == i ? -h * 0.06 : h)
                        .frame(width: w, height: h * 0.86).clipped().offset(y: -h * 0.07)
                    Thing(cover).frame(width: side * 0.4, height: side * 0.4).offset(x: -side * 0.2, y: h * 0.28)
                    Thing(cover).frame(width: side * 0.4, height: side * 0.4).offset(x: side * 0.2, y: h * 0.29)
                }
                .frame(width: w, height: h).contentShape(Rectangle())
                .onTapGesture { if up == i { caught() } }
                .accessibilityElement().accessibilityLabel(up == i ? who : "Nobody").accessibilityAction { if up == i { caught() } }
            }
        }
        .task(id: turns) {
            guard kit.asked || turns > 0 else { return }
            await rest(0.6)
            var last = up ?? -1
            while got < 5, !Task.isCancelled {
                let next = (0..<6).filter { $0 != last }.randomElement()!
                withAnimation(.spring(duration: 0.4, bounce: 0.4)) { up = next }
                last = next
                await rest(3)
                guard !Task.isCancelled else { return }
                withAnimation(.easeIn(duration: 0.25)) { up = nil }
                await rest(0.5)
            }
        }
        .onChange(of: kit.asked) { turns += 1 }
    }

    private func caught() {
        guard got < 5 else { return }
        got += 1
        kit.voice.tap(.heavy)
        withAnimation(.spring(duration: 0.25)) { up = nil }
        kit.count(got, of: 5)
        if got < 5 { turns += 1 }
    }
}

// MARK: - How does your friend feel?

struct FeelGame: View {
    let kit: Kit
    let rounds: [FeelRound]
    @State private var index = 0
    @State private var faces: [String] = []
    @State private var wrong: Set<String> = []
    @State private var found = false

    var body: some View {
        let round = rounds[index], gap: CGFloat = 14
        let face = min((kit.size.width - 2 * gap) / 3, kit.size.height * 0.3), side = min(kit.size.width, kit.size.height - face - gap)
        VStack(spacing: gap) {
            Picture(name: round.picture).modifier(Framed()).frame(width: side, height: side)
                .id(index).transition(.asymmetric(insertion: .move(edge: .trailing), removal: .move(edge: .leading)).combined(with: .opacity))
            HStack(spacing: gap) {
                ForEach(faces, id: \.self) { name in
                    let right = name == round.feeling
                    Button { choose(name) } label: {
                        Thing(name).padding(8).frame(width: face, height: face).tile(found && right ? Color.sun : .cream)
                    }
                    .buttonStyle(Squish())
                    .opacity(wrong.contains(name) || (found && !right) ? 0.4 : 1)
                    .scaleEffect(found && right ? 1.06 : wrong.contains(name) ? 0.88 : 1)
                    .disabled(!kit.asked || found || wrong.contains(name))
                }
            }
        }
        .frame(width: kit.size.width, height: kit.size.height)
        .onAppear { deal() }
    }

    private func deal() { faces = ([rounds[index].feeling] + rounds[index].others).shuffled() }

    private func choose(_ name: String) {
        guard !found, !wrong.contains(name) else { return }
        let round = rounds[index], right = name == round.feeling
        kit.voice.tap(right ? .heavy : .light)
        withAnimation(.spring(duration: 0.4, bounce: 0.4)) { if right { found = true } else { wrong.insert(name) } }
        guard right else { kit.say(Game.notFelt(round, name)); return }
        let last = index + 1 == rounds.count
        // Pip names the feeling and asks about the next friend, whose picture slides in meanwhile.
        kit.speak(Line(Game.felt(rounds, index, end: kit.end), finishes: last))
        guard !last else { return }
        Task {
            try? await Task.sleep(for: .seconds(2.6))
            withAnimation(.spring(duration: 0.5)) { index += 1; found = false; wrong = []; deal() }
        }
    }
}
