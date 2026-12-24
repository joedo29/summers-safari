import SwiftUI

// Games played by dragging, rubbing or leading something with one finger.
// Whatever can be dragged can also be tapped.

extension Game.Shape {
    /// The corners to join, in order, in a square from 0 to 1.
    var corners: [CGPoint] {
        func ring(_ n: Int, step: Int = 1, from: Double = -90) -> [CGPoint] {
            (0..<n).map { let a = (from + 360 / Double(n) * Double($0 * step)) * .pi / 180; return CGPoint(x: 0.5 + cos(a) / 2, y: 0.5 + sin(a) / 2) }
        }
        func list(_ v: [(Double, Double)]) -> [CGPoint] { v.map { CGPoint(x: $0.0, y: $0.1) } }
        return switch self {
        case .circle, .spiral: ring(6)
        case .oval: ring(8).map { CGPoint(x: $0.x, y: 0.5 + ($0.y - 0.5) * 0.66) }
        case .rectangle: list([(0.02, 0.2), (0.98, 0.2), (0.98, 0.8), (0.02, 0.8)])
        case .hexagon: ring(6, from: -60)
        case .square: list([(0.05, 0.05), (0.95, 0.05), (0.95, 0.95), (0.05, 0.95)])
        case .triangle: list([(0.5, 0.05), (1, 0.95), (0, 0.95)])
        case .star: ring(5, step: 2)
        case .heart: list([(0.5, 0.28), (0.8, 0.05), (1, 0.38), (0.5, 1), (0, 0.38), (0.2, 0.05)])
        case .wave, .zigzag: list([(0, 0.2), (0.25, 0.8), (0.5, 0.2), (0.75, 0.8), (1, 0.2)])
        case .house: list([(0.5, 0), (1, 0.42), (0.9, 1), (0.1, 1), (0, 0.42)])
        case .diamond: list([(0.5, 0), (0.95, 0.5), (0.5, 1), (0.05, 0.5)])
        case .fish: list([(0, 0.5), (0.34, 0.12), (0.66, 0.34), (1, 0.08), (1, 0.92), (0.66, 0.66), (0.34, 0.88)])
        case .moon: [0, 0.17, 0.33, 0.5, 0.75].map { Game.Shape.moon.point($0) }
        // The letters.
        default: lines.flatMap { $0 }
        }
    }

    /// A point along the outline, from 0 at the start to 1 at the end.
    func point(_ u: Double) -> CGPoint {
        switch self {
        case .circle:
            let a = (u * 360 - 90) * .pi / 180
            return CGPoint(x: 0.5 + cos(a) / 2, y: 0.5 + sin(a) / 2)
        case .spiral:
            let a = (sqrt(1 - 0.96 * u) * 720 - 90) * .pi / 180, r = 0.5 * sqrt(1 - 0.96 * u)
            return CGPoint(x: 0.5 + cos(a) * r, y: 0.5 + sin(a) * r)
        case .moon:
            // Around the outside from the top tip to the bottom tip, then back up the inside curve.
            if u < 0.5 {
                let a = (-60 - 240 * u * 2) * .pi / 180
                return CGPoint(x: 0.5 + cos(a) / 2, y: 0.5 + sin(a) / 2)
            }
            let a = (114.8 + 130.4 * (u - 0.5) * 2) * .pi / 180
            return CGPoint(x: 0.95 + cos(a) * 0.477, y: 0.5 + sin(a) * 0.477)
        case .oval:
            let a = (u * 360 - 90) * .pi / 180
            return CGPoint(x: 0.5 + cos(a) / 2, y: 0.5 + sin(a) * 0.33)
        case .heart:
            let a = u * 2 * .pi
            return CGPoint(x: 0.5 + 0.5 * pow(sin(a), 3), y: 0.47 - (13 * cos(a) - 5 * cos(2 * a) - 2 * cos(3 * a) - cos(4 * a)) / 32)
        case .wave: return CGPoint(x: u, y: 0.5 - 0.42 * sin(u * 4 * .pi))
        case _ where !lines.isEmpty:
            let i = strokes.firstIndex { u <= $0.upperBound } ?? strokes.count - 1, s = strokes[i]
            return Self.along(lines[i], (u - s.lowerBound) / (s.upperBound - s.lowerBound))
        default:
            let c = corners, line = self == .zigzag ? c : c + [c[0]]
            let steps = zip(line, line.dropFirst()).map { hypot($1.x - $0.x, $1.y - $0.y) }
            var left = u * steps.reduce(0, +)
            for (i, step) in steps.enumerated() {
                if left <= step || i == steps.count - 1 {
                    let f = min(1, left / step)
                    return CGPoint(x: line[i].x + (line[i + 1].x - line[i].x) * f, y: line[i].y + (line[i + 1].y - line[i].y) * f)
                }
                left -= step
            }
            return line[0]
        }
    }
}

