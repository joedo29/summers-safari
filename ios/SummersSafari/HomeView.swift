import SwiftUI

/// The home screen: an adventure map. Each place is a band of color with its animals
/// on one winding trail. Everything is in full color, because a toddler reads grey as "off".
/// The next lesson is the biggest, with a Play button. New ones hop now and then, one at a time.
/// The ones she has done are a little smaller, keep still and have a star.
struct HomeView: View {
    /// Lesson ids with a space after each, the one she did last at the end.
    @AppStorage("finished") private var finished = ""
    @AppStorage("subject") private var subject = Subject.animals
    @State private var playing: Visit?
    @State private var arrived = false
    /// Counts up when she comes home from a finished lesson.
    @State private var returns = 0
    /// The new lesson that is hopping right now.
    @State private var hopping: String?
    @State private var seen = Seen()
    /// The lessons on screen. A class, so scrolling doesn't redraw the map.
    private final class Seen { var ids: Set<String> = [] }
    @Environment(\.accessibilityReduceMotion) private var still
    @Environment(\.fit) private var fit

    var body: some View {
        GeometryReader { screen in
            let map = MapLayout(width: screen.size.width, top: screen.safeAreaInsets.top + 86, subject: subject, bottom: screen.safeAreaInsets.bottom, least: screen.size.height + screen.safeAreaInsets.top)
            let done = Set(met), upNext = nextLesson
            Group {
                if subject == .stories {
                    Bookshelf(top: screen.safeAreaInsets.top + 86, bottom: screen.safeAreaInsets.bottom)
                } else {
                    ScrollViewReader { scroller in
                        ScrollView(showsIndicators: false) {
                            ZStack(alignment: .topLeading) {
                                MapBackground(map: map).frame(width: map.width, height: map.height)
                                ForEach(map.places, id: \.place.name) { band in
                                    Text(band.place.name)
                                        .font(.system(size: 30, weight: .heavy, design: .rounded))
                                        .foregroundStyle(Color(hex: band.place.label))
                                        .frame(width: 200, height: 44)
                                        .place(CGPoint(x: band.labelX, y: band.top + 44), 200, 44)
                                        .accessibilityAddTraits(.isHeader)
                                }
                                ForEach(map.stops, id: \.lesson.id) { stop in
                                    stopView(stop, met: done.contains(stop.lesson.id), next: stop.lesson.id == upNext).frame(width: 190, height: 200)
                                        .onGeometryChange(for: Bool.self) { [height = screen.size.height, fit] in
                                            // Not behind the bar at the top or the buttons at the bottom.
                                            let y = $0.frame(in: .global).midY / fit
                                            return y > 170 && y < height - 90
                                        } action: { if $0 { seen.ids.insert(stop.lesson.id) } else { seen.ids.remove(stop.lesson.id) } }.place(stop.point, 190, 200).id(stop.lesson.id)
                                }
                            }
                            .frame(width: map.width, height: map.height)
                        }
                        .ignoresSafeArea(edges: [.top, .bottom])
                        .onAppear {
                            arrived = true
                            show(scroller)
                            #if DEBUG
                            // Open a lesson's last step from a fresh map: launch with -finish 0
                            if playing == nil, let i = UserDefaults.standard.string(forKey: "finish").flatMap(Int.init) {
                                finished = ""
                                let lesson = Library.lessons[i]
                                subject = Subject.of(lesson.id)
                                playing = Visit(lesson, atEnd: true)
                            }
                            #endif
                        }
                        // Moves while the lesson still covers the map, so it's in place when she sees it.
                        .onChange(of: returns) { _, _ in show(scroller) }
                        .onChange(of: subject) { _, _ in
                            arrived = false
                            withAnimation(nil) { show(scroller) }
                            DispatchQueue.main.async { arrived = true }
                        }
                    }
                }
            }
            .overlay(alignment: .top) { topBar.padding(.horizontal, 16).padding(.top, 6) }
            .overlay(alignment: .bottom) { dock(min(540, screen.size.width - 20) - 14).frame(maxWidth: 540).padding(.horizontal, 10).padding(.bottom, 4) }
        }
        .background(Color.cream)
        .task {
            while !still {
                do { try await Task.sleep(for: .seconds(3)) } catch { return }
                let here = Set(MapLayout(width: 0, top: 0, subject: subject).stops.map(\.lesson.id))
                guard playing == nil, let pick = seen.ids.intersection(here).subtracting(met).filter({ $0 != nextLesson && $0 != hopping }).randomElement() else { continue }
                hopping = pick
                try? await Task.sleep(for: .seconds(1.2))
                hopping = nil
            }
        }
        .fullScreenCover(item: $playing) { visit in
            FitScreen {
                LessonView(visit, startAt: visit.atEnd ? visit.pages.count - 1 : 0) { done in
                    if done {
                        finished = (met.filter { $0 != visit.lesson.id } + [visit.lesson.id]).map { $0 + " " }.joined()
                        returns += 1
                    }
                    playing = nil
                }
            }
        }
    }