extension Game.Shape {
    /// The strokes of a letter, in the order they're written. Other shapes have none.
    var lines: [[CGPoint]] {
        func line(_ v: (Double, Double)...) -> [CGPoint] { v.map { CGPoint(x: $0.0, y: $0.1) } }
        /// Part of an oval, in degrees: 0 is the right, 90 the bottom.
        func arc(_ x: Double, _ y: Double, _ w: Double, _ h: Double, _ a: Double, _ b: Double) -> [CGPoint] {
            (0...24).map { let t = (a + (b - a) * Double($0) / 24) * .pi / 180; return CGPoint(x: x + cos(t) * w, y: y + sin(t) * h) }
        }
        return switch self {
        case .letterA: [line((0.5, 0), (0.08, 1)), line((0.5, 0), (0.92, 1)), line((0.23, 0.65), (0.77, 0.65))]
        case .letterB: [line((0.18, 0), (0.18, 1)),
                        line((0.18, 0)) + arc(0.5, 0.235, 0.3, 0.235, -90, 90) + line((0.18, 0.47)) + arc(0.52, 0.735, 0.34, 0.265, -90, 90) + line((0.18, 1))]
        case .letterC: [arc(0.55, 0.5, 0.47, 0.5, -48, -312)]
        case .letterD: [line((0.15, 0), (0.15, 1)), line((0.15, 0)) + arc(0.4, 0.5, 0.5, 0.5, -90, 90) + line((0.15, 1))]
        case .letterE: [line((0.82, 0), (0.18, 0), (0.18, 1), (0.82, 1)), line((0.18, 0.5), (0.74, 0.5))]
        case .letterF: [line((0.84, 0), (0.2, 0), (0.2, 1)), line((0.2, 0.48), (0.74, 0.48))]
        case .letterG: [arc(0.52, 0.5, 0.47, 0.5, -48, -354) + line((0.99, 0.58), (0.6, 0.58))]
        case .letterH: [line((0.12, 0), (0.12, 1)), line((0.88, 0), (0.88, 1)), line((0.12, 0.5), (0.88, 0.5))]
        case .letterI: [line((0.5, 0), (0.5, 1)), line((0.2, 0), (0.8, 0)), line((0.2, 1), (0.8, 1))]
        case .letterJ: [line((0.74, 0)) + arc(0.44, 0.7, 0.3, 0.3, 0, 165)]
        case .letterK: [line((0.17, 0), (0.17, 1)), line((0.84, 0), (0.17, 0.56), (0.86, 1))]
        case .letterL: [line((0.24, 0), (0.24, 1), (0.82, 1))]
        case .letterM: [line((0.08, 0), (0.08, 1)), line((0.08, 0), (0.5, 0.7), (0.92, 0), (0.92, 1))]
        case .letterN: [line((0.14, 0), (0.14, 1)), line((0.14, 0), (0.86, 1), (0.86, 0))]
        case .letterO: [arc(0.5, 0.5, 0.47, 0.5, -90, -450)]
        case .letterP: [line((0.2, 0), (0.2, 1)), line((0.2, 0)) + arc(0.52, 0.28, 0.32, 0.28, -90, 90) + line((0.2, 0.56))]
        case .letterQ: [arc(0.48, 0.48, 0.46, 0.48, -90, -450), line((0.58, 0.68), (0.95, 1))]
        case .letterR: [line((0.18, 0), (0.18, 1)), line((0.18, 0)) + arc(0.5, 0.27, 0.32, 0.27, -90, 90) + line((0.18, 0.54)), line((0.5, 0.54), (0.86, 1))]
        case .letterS: [arc(0.5, 0.25, 0.33, 0.25, -35, -270) + arc(0.5, 0.75, 0.35, 0.25, -90, 145)]
        case .letterT: [line((0.5, 0), (0.5, 1)), line((0.1, 0), (0.9, 0))]
        case .letterU: [line((0.14, 0)) + arc(0.5, 0.64, 0.36, 0.36, 180, 0) + line((0.86, 0))]
        case .letterV: [line((0.1, 0), (0.5, 1), (0.9, 0))]
        case .letterW: [line((0, 0), (0.25, 1), (0.5, 0.25), (0.75, 1), (1, 0))]
        case .letterX: [line((0.12, 0), (0.88, 1)), line((0.88, 0), (0.12, 1))]
        case .letterY: [line((0.1, 0), (0.5, 0.52)), line((0.9, 0), (0.5, 0.52), (0.5, 1))]
        case .letterZ: [line((0.14, 0), (0.86, 0), (0.14, 1), (0.86, 1))]
        default: []
        }
    }

    /// Where each stroke begins and ends, from 0 to 1 over the whole shape.
    var strokes: [ClosedRange<Double>] {
        guard !lines.isEmpty else { return [0...1] }
        let lengths = lines.map(Self.length), all = lengths.reduce(0, +)
        var done = 0.0
        return lengths.enumerated().map { i, l in
            let from = done / all
            done += l
            return from...(i == lengths.count - 1 ? 1 : done / all)
        }
    }

    private static func length(_ line: [CGPoint]) -> Double { zip(line, line.dropFirst()).reduce(0) { $0 + hypot($1.1.x - $1.0.x, $1.1.y - $1.0.y) } }

    private static func along(_ line: [CGPoint], _ u: Double) -> CGPoint {
        var left = u * length(line)
        for (a, b) in zip(line, line.dropFirst()) {
            let step = hypot(b.x - a.x, b.y - a.y)
            if left <= step, step > 0 { return CGPoint(x: a.x + (b.x - a.x) * left / step, y: a.y + (b.y - a.y) * left / step) }
            left -= step
        }
        return line.last!
    }
}

/// Puts something on a round card.
struct Coin: ViewModifier {
    var fill = Color.cream
    func body(content: Content) -> some View {
        content.padding(10).background(fill, in: Circle()).overlay(Circle().strokeBorder(.white, lineWidth: 5))
    }
}

// MARK: - Joining pairs, or animals and their shadows

struct MatchGame: View {
    let kit: Kit
    let pairs: [(String, String)]
    let shadows: Bool
    @State private var left: [Int] = []
    @State private var right: [Int] = []
    @State private var joined: Set<Int> = []
    @State private var chosen: Int?

    var body: some View {
        let n = pairs.count, row = kit.size.height / CGFloat(n), side = min(row - 14, kit.size.width * 0.42)
        let place = { (order: [Int], i: Int, x: CGFloat) in CGPoint(x: x, y: row * (CGFloat(order.firstIndex(of: i) ?? 0) + 0.5)) }
        let spot = { (i: Int) in place(left, i, side / 2 + 4) }
        let home = { (i: Int) in place(right, i, kit.size.width - side / 2 - 4) }
        ZStack {
            ForEach(left, id: \.self) { i in
                Group {
                    if shadows { Thing(pairs[i].1).brightness(-1).opacity(joined.contains(i) ? 0.15 : 0.6).padding(10).background(.white.opacity(0.55), in: RoundedRectangle(cornerRadius: 30)) }
                    else { Thing(pairs[i].1).padding(6).background(Color.cream, in: RoundedRectangle(cornerRadius: 30)).overlay(RoundedRectangle(cornerRadius: 30).strokeBorder(.white, lineWidth: 5)) }
                }
                .frame(width: side, height: side).contentShape(Rectangle())
                .onTapGesture { if let c = chosen { drop(c, on: i) } }
                .scaleEffect(joined.contains(i) ? 1.04 : 1)
                .position(spot(i))
            }
            ForEach(right, id: \.self) { i in
                let done = joined.contains(i)
                Thing(pairs[i].0).padding(10)
                    .background { if chosen == i { Circle().fill(Color.sun.opacity(0.8)) } else if !shadows, !done { Circle().fill(.white.opacity(0.5)) } }
                    .frame(width: side, height: side).contentShape(Rectangle())
                    .onTapGesture { kit.voice.tap(.light); chosen = i }
                    .modifier(Draggable(home: done ? CGPoint(x: spot(i).x + (shadows ? 0 : side * 0.36), y: spot(i).y + (shadows ? 0 : side * 0.2)) : home(i), restingScale: done && !shadows ? 0.6 : 1) { p in
                        if let hit = left.first(where: { near(p, spot($0), side * 0.6) }) { drop(i, on: hit) }
                        return false
                    })
                    .allowsHitTesting(!done)
                    .accessibilityAction { drop(i, on: i) }
            }
            if kit.asked, joined.isEmpty, let first = right.first { HintHand(from: home(first), to: spot(first)) }
        }
        .onAppear {
            left = Array(pairs.indices).shuffled()
            right = left.count > 1 ? Array(left.dropFirst()) + [left[0]] : left
        }
    }