    private var met: [String] { finished.split(separator: " ").map(String.init) }
    /// The lesson of this subject she finished last.
    private var lastLesson: String? { met.last { Subject.of($0) == subject } }

    /// The next one along the trail, after the lesson she finished last, that she hasn't done.
    /// At the end of the trail it goes back for any she passed by.
    private var nextLesson: String? {
        let trail = MapLayout(width: 0, top: 0, subject: subject).stops.map(\.lesson.id), met = Set(met)
        let after = lastLesson.flatMap { trail.firstIndex(of: $0) }.map { $0 + 1 } ?? 0
        return (trail[after...] + trail[..<after]).first { !met.contains($0) }
    }

    /// Puts the lesson she finished last near the top, so the one after it shows too.
    private func show(_ scroller: ScrollViewProxy) {
        if let last = lastLesson { scroller.scrollTo(last, anchor: UnitPoint(x: 0.5, y: 0.22)) }
        else if let next = nextLesson { scroller.scrollTo(next, anchor: .center) }
    }

    /// Each subject has its own trail, and Stories has a bookshelf. On a phone the row slides:
    /// half of the next button shows, and choosing a button brings its neighbors into view.
    private func dock(_ room: CGFloat) -> some View {
        let count = CGFloat(Subject.allCases.count), fits = room / count >= 60, each = fits ? room / count : room / 5.5
        return ScrollViewReader { row in
            ScrollView(.horizontal, showsIndicators: false) { buttons(each) }
                .scrollDisabled(fits)
                .frame(height: 78).clipShape(RoundedRectangle(cornerRadius: 22))
                .onAppear { row.scrollTo(subject, anchor: .center) }
                .onChange(of: subject) { _, new in withAnimation(.spring(duration: 0.45)) { row.scrollTo(new, anchor: .center) } }
        }
        .padding(7)
        .background(.white, in: RoundedRectangle(cornerRadius: 29))
    }

    private func buttons(_ each: CGFloat) -> some View {
        HStack(spacing: 0) {
            ForEach(Subject.allCases, id: \.self) { s in
                let on = s == subject
                Button { if !on { withAnimation(.spring(duration: 0.35)) { subject = s } } } label: {
                    VStack(spacing: 4) {
                        // A round toy button: white on color, and the other way round when chosen.
                        Image(systemName: s.icon).font(.system(size: s == .letters || s == .numbers ? 16 : 19, weight: .heavy))
                            .foregroundStyle(on ? Color(hex: s.color) : .white)
                            .frame(width: 42, height: 42).background(on ? .white : Color(hex: s.color), in: Circle())
                            .scaleEffect(on ? 1.06 : 1)
                        // Small enough for "Numbers" to clear the rounded corners on a narrow phone.
                        Text(s.title).font(.system(size: 11, weight: .heavy, design: .rounded)).lineLimit(1).minimumScaleFactor(0.7)
                            .padding(.horizontal, 2)
                            .foregroundStyle(on ? .white : Color(hex: s.color))
                    }
                    .frame(width: each, height: 78)
                    .background(on ? Color(hex: s.color) : .clear, in: RoundedRectangle(cornerRadius: 22))
                }
                .buttonStyle(Squish())
                .accessibilityLabel(s.title)
                .accessibilityAddTraits(on ? .isSelected : [])
                .id(s)
            }
        }
    }