    private func drop(_ i: Int, on target: Int) {
        chosen = nil
        guard i == target else { kit.say(Game.tryAnother); kit.voice.tap(.light); return }
        kit.voice.tap(.heavy)
        withAnimation(.spring(duration: 0.4, bounce: 0.4)) { _ = joined.insert(i) }
        if joined.count == pairs.count { kit.finish() }
        else { kit.say(shadows ? Game.fits[joined.count - 1] : Game.together) }
    }
}

// MARK: - Small, medium, big

struct OrderGame: View {
    let kit: Kit
    let thing: String
    private let sizes: [CGFloat] = [0.42, 0.68, 1]
    @State private var tray = [0, 1, 2]
    @State private var placed: Set<Int> = []
    @State private var chosen: Int?

    var body: some View {
        let big = min(kit.size.width * 0.46, kit.size.height * 0.42), gap = (kit.size.width - big * 2.1) / 4
        // Slots line up by their feet, small to big.
        let spot = { (i: Int) -> CGPoint in
            let before = sizes.prefix(i).reduce(0, +) * big + gap * CGFloat(i + 1)
            return CGPoint(x: before + sizes[i] * big / 2, y: kit.size.height * 0.47 - sizes[i] * big / 2)
        }
        let home = { (i: Int) -> CGPoint in
            let before = tray.prefix { $0 != i }, x = before.reduce(0) { $0 + sizes[$1] * big } + gap * CGFloat(before.count + 1)
            return CGPoint(x: x + sizes[i] * big / 2, y: kit.size.height * 0.76)
        }
        ZStack {
            RoundedRectangle(cornerRadius: 30).fill(.white.opacity(0.55)).frame(width: kit.size.width, height: kit.size.height * 0.52)
                .position(x: kit.size.width / 2, y: kit.size.height * 0.26)
            ForEach(0..<3, id: \.self) { i in
                Thing(thing).brightness(-1).opacity(0.45).frame(width: sizes[i] * big, height: sizes[i] * big)
                    .contentShape(Rectangle())
                    .onTapGesture { if let c = chosen { drop(c, at: spot(i), spot: spot, big: big) } }
                    .position(spot(i))
            }
            ForEach(0..<3, id: \.self) { i in
                let done = placed.contains(i)
                Thing(thing).frame(width: sizes[i] * big, height: sizes[i] * big)
                    .background { if chosen == i { Circle().fill(Color.sun.opacity(0.8)) } }
                    .padding(i == 0 ? 14 : 0).contentShape(Rectangle())
                    .onTapGesture { kit.voice.tap(.light); chosen = i }
                    .modifier(Draggable(home: done ? spot(i) : home(i)) { p in drop(i, at: p, spot: spot, big: big); return false })
                    .allowsHitTesting(!done)
                    .accessibilityLabel(["Small", "Medium", "Big"][i]).accessibilityAction { drop(i, at: spot(i), spot: spot, big: big) }
            }
            if kit.asked, placed.isEmpty { HintHand(from: home(tray[1]), to: spot(tray[1])) }
        }
        .onAppear { tray.shuffle() }
    }

    private func drop(_ i: Int, at p: CGPoint, spot: (Int) -> CGPoint, big: CGFloat) {
        chosen = nil
        guard let hit = (0..<3).filter({ !placed.contains($0) }).min(by: { abs(spot($0).x - p.x) < abs(spot($1).x - p.x) }), p.y < kit.size.height * 0.6 else { return }
        guard hit == i else { kit.say(Game.tryAnother); return }
        kit.voice.tap(.heavy)
        withAnimation(.spring(duration: 0.4, bounce: 0.4)) { _ = placed.insert(i) }
        placed.count == 3 ? kit.finish() : kit.say(Game.fits[placed.count - 1])
    }
}

// MARK: - Rubbing clean

struct WipeGame: View {
    let kit: Kit
    let picture: String
    let mess: Game.Mess
    @State private var strokes: [[CGPoint]] = []
    @State private var touched: Set<Int> = []
    @State private var rubbing = false
    private var done: Bool { touched.count >= 46 }

    private var look: (base: UInt32, spots: [UInt32]) {
        switch mess {
        case .mud: (0x7A4E2D, [0x653E22, 0x8F6039])
        case .snow: (0xEAF4FF, [0xFFFFFF, 0xD3E6F8])
        case .fog: (0xC9D3DC, [0xDCE4EA, 0xB9C6D1])
        case .sand: (0xE8C987, [0xF3DBA3, 0xD4B06B])
        case .dirt: (0x9B7A55, [0x84633F, 0xB08F69])
        case .suds: (0xBFE6F7, [0xFFFFFF, 0xE3F6FD])
        }
    }