    private var topBar: some View {
        HStack {
            HStack(spacing: 8) {
                Pip().frame(width: 36, height: 42).frame(width: 52, height: 52).background(.white, in: Circle())
                Text("Hello, explorer!")
                    .font(.system(size: 21, weight: .heavy, design: .rounded)).foregroundStyle(.white)
                    .lineLimit(1).minimumScaleFactor(0.7)
            }
            .padding(.leading, 4).padding(.trailing, 20).frame(height: 60)
            .crisp(Capsule(), fill: Color(hex: subject.color), line: .white)
            .accessibilityElement(children: .combine)
            Spacer(minLength: 12)
            GrownUpsButton(compact: true, color: Color(hex: subject.color))
        }
    }

    @ViewBuilder private func stopView(_ stop: MapLayout.Stop, met: Bool, next: Bool) -> some View {
        let lesson = stop.lesson
        let delay = still ? 0 : 0.05 * Double(min(stop.index, 12))
        Button { playing = Visit(lesson) } label: {
            VStack(spacing: -10) {
                Stop(animal: lesson.animal.lowercased(), kind: next ? .next : met ? .met : .new, hops: hopping == lesson.id)
                if next {
                    Label("Play", systemImage: "play.fill")
                        .font(.system(size: 24, weight: .heavy, design: .rounded)).foregroundStyle(.white)
                        .padding(.horizontal, 22).frame(height: 50)
                        .crisp(Capsule(), fill: Color(hex: 0xF28C28), line: .white)
                }
            }
        }
        .buttonStyle(Squish())
        .accessibilityLabel(lesson.animal)
        .accessibilityValue(next ? "Play next" : met ? "Played" : "Not played yet")
        .scaleEffect(arrived ? 1 : 0.2).opacity(arrived ? 1 : 0)
        .animation(.spring(duration: 0.6, bounce: 0.45).delay(delay), value: arrived)
    }
}

/// One animal on the trail.
private struct Stop: View {
    enum Kind { case met, next, new }
    let animal: String
    let kind: Kind
    let hops: Bool
    @State private var pulse = false
    @Environment(\.accessibilityReduceMotion) private var still

    var body: some View {
        let size: CGFloat = kind == .next ? 136 : kind == .new ? 108 : 86
        ZStack {
            if kind == .next {
                Circle().fill(Color(hex: 0xF28C28).opacity(0.25))
                    .frame(width: size + 26, height: size + 26)
                    .scaleEffect(pulse ? 1.12 : 0.96)
                    .animation(still ? nil : .easeInOut(duration: 1.1).repeatForever(autoreverses: true), value: pulse)
            }
            Circle().fill(.white)
            Circle().strokeBorder(kind == .next ? Color(hex: 0xF28C28) : kind == .new ? Color(hex: 0x3E9FE6) : Color.sun, lineWidth: kind == .next ? 7 : 5)
            picture.padding(size * 0.13)
        }
        .frame(width: size, height: size)
        .overlay(alignment: .topTrailing) {
            if kind == .met {
                Image(systemName: "star.fill").font(.system(size: 17, weight: .bold)).foregroundStyle(.white)
                    .frame(width: 34, height: 34).background(Color.sun, in: Circle())
                    .overlay(Circle().strokeBorder(.white, lineWidth: 3))
                    .offset(x: 6, y: -4)
                    .transition(.scale.animation(.spring(bounce: 0.6)))
            }
        }
        // Two hops with a wiggle, as if to say "pick me!"
        .keyframeAnimator(initialValue: Hop(), trigger: hops) { view, hop in
            view.rotationEffect(.degrees(hops ? hop.turn : 0), anchor: .bottom).offset(y: hops ? hop.up : 0)
        } keyframes: { _ in
            KeyframeTrack(\.up) {
                SpringKeyframe(-22, duration: 0.22); SpringKeyframe(0, duration: 0.25)
                SpringKeyframe(-14, duration: 0.2); SpringKeyframe(0, duration: 0.3)
            }
            KeyframeTrack(\.turn) {
                LinearKeyframe(-8, duration: 0.2); LinearKeyframe(8, duration: 0.25)
                LinearKeyframe(-6, duration: 0.2); SpringKeyframe(0, duration: 0.3)
            }
        }
        .onAppear { pulse = true }
    }

    private struct Hop { var up = 0.0, turn = 0.0 }

    @ViewBuilder private var picture: some View {
        if let cut = Picture.load(animal, from: ["Cutouts"]) {
            Image(uiImage: cut).resizable().scaledToFit()
        } else {
            // Numbers have dots near the bottom corners, which the circle would cut off.
            Picture(name: animal).scaleEffect(Picture.numbers.contains(animal) ? 0.86 : 1)
                .background(Color(hex: 0xFFF8E7)).clipShape(Circle())
        }
    }
}

/// A place on the map, with its colors.
struct Place {
    let name: String
    let ground: UInt32
    let label: UInt32

    static func of(_ scene: SceneKind) -> Place {
        switch scene {
        case .savanna: Place(name: "Savanna", ground: 0xFBE3A6, label: 0x7A4D0C)
        case .pond: Place(name: "Pond", ground: 0xC4E6CF, label: 0x23603F)
        case .ice: Place(name: "Snow and Ice", ground: 0xE2F1FA, label: 0x245C82)
        case .farm: Place(name: "Farm", ground: 0xE6EDB6, label: 0x4E5E14)
        case .ocean: Place(name: "Ocean", ground: 0xA9D8F2, label: 0x15527D)
        case .jungle: Place(name: "Jungle", ground: 0xBFE3A1, label: 0x285E23)
        case .longAgo: Place(name: "Long Ago", ground: 0xF6CFB3, label: 0x823717)
        case .forest: Place(name: "Forest", ground: 0xD3CDEE, label: 0x433B78)
        case .garden: Place(name: "Garden", ground: 0xF8D9E5, label: 0x8E2C57)
        case .playroom: Place(name: "Playroom", ground: 0xFFE4EF, label: 0x8E2C57)
        }
    }

    static func of(_ subject: Subject) -> Place {
        switch subject {
        case .animals: of(.savanna)
        case .colors: Place(name: "Colors", ground: 0xFFE1E4, label: 0xA3242A)
        case .numbers: Place(name: "Numbers", ground: 0xD8EEF5, label: 0x175A6E)
        case .shapes: Place(name: "Shapes", ground: 0xDDF0D3, label: 0x2A6B32)
        case .letters: Place(name: "Letters", ground: 0xE9DFF7, label: 0x5A3191)
        case .feelings: Place(name: "Feelings", ground: 0xFBE0EE, label: 0x97285F)
        case .stories: Place(name: "Stories", ground: 0xD9E8FA, label: 0x1F4E8C)
        }
    }
}

/// Where everything goes on the map. Places come in the order she first meets them;
/// inside a place, animals keep their teaching order.
struct MapLayout {
    struct Band { let place: Place; let scene: SceneKind; let top, height, labelX: CGFloat }
    struct Stop { let lesson: Lesson; let point: CGPoint; let index: Int }

    let width: CGFloat
    private(set) var height: CGFloat = 0
    private(set) var places: [Band] = []
    private(set) var stops: [Stop] = []

    private static let header: CGFloat = 96, step: CGFloat = 150, footer: CGFloat = 40
    private static let lanes: [CGFloat] = [0.32, 0.68, 0.44, 0.72, 0.28, 0.6]