    var body: some View {
        let side = min(kit.size.width, kit.size.height), look = look
        ZStack {
            Picture(name: picture)
            Canvas { g, size in
                g.drawLayer { l in
                    l.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(hex: look.base)))
                    for i in 0..<70 {
                        let a = (Double(i) * 0.618).truncatingRemainder(dividingBy: 1), b = (Double(i) * 0.7549).truncatingRemainder(dividingBy: 1)
                        l.dot(a * size.width, b * size.height, 8 + Double(i * 7 % 5) * 7, Color(hex: look.spots[i % 2]))
                    }
                    l.blendMode = .destinationOut
                    for s in strokes {
                        var path = Path()
                        path.move(to: s[0]); s.forEach { path.addLine(to: $0) }
                        l.stroke(path, with: .color(.black), style: StrokeStyle(lineWidth: side * 0.26, lineCap: .round, lineJoin: .round))
                    }
                }
            }
            .opacity(done ? 0 : 1)
        }
        .frame(width: side, height: side)
        .modifier(Framed())
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { g in
                    guard !done else { return }
                    if !rubbing { rubbing = true; strokes.append([]) }
                    strokes[strokes.count - 1].append(g.location)
                    clean(g.location, side)
                }
                .onEnded { _ in rubbing = false }
        )
        .accessibilityAction { withAnimation { touched = Set(0..<64) }; kit.finish() }
        .overlay { if kit.asked, strokes.isEmpty { HintHand(from: CGPoint(x: side * 0.2, y: side * 0.4), to: CGPoint(x: side * 0.8, y: side * 0.5)) } }
        .position(x: kit.size.width / 2, y: kit.size.height / 2)
    }

    /// Keeps track of an 8 by 8 grid, so a good rub is enough and corners don't matter.
    private func clean(_ p: CGPoint, _ side: CGFloat) {
        let cell = side / 8, before = touched.count
        for i in 0..<64 where near(p, CGPoint(x: (CGFloat(i % 8) + 0.5) * cell, y: (CGFloat(i / 8) + 0.5) * cell), side * 0.14) { touched.insert(i) }
        if touched.count / 6 > before / 6 { kit.voice.tap(.light) }
        if done { withAnimation(.easeOut(duration: 0.6)) { _ = touched.insert(64) }; kit.voice.tap(.heavy); kit.finish() }
    }
}

// MARK: - Coloring

struct PaintGame: View {
    let kit: Kit
    let who: String
    private let paints: [UInt32] = [0xE5484D, 0xFFC53D, 0x30A46C, 0x3E7BFA, 0xC05BD8]
    @State private var paint = 0
    @State private var strokes: [(paint: Int, points: [CGPoint])] = []
    @State private var painting = false
    @State private var amount = 0
    @State private var told = false

    var body: some View {
        let side = min(kit.size.width, kit.size.height - 88)
        VStack(spacing: 14) {
            ZStack {
                Color.cream
                Thing(who).padding(14).saturation(0).brightness(0.15)
                Canvas { g, _ in
                    for s in strokes where !s.points.isEmpty {
                        var path = Path()
                        path.move(to: s.points[0]); s.points.forEach { path.addLine(to: $0) }
                        g.stroke(path, with: .color(Color(hex: paints[s.paint])), style: StrokeStyle(lineWidth: 46, lineCap: .round, lineJoin: .round))
                    }
                }
                .opacity(0.7)
                .mask { Thing(who).padding(14) }
            }
            .frame(width: side, height: side).modifier(Framed()).contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 0)
                .onChanged { g in
                    if !painting { painting = true; strokes.append((paint, [])) }
                    strokes[strokes.count - 1].points.append(g.location)
                    amount += 1
                    if amount > 130, !told { told = true; kit.finish() }
                }
                .onEnded { _ in painting = false; amount += 10 })
            .accessibilityAction { if !told { told = true; kit.finish() } }
            HStack(spacing: 10) {
                ForEach(paints.indices, id: \.self) { i in
                    Button { paint = i; kit.voice.tap(.light) } label: {
                        Circle().fill(Color(hex: paints[i])).overlay(Circle().strokeBorder(.white, lineWidth: paint == i ? 8 : 3))
                            .frame(width: 58, height: 58).scaleEffect(paint == i ? 1.15 : 0.95)
                    }
                    .buttonStyle(Squish()).accessibilityLabel("Color \(i + 1)")
                }
            }
            .frame(height: 70)
        }
        .frame(width: kit.size.width, height: kit.size.height)
    }
}

// MARK: - Decorating

struct StickerGame: View {
    let kit: Kit
    let picture: String
    let stickers: [String]
    /// Where each one has been put, as a fraction of the picture.
    @State private var put: [Int: CGPoint] = [:]

    var body: some View {
        let side = min(kit.size.width, kit.size.height - 100), x0 = (kit.size.width - side) / 2, n = stickers.count
        ZStack {
            Picture(name: picture).modifier(Framed()).frame(width: side, height: side).position(x: kit.size.width / 2, y: side / 2)
            ForEach(stickers.indices, id: \.self) { i in
                let home = CGPoint(x: kit.size.width * (CGFloat(i) + 0.5) / CGFloat(n), y: side + 56)
                Thing(stickers[i]).frame(width: 70, height: 70).contentShape(Rectangle())
                    .onTapGesture { if put[i] == nil { place(i, CGPoint(x: 0.2 + 0.15 * Double(i), y: i % 2 == 0 ? 0.3 : 0.7)) } }
                    .modifier(Draggable(home: put[i].map { CGPoint(x: x0 + $0.x * side, y: $0.y * side) } ?? home, restingScale: put[i] == nil ? 0.9 : 1.15) { p in
                        let spot = CGPoint(x: (p.x - x0) / side, y: p.y / side)
                        if (0...1).contains(spot.x), (0...1).contains(spot.y) { place(i, spot) }
                        return false
                    })
                    .accessibilityAction { place(i, CGPoint(x: 0.2 + 0.15 * Double(i), y: 0.5)) }
            }
            if kit.asked, put.isEmpty { HintHand(from: CGPoint(x: kit.size.width / 2, y: side + 50), to: CGPoint(x: kit.size.width / 2, y: side * 0.5)) }
        }
    }

    private func place(_ i: Int, _ p: CGPoint) {
        let new = put[i] == nil
        withAnimation(.spring(duration: 0.3, bounce: 0.4)) { put[i] = p }
        kit.voice.tap(.medium)
        if new, put.count == stickers.count { kit.finish() }
    }
}

// MARK: - Leading an animal around

struct GatherGame: View {
    let kit: Kit
    let who, thing: String
    private let spots: [CGPoint] = [CGPoint(x: 0.2, y: 0.12), CGPoint(x: 0.82, y: 0.2), CGPoint(x: 0.5, y: 0.4), CGPoint(x: 0.16, y: 0.66), CGPoint(x: 0.84, y: 0.74)]
    @State private var at = CGPoint(x: 0.5, y: 0.9)
    @State private var left = false
    @State private var got: Set<Int> = []

    var body: some View {
        let w = kit.size.width, h = kit.size.height
        ZStack {
            Color.white.opacity(0.01)
            ForEach(spots.indices, id: \.self) { i in
                Thing(thing).frame(width: 70, height: 70)
                    .scaleEffect(got.contains(i) ? 0.01 : 1).opacity(got.contains(i) ? 0 : 1)
                    .position(x: spots[i].x * w, y: spots[i].y * h)
            }
            Thing(who).frame(width: 124, height: 124).scaleEffect(x: left ? -1 : 1)
                .position(x: at.x * w, y: at.y * h)
            if kit.asked, got.isEmpty { HintHand(from: CGPoint(x: w * 0.5, y: h * 0.88), to: CGPoint(x: w * 0.5, y: h * 0.42)) }
        }
        .contentShape(Rectangle())
        .gesture(DragGesture(minimumDistance: 0, coordinateSpace: .named("game")).onChanged { g in
            let p = CGPoint(x: min(0.95, max(0.05, g.location.x / w)), y: min(0.95, max(0.05, g.location.y / h)))
            if abs(p.x - at.x) > 0.02 { left = p.x < at.x }
            withAnimation(.spring(duration: 0.35)) { at = p }
            for i in spots.indices where !got.contains(i) && near(CGPoint(x: p.x * w, y: p.y * h), CGPoint(x: spots[i].x * w, y: spots[i].y * h), 52) {
                kit.voice.tap(.heavy)
                withAnimation(.spring(duration: 0.3)) { _ = got.insert(i) }
                kit.count(got.count, of: spots.count)
            }
        })
    }
}

// MARK: - Catching

struct CatchGame: View {
    let kit: Kit
    let thing, catcher: String
    @State private var x = 0.5
    @State private var drop = CGPoint(x: 0.3, y: -0.1)
    @State private var got = 0
    @State private var gulp = false