    init(width: CGFloat, top: CGFloat, subject: Subject = .animals, bottom: CGFloat = 0, least: CGFloat = 0) {
        self.width = width
        var scenes: [SceneKind] = []
        var groups: [SceneKind: [Lesson]] = [:]
        for lesson in Library.lessons where Subject.of(lesson.id) == subject {
            let scene = Library.extras[lesson.id]!.scene
            if groups[scene] == nil { scenes.append(scene) }
            groups[scene, default: []].append(lesson)
        }
        var y = top, lane = 0
        // On a wide screen the trail stays in the middle, so the next lesson is never far away.
        let trail = min(width, 640), left = (width - trail) / 2
        for (b, scene) in scenes.enumerated() {
            let lessons = groups[scene]!
            let bandTop = b == 0 ? 0 : y
            let start = b == 0 ? top : y
            for (k, lesson) in lessons.enumerated() {
                let x = left + trail * Self.lanes[lane % Self.lanes.count]
                stops.append(Stop(lesson: lesson, point: CGPoint(x: x, y: start + Self.header + Self.step * CGFloat(k) + 30), index: stops.count))
                lane += 1
            }
            let bottom = start + Self.header + Self.step * CGFloat(lessons.count) + Self.footer
            // The label sits on the side the first animal isn't on.
            let first = stops[stops.count - lessons.count].point.x
            places.append(Band(place: subject == .animals ? .of(scene) : .of(subject), scene: scene, top: start, height: bottom - bandTop, labelX: left + trail * (first < width / 2 ? 0.7 : 0.3)))
            y = bottom
        }
        // Room for the subject buttons at the bottom.
        height = max(y + 120, least) + bottom
    }
}

/// The colored bands, a few things drawn in each place, and the dotted trail.
private struct MapBackground: View {
    let map: MapLayout

    var body: some View {
        Canvas { g, size in
            for (i, band) in map.places.enumerated() {
                let top = i == 0 ? 0 : band.top
                var shape = Path()
                if i == 0 {
                    shape.addRect(CGRect(x: 0, y: 0, width: size.width, height: size.height))
                } else {
                    // A wavy edge where one place meets the next.
                    shape.move(to: CGPoint(x: 0, y: top + 10))
                    shape.addCurve(to: CGPoint(x: size.width, y: top + 6),
                                   control1: CGPoint(x: size.width * 0.3, y: top - 22), control2: CGPoint(x: size.width * 0.65, y: top + 34))
                    shape.addLine(to: CGPoint(x: size.width, y: size.height))
                    shape.addLine(to: CGPoint(x: 0, y: size.height))
                    shape.closeSubpath()
                }
                g.fill(shape, with: .color(Color(hex: band.place.ground)))
                // A wide screen has room for more things on both sides.
                let far = band.labelX > size.width / 2
                decorate(g, band, size.width, at: far ? 0.08 : 0.92, down: 0.62)
                if size.width > 800 {
                    decorate(g, band, size.width, at: far ? 0.9 : 0.1, down: 0.3)
                    // The playroom's balloons are always at the top, so one set is enough.
                    if band.scene != .playroom { decorate(g, band, size.width, at: far ? 0.84 : 0.16, down: 0.8) }
                }
            }
            // The trail joins every animal, from place to place.
            let points = map.stops.map(\.point)
            guard let first = points.first else { return }
            var trail = Path()
            trail.move(to: first)
            for (a, b) in zip(points, points.dropFirst()) {
                let mid = (a.y + b.y) / 2
                trail.addCurve(to: b, control1: CGPoint(x: a.x, y: mid), control2: CGPoint(x: b.x, y: mid))
            }
            g.stroke(trail, with: .color(.white.opacity(0.75)), style: StrokeStyle(lineWidth: 18, lineCap: .round))
            g.stroke(trail, with: .color(Color.ink.opacity(0.3)), style: StrokeStyle(lineWidth: 5, lineCap: .round, dash: [2, 16]))
        }
        .accessibilityHidden(true)
    }