    var body: some View {
        let w = kit.size.width, h = kit.size.height
        ZStack {
            Color.white.opacity(0.01)
            if got < 5 { Thing(thing).frame(width: 66, height: 66).position(x: drop.x * w, y: drop.y * h) }
            Thing(catcher).frame(width: 130, height: 130).scaleEffect(gulp ? 1.15 : 1)
                .position(x: x * w, y: h - 70)
            HStack(spacing: 6) {
                ForEach(0..<5, id: \.self) { i in Circle().fill(i < got ? Color.sun : .white.opacity(0.5)).frame(width: 20, height: 20) }
            }.position(x: w / 2, y: 14)
            if kit.asked, got == 0 { HintHand(from: CGPoint(x: w * 0.3, y: h - 70), to: CGPoint(x: w * 0.7, y: h - 70)) }
        }
        .clipped().contentShape(Rectangle())
        .gesture(DragGesture(minimumDistance: 0, coordinateSpace: .named("game")).onChanged { g in
            withAnimation(.spring(duration: 0.25)) { x = min(0.88, max(0.12, g.location.x / w)) }
        })
        .accessibilityAction { caught() }
        .task(id: kit.asked) {
            guard kit.asked else { return }
            while got < 5, !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(16))
                drop.y += 0.0052
                let y = drop.y * h
                if y > h - 130, y < h - 40, abs(drop.x - x) * w < 78 { caught() }
                else if drop.y > 1.1 { again() }
            }
        }
    }

    private func again() { drop = CGPoint(x: Double.random(in: 0.14...0.86), y: -0.1) }
    private func caught() {
        guard got < 5 else { return }
        got += 1
        kit.voice.tap(.heavy)
        withAnimation(.spring(duration: 0.2)) { gulp = true }
        withAnimation(.spring(duration: 0.3).delay(0.2)) { gulp = false }
        again()
        kit.count(got, of: 5)
    }
}

// MARK: - Pulling up

struct PullGame: View {
    let kit: Kit
    let thing: String
    let ground: Game.Ground
    @State private var up: Set<Int> = []
    @State private var held: Int?
    @State private var pull: CGFloat = 0

    var body: some View {
        let w = kit.size.width, h = kit.size.height, line = h * 0.6, side: CGFloat = 112
        let colors: (UInt32, UInt32) = switch ground {
        case .soil: (0x8A5A34, 0x744826)
        case .sand: (0xE3C07A, 0xCFA85E)
        case .leaves: (0x5C9A43, 0x47802F)
        }
        ZStack {
            ForEach(0..<3, id: \.self) { i in
                let x = w * (0.18 + 0.32 * Double(i)), out = up.contains(i)
                Thing(thing).frame(width: side, height: side)
                    .rotationEffect(.degrees(held == i ? sin(Double(pull) / 5) * 6 : 0))
                    .position(x: x, y: out ? h * 0.2 : line + side * 0.16 - (held == i ? min(70, pull) : 0))
                    .zIndex(out ? 3 : 0)
            }
            Canvas { g, size in
                var top = Path()
                top.move(to: CGPoint(x: 0, y: size.height))
                for x in stride(from: 0.0, through: size.width, by: 6) { top.addLine(to: CGPoint(x: x, y: 12 + sin(x / 24) * 7)) }
                top.addLine(to: CGPoint(x: size.width, y: size.height))
                g.fill(top, with: .color(Color(hex: colors.0)))
                for i in 0..<26 { g.dot(size.width * (Double(i) * 0.618).truncatingRemainder(dividingBy: 1), 34 + (size.height - 40) * (Double(i) * 0.7549).truncatingRemainder(dividingBy: 1), 5 + Double(i % 3) * 3, Color(hex: colors.1)) }
            }
            .frame(width: w, height: h - line).clipShape(RoundedRectangle(cornerRadius: 26)).position(x: w / 2, y: line + (h - line) / 2).zIndex(1)
            // A wide place to grab each one, above the ground and below it.
            ForEach(0..<3, id: \.self) { i in
                if !up.contains(i) {
                    Color.white.opacity(0.01).frame(width: w * 0.32, height: side * 2).contentShape(Rectangle())
                        .gesture(DragGesture(minimumDistance: 3)
                            .onChanged { g in held = i; pull = max(0, -g.translation.height); if pull > 80 { free(i) } }
                            .onEnded { _ in withAnimation(.spring(duration: 0.4, bounce: 0.5)) { held = nil; pull = 0 } })
                        .onTapGesture { free(i) }
                        .accessibilityElement().accessibilityLabel("Pull \(i + 1)").accessibilityAddTraits(.isButton).accessibilityAction { free(i) }
                        .position(x: w * (0.18 + 0.32 * Double(i)), y: line).zIndex(4)
                }
            }
            if kit.asked, up.isEmpty { HintHand(from: CGPoint(x: w * 0.5, y: line), to: CGPoint(x: w * 0.5, y: h * 0.24)) }
        }
    }

    private func free(_ i: Int) {
        guard !up.contains(i) else { return }
        kit.voice.tap(.heavy)
        withAnimation(.spring(duration: 0.6, bounce: 0.5)) { _ = up.insert(i); held = nil; pull = 0 }
        kit.count(up.count, of: 3)
    }
}

// MARK: - A light in the dark

struct LightGame: View {
    let kit: Kit
    let names: [String]
    @State private var light = CGPoint(x: 0.5, y: 0.5)
    @State private var found: Set<Int> = []
    @State private var spots = [CGPoint(x: 0.24, y: 0.18), CGPoint(x: 0.76, y: 0.3), CGPoint(x: 0.26, y: 0.8), CGPoint(x: 0.74, y: 0.78)].shuffled()

    var body: some View {
        let w = kit.size.width, h = kit.size.height, all = found.count == names.count, sea = names.contains("fish")
        ZStack {
            LinearGradient(colors: sea ? [Color(hex: 0x2F7FB5), Color(hex: 0x1C5688)] : [Color(hex: 0x3E6B4C), Color(hex: 0x2C4F3C)], startPoint: .top, endPoint: .bottom)
            ForEach(0..<12, id: \.self) { i in
                Text(sea ? (i % 3 == 0 ? "🪸" : "🫧") : i % 3 == 0 ? "🌿" : "🌱").font(.system(size: 34)).position(x: w * (Double(i) * 0.618).truncatingRemainder(dividingBy: 1), y: h * (Double(i) * 0.7549 + 0.1).truncatingRemainder(dividingBy: 1))
            }
            animals { !found.contains($0) }
            Canvas { g, size in
                g.drawLayer { l in
                    l.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(hex: 0x0B1230).opacity(0.97)))
                    l.blendMode = .destinationOut
                    let c = CGPoint(x: light.x * size.width, y: light.y * size.height)
                    l.fill(Path(ellipseIn: CGRect(x: c.x - 105, y: c.y - 105, width: 210, height: 210)),
                           with: .radialGradient(Gradient(stops: [.init(color: .black, location: 0.62), .init(color: .clear, location: 1)]), center: c, startRadius: 0, endRadius: 105))
                }
            }
            .opacity(all ? 0 : 1)
            animals { found.contains($0) }
            Image(systemName: "flashlight.on.fill").font(.system(size: 34)).foregroundStyle(Color.sun).position(x: light.x * w, y: light.y * h + 74).opacity(all ? 0 : 1)
            if kit.asked, found.isEmpty { HintHand(from: CGPoint(x: w * 0.5, y: h * 0.5), to: CGPoint(x: spots[0].x * w, y: spots[0].y * h)) }
        }
        .clipShape(RoundedRectangle(cornerRadius: 36)).overlay(RoundedRectangle(cornerRadius: 36).strokeBorder(.white, lineWidth: 7))
        .contentShape(Rectangle())
        .gesture(DragGesture(minimumDistance: 0, coordinateSpace: .named("game")).onChanged { g in
            withAnimation(.spring(duration: 0.2)) { light = CGPoint(x: min(1, max(0, g.location.x / w)), y: min(1, max(0, g.location.y / h))) }
            guard kit.asked else { return }
            for i in names.indices where !found.contains(i) && near(g.location, CGPoint(x: spots[i].x * w, y: spots[i].y * h), 48) { find(i) }
        })
        .accessibilityAction { if let i = names.indices.first(where: { !found.contains($0) }) { find(i) } }
    }

    private func animals(_ show: @escaping (Int) -> Bool) -> some View {
        ForEach(names.indices, id: \.self) { i in
            if show(i) {
                Thing(names[i]).frame(width: 118, height: 118)
                    .background { if found.contains(i) { Circle().fill(Color.sun).padding(-8) } }
                    .position(x: spots[i].x * kit.size.width, y: spots[i].y * kit.size.height)
            }
        }
    }

    private func find(_ i: Int) {
        kit.voice.tap(.heavy)
        withAnimation(.spring(duration: 0.5, bounce: 0.5)) { _ = found.insert(i) }
        let text = Game.found(names[i])
        found.count == names.count ? kit.finish(text + " " + kit.end) : kit.say(text)
    }
}