    /// One or two simple things, at the edges, so the trail stays clear.
    private func decorate(_ g: GraphicsContext, _ band: MapLayout.Band, _ w: CGFloat, at side: CGFloat, down: CGFloat) {
        let x = w * side, y = band.top + band.height * down
        switch band.scene {
        case .savanna:
            g.fill(Path(ellipseIn: CGRect(x: -22, y: band.top + band.height * 0.08 + 60, width: 70, height: 70)), with: .color(.sun))
            g.stroke(path { $0.move(to: CGPoint(x: x, y: y + 50)); $0.addLine(to: CGPoint(x: x + 4, y: y)) }, with: .color(Color(hex: 0x8A5A12)), lineWidth: 6)
            g.fill(Path(ellipseIn: CGRect(x: x - 34, y: y - 12, width: 76, height: 22)), with: .color(Color(hex: 0x7E9B3E)))
        case .jungle:
            palm(g, x, y)
        case .ocean:
            for k in 0..<3 { wave(g, x - 30, y + CGFloat(k) * 26) }
        case .pond:
            g.fill(Path(ellipseIn: CGRect(x: x - 34, y: y, width: 68, height: 24)), with: .color(Color(hex: 0x5FAF6B)))
            g.fill(Path(ellipseIn: CGRect(x: x - 20, y: y + 40, width: 44, height: 16)), with: .color(Color(hex: 0x5FAF6B)))
        case .ice:
            snowflake(g, x, y)
        case .farm:
            for k in 0..<3 { g.fill(Path(roundedRect: CGRect(x: x - 34 + CGFloat(k) * 26, y: y, width: 12, height: 50), cornerRadius: 4), with: .color(.white)) }
            g.fill(Path(CGRect(x: x - 40, y: y + 14, width: 80, height: 9)), with: .color(.white))
        case .longAgo:
            g.fill(path { $0.move(to: CGPoint(x: x - 46, y: y + 50)); $0.addLine(to: CGPoint(x: x - 12, y: y - 10)); $0.addLine(to: CGPoint(x: x + 12, y: y - 10)); $0.addLine(to: CGPoint(x: x + 46, y: y + 50)) }, with: .color(Color(hex: 0xA0654A)))
            g.fill(Path(ellipseIn: CGRect(x: x - 14, y: y - 30, width: 28, height: 22)), with: .color(Color(hex: 0xF28C28)))
        case .forest:
            for k in 0..<2 {
                let px = x + CGFloat(k) * 30 - 15, py = y + CGFloat(k) * 18
                g.fill(path { $0.move(to: CGPoint(x: px, y: py - 40)); $0.addLine(to: CGPoint(x: px + 22, y: py + 20)); $0.addLine(to: CGPoint(x: px - 22, y: py + 20)) }, with: .color(Color(hex: 0x3E6B52)))
            }
        case .garden:
            for k in 0..<3 { flower(g, x - 24 + CGFloat(k) * 24, y + CGFloat(k % 2) * 22) }
        case .playroom:
            // Balloons up top and toy blocks lower down, on the side away from the trail.
            for (k, c) in [UInt32(0xE5383B), 0x2F7FE0, 0xFFC629].enumerated() {
                let bx = x - 22 + CGFloat(k) * 22, by = band.top + 150 + CGFloat(k % 2) * 16
                g.stroke(path { $0.move(to: CGPoint(x: bx, y: by + 22)); $0.addLine(to: CGPoint(x: x, y: by + 80)) }, with: .color(Color(hex: 0x9A8F86)), lineWidth: 2)
                g.fill(Path(ellipseIn: CGRect(x: bx - 16, y: by - 20, width: 32, height: 42)), with: .color(Color(hex: c)))
            }
            g.fill(Path(roundedRect: CGRect(x: x - 26, y: y + 40, width: 40, height: 40), cornerRadius: 6), with: .color(Color(hex: 0x3FA34D)))
            g.fill(Path { $0.move(to: CGPoint(x: x - 26, y: y + 40)); $0.addLine(to: CGPoint(x: x - 6, y: y + 6)); $0.addLine(to: CGPoint(x: x + 14, y: y + 40)) }, with: .color(Color(hex: 0xFFC629)))
        }
    }

    private func path(_ build: (inout Path) -> Void) -> Path { var p = Path(); build(&p); return p }

    private func palm(_ g: GraphicsContext, _ x: CGFloat, _ y: CGFloat) {
        let green = GraphicsContext.Shading.color(Color(hex: 0x3F7D3A))
        let style = StrokeStyle(lineWidth: 7, lineCap: .round)
        g.stroke(path { $0.move(to: CGPoint(x: x, y: y + 60)); $0.addQuadCurve(to: CGPoint(x: x + 6, y: y - 20), control: CGPoint(x: x - 8, y: y + 20)) }, with: green, style: style)
        for dx: CGFloat in [-34, 34] {
            g.stroke(path { $0.move(to: CGPoint(x: x + 6, y: y - 20)); $0.addQuadCurve(to: CGPoint(x: x + 6 + dx, y: y - 6), control: CGPoint(x: x + 6 + dx / 2, y: y - 40)) }, with: green, style: style)
        }
    }

    private func wave(_ g: GraphicsContext, _ x: CGFloat, _ y: CGFloat) {
        g.stroke(path { $0.move(to: CGPoint(x: x, y: y)); $0.addQuadCurve(to: CGPoint(x: x + 30, y: y), control: CGPoint(x: x + 15, y: y - 14)); $0.addQuadCurve(to: CGPoint(x: x + 60, y: y), control: CGPoint(x: x + 45, y: y + 14)) },
                 with: .color(Color(hex: 0x6CB4E2)), style: StrokeStyle(lineWidth: 5, lineCap: .round))
    }

    private func snowflake(_ g: GraphicsContext, _ x: CGFloat, _ y: CGFloat) {
        for k in 0..<3 {
            let a = Double(k) * .pi / 3
            g.stroke(path { $0.move(to: CGPoint(x: x - 26 * cos(a), y: y - 26 * sin(a))); $0.addLine(to: CGPoint(x: x + 26 * cos(a), y: y + 26 * sin(a))) },
                     with: .color(Color(hex: 0x8CC3E6)), style: StrokeStyle(lineWidth: 5, lineCap: .round))
        }
    }

    private func flower(_ g: GraphicsContext, _ x: CGFloat, _ y: CGFloat) {
        g.stroke(path { $0.move(to: CGPoint(x: x, y: y + 8)); $0.addLine(to: CGPoint(x: x, y: y + 40)) }, with: .color(Color(hex: 0x4F9A4A)), lineWidth: 4)
        for k in 0..<5 {
            let a = Double(k) * 2 * .pi / 5
            g.fill(Path(ellipseIn: CGRect(x: x + 9 * cos(a) - 7, y: y + 9 * sin(a) - 7, width: 14, height: 14)), with: .color(Color(hex: 0xE57FA4)))
        }
        g.fill(Path(ellipseIn: CGRect(x: x - 5, y: y - 5, width: 10, height: 10)), with: .color(.sun))
    }
}

extension View {
    /// Puts a view of this size with its center at a point on the map, in a way scrolling understands.
    func place(_ point: CGPoint, _ width: CGFloat, _ height: CGFloat) -> some View {
        alignmentGuide(.leading) { _ in -(point.x - width / 2) }.alignmentGuide(.top) { _ in -(point.y - height / 2) }
    }
}

extension View {
    /// The look of every button: flat color and a clean outline. No shadows anywhere in the app.
    func crisp<S: InsettableShape>(_ shape: S, fill: Color = .white, line: Color = .white) -> some View {
        background { shape.fill(fill).overlay(shape.strokeBorder(line, lineWidth: 4)) }
    }
}

extension Color {
    /// This color blended toward another by `amount` (0...1).
    func mix(_ other: Color, _ amount: Double) -> Color {
        let a = UIColor(self), b = UIColor(other)
        var (r1, g1, b1, a1, r2, g2, b2, a2): (CGFloat, CGFloat, CGFloat, CGFloat, CGFloat, CGFloat, CGFloat, CGFloat) = (0, 0, 0, 0, 0, 0, 0, 0)
        a.getRed(&r1, green: &g1, blue: &b1, alpha: &a1); b.getRed(&r2, green: &g2, blue: &b2, alpha: &a2)
        let t = CGFloat(amount)
        return Color(red: r1 + (r2 - r1) * t, green: g1 + (g2 - g1) * t, blue: b1 + (b2 - b1) * t)
    }
}

/// A white hand with a clean outline, so it shows up on any picture.
struct Hand: View {
    let symbol: String
    let size: CGFloat
    var body: some View {
        ZStack {
            Image(systemName: symbol + ".fill").foregroundStyle(.white)
            Image(systemName: symbol).foregroundStyle(Color.ink)
        }
        .font(.system(size: size))
    }
}

struct Squish: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.93 : 1)
            .animation(.spring(duration: 0.25, bounce: 0.5), value: configuration.isPressed)
    }
}
