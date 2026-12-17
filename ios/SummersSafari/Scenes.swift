import SwiftUI

enum SceneKind { case savanna, ocean, longAgo, forest, pond, farm, ice, jungle, garden, playroom }

/// The moving world behind a lesson.
struct SceneView: View {
    let kind: SceneKind
    @Environment(\.accessibilityReduceMotion) private var still

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 30, paused: still)) { timeline in
            let t = still ? 40 : timeline.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 100_000)
            Canvas { g, size in
                switch kind {
                case .savanna: savanna(g, size, t)
                case .ocean: ocean(g, size, t)
                case .longAgo: longAgo(g, size, t)
                case .forest: forest(g, size, t)
                case .pond: pond(g, size, t)
                case .farm: farm(g, size, t)
                case .ice: ice(g, size, t)
                case .jungle: jungle(g, size, t)
                case .garden: garden(g, size, t)
                case .playroom: playroom(g, size, t)
                }
            }
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }

    private func gradient(_ g: GraphicsContext, _ size: CGSize, _ colors: [UInt32]) {
        g.fill(Path(CGRect(origin: .zero, size: size)), with: .linearGradient(
            Gradient(colors: colors.map { Color(hex: $0) }), startPoint: .zero, endPoint: CGPoint(x: 0, y: size.height)))
    }

    /// 0...1, wrapping around, at its own pace and starting point.
    private func loop(_ t: Double, _ seconds: Double, _ offset: Double) -> Double {
        (t / seconds + offset).truncatingRemainder(dividingBy: 1)
    }

    private func savanna(_ g: GraphicsContext, _ size: CGSize, _ t: Double) {
        let w = size.width, h = size.height
        gradient(g, size, [0x7FD3F7, 0xFFE9B0, 0xFFD98A])

        let sun = g.turned(t * 4, w * 0.84, h * 0.2)
        for i in 0..<12 {
            let ray = sun.turned(Double(i) * 30, w * 0.84, h * 0.2)
            ray.fill(Path(roundedRect: CGRect(x: w * 0.84 - 4, y: h * 0.2 - 66 - 4 * sin(t * 2 + Double(i)), width: 8, height: 20), cornerRadius: 4), with: .color(Color(hex: 0xFFC23D)))
        }
        g.dot(w * 0.84, h * 0.2, 38, Color(hex: 0xFFD21F))

        for (i, y) in [0.14, 0.23, 0.32].enumerated() {
            let x = loop(t, 60 + Double(i) * 18, Double(i) * 0.37) * (w + 180) - 90
            let cloud = Color.white.opacity(0.85)
            g.dot(x - 26, h * y + 5, 17, cloud); g.dot(x, h * y - 5, 25, cloud); g.dot(x + 28, h * y + 4, 19, cloud)
        }
        // Birds gliding past.
        for i in 0..<3 {
            let x = loop(t, 26, 0.04 * Double(i)) * (w + 120) - 60
            let y = h * 0.26 + Double(i) * 17 + sin(t + Double(i)) * 8, flap = sin(t * 7 + Double(i)) * 7
            var bird = Path()
            bird.move(to: CGPoint(x: x - 13, y: y - flap))
            bird.addQuadCurve(to: CGPoint(x: x, y: y), control: CGPoint(x: x - 5, y: y - 6))
            bird.addQuadCurve(to: CGPoint(x: x + 13, y: y - flap), control: CGPoint(x: x + 5, y: y - 6))
            g.stroke(bird, with: .color(Color(hex: 0x6B4A2B)), style: StrokeStyle(lineWidth: 3, lineCap: .round))
        }

        hill(g, size, y: 0.66, height: 34, waves: 1.2, shift: 0.4, color: 0xE9B95A)
        tree(g, x: w * 0.14, y: h * 0.69, s: 0.9, t)
        tree(g, x: w * 0.9, y: h * 0.67, s: 0.6, t + 2)
        hill(g, size, y: 0.78, height: 26, waves: 1, shift: 2.4, color: 0xC9A23F)
        hill(g, size, y: 0.9, height: 16, waves: 1.6, shift: 5, color: 0x8FAF45)
        for i in 0..<26 {
            let x = w * (Double(i) + 0.5) / 26, tall = 34 + Double((i * 37) % 30)
            let sway = sin(t * 1.5 + Double(i) * 0.5) * 8
            var blade = Path()
            blade.move(to: CGPoint(x: x - 6, y: h + 2))
            blade.addQuadCurve(to: CGPoint(x: x + sway, y: h - tall), control: CGPoint(x: x - 4, y: h - tall / 2))
            blade.addQuadCurve(to: CGPoint(x: x + 6, y: h + 2), control: CGPoint(x: x + 6, y: h - tall / 2))
            g.fill(blade, with: .color(Color(hex: i % 2 == 0 ? 0x6E9A35 : 0x82B043)))
        }
    }

    private func hill(_ g: GraphicsContext, _ size: CGSize, y: Double, height: Double, waves: Double, shift: Double, color: UInt32) {
        var p = Path()
        p.move(to: CGPoint(x: 0, y: size.height))
        for x in stride(from: 0.0, through: size.width + 8, by: 8) {
            p.addLine(to: CGPoint(x: x, y: size.height * y + sin(x / size.width * waves * 2 * .pi + shift) * height))
        }
        p.addLine(to: CGPoint(x: size.width + 8, y: size.height))
        g.fill(p, with: .color(Color(hex: color)))
    }

    private func tree(_ g: GraphicsContext, x: Double, y: Double, s: Double, _ t: Double) {
        var c = g
        c.translateBy(x: x, y: y); c.scaleBy(x: s, y: s)
        c.stroke("M0 10C-4-30 6-60 0-96M1-50C14-66 26-74 34-92M0-44C-12-62-24-70-32-88", 0x7A4A24, 9)
        let top = c.turned(sin(t * 0.8) * 1.5, 0, -60)
        for (dx, dy, rw) in [(-34.0, -98.0, 44.0), (34.0, -102.0, 46.0), (0.0, -116.0, 56.0)] {
            top.fill(Path(ellipseIn: CGRect(x: dx - rw, y: dy - 16, width: rw * 2, height: 32)), with: .color(Color(hex: dx == 0 ? 0x5E9440 : 0x4C8236)))
        }
    }

    private func ocean(_ g: GraphicsContext, _ size: CGSize, _ t: Double) {
        let w = size.width, h = size.height
        gradient(g, size, [0x7FE0F5, 0x2FA5DC, 0x12609F])

        for i in 0..<5 {
            let x = w * (0.1 + 0.22 * Double(i)) + sin(t * 0.3 + Double(i)) * 24
            var ray = Path()
            ray.move(to: CGPoint(x: x, y: -10)); ray.addLine(to: CGPoint(x: x + 36, y: -10))
            ray.addLine(to: CGPoint(x: x - 30, y: h * 0.75)); ray.addLine(to: CGPoint(x: x - 120, y: h * 0.75)); ray.closeSubpath()
            g.fill(ray, with: .linearGradient(Gradient(colors: [.white.opacity(0.2 + 0.07 * sin(t * 0.7 + Double(i) * 2)), .clear]),
                                             startPoint: .zero, endPoint: CGPoint(x: 0, y: h * 0.75)))
        }
        // A shark in the distance, then little fish nearer by.
        shark(g, x: loop(t, 34, 0.2) * (w + 320) - 160, y: h * 0.22 + sin(t * 0.6) * 14, s: 0.8, t)
        let colors: [UInt32] = [0xFF8A3D, 0xFFD45E, 0xFF6F91, 0x9BE36B, 0xFF8A3D]
        for i in 0..<5 {
            let right = i % 2 == 0, p = loop(t, 19 + Double(i) * 5, Double(i) * 0.23)
            let x = (right ? p : 1 - p) * (w + 100) - 50
            fish(g, x: x, y: h * (0.12 + 0.155 * Double(i)) + sin(t * 1.4 + Double(i)) * 10, s: 0.7 + Double(i % 3) * 0.2, right, colors[i], t + Double(i))
        }
        hill(g, size, y: 0.93, height: 12, waves: 1.3, shift: 1, color: 0xF1D79A)
        for i in 0..<7 {
            let x = w * [0.04, 0.11, 0.2, 0.76, 0.84, 0.92, 0.98][i], tall = 70 + Double((i * 53) % 70)
            var weed = Path()
            weed.move(to: CGPoint(x: x, y: h + 4))
            for k in 1...12 {
                let f = Double(k) / 12
                weed.addLine(to: CGPoint(x: x + sin(t * 1.3 + f * 5 + Double(i)) * 11 * f, y: h - tall * f))
            }
            g.stroke(weed, with: .color(Color(hex: i % 2 == 0 ? 0x1F8F6B : 0x35B37E)), style: StrokeStyle(lineWidth: 11, lineCap: .round, lineJoin: .round))
        }
        for i in 0..<16 {
            let p = loop(t, 8 + Double(i % 5) * 2, Double(i) * 0.173), r = 3 + Double(i % 4) * 2.5
            let x = w * loop(0, 1, Double(i) * 0.317 + 0.05) + sin(t * 2 + Double(i)) * 8, y = h * (1.02 - p * 1.1)
            g.stroke(Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)), with: .color(.white.opacity(0.65)), lineWidth: 2)
        }
    }

    private func longAgo(_ g: GraphicsContext, _ size: CGSize, _ t: Double) {
        let w = size.width, h = size.height
        gradient(g, size, [0xFFB98A, 0xFFE0A8, 0xD9EBB0])

        // A sleepy volcano, puffing.
        for i in 0..<6 {
            let p = loop(t, 11, Double(i) / 6), r = 12 + p * 34
            g.dot(w * 0.74 + sin(t * 0.6 + Double(i)) * 8 + p * 34, h * 0.42 - p * h * 0.3, r, .white.opacity(0.6 * (1 - p)))
        }
        var v = g
        v.translateBy(x: w * 0.74, y: h * 0.68)
        v.fill("M-170 0C-90-60-60-170-34-206H34C60-170 90-60 170 0Z", 0x9A6A58)
        v.fill("M-34-206H34C42-192 44-180 36-168C26-150 18-186 6-170C-4-156-8-184-20-172C-34-160-44-190-34-206Z", 0xFF7A3D)

        // Flying reptiles gliding over.
        for i in 0..<2 {
            let x = loop(t, 30, 0.12 * Double(i)) * (w + 200) - 100, y = h * (0.17 + 0.07 * Double(i)) + sin(t + Double(i)) * 10
            var b = g
            b.translateBy(x: x, y: y)
            let flap = 0.75 + 0.35 * sin(t * 3 + Double(i))
            b.scaleBy(x: 0.8, y: 0.8 * flap)
            b.fill("M-58-20C-34-18-14-10 0 0C14-10 34-18 58-20C40-4 18 10 4 14L0 24L-4 14C-18 10-40-4-58-20Z", 0x7A5C8E)
            b.fill("M0 2L-6-14L8-10L32-4L8 0Z", 0x7A5C8E)
        }
        hill(g, size, y: 0.68, height: 24, waves: 1.1, shift: 1.2, color: 0x9CC765)
        palm(g, x: w * 0.13, y: h * 0.74, s: 1.05, t)
        palm(g, x: w * 0.93, y: h * 0.78, s: 0.75, t + 2)
        hill(g, size, y: 0.8, height: 20, waves: 1, shift: 3.2, color: 0x74AE4C)
        hill(g, size, y: 0.91, height: 12, waves: 1.5, shift: 0.5, color: 0x4F9140)
        for i in 0..<7 { fern(g, x: w * (Double(i) + 0.5) / 7, y: h + 6, s: 0.8 + Double((i * 5) % 4) * 0.14, t + Double(i)) }
    }

    private func cloud(_ g: GraphicsContext, _ x: Double, _ y: Double, _ color: Color = .white.opacity(0.85)) {
        g.dot(x - 26, y + 5, 17, color); g.dot(x, y - 5, 25, color); g.dot(x + 28, y + 4, 19, color)
    }

    private func pond(_ g: GraphicsContext, _ size: CGSize, _ t: Double) {
        let w = size.width, h = size.height
        gradient(g, size, [0xA6E3F5, 0xDDF5E3, 0xBFE8C2])
        for i in 0..<3 { cloud(g, loop(t, 64 + Double(i) * 16, Double(i) * 0.37) * (w + 180) - 90, h * (0.13 + 0.08 * Double(i))) }
        hill(g, size, y: 0.56, height: 22, waves: 1.1, shift: 1, color: 0x8CCB6B)
        hill(g, size, y: 0.63, height: 8, waves: 1, shift: 4, color: 0x5FA84B)
        hill(g, size, y: 0.67, height: 5, waves: 2, shift: t * 0.3, color: 0x4FB3D1)
        hill(g, size, y: 0.8, height: 6, waves: 1.6, shift: -t * 0.35, color: 0x3A9DC2)
        for i in 0..<5 {
            let x = w * (0.08 + 0.23 * Double(i)), y = h * (0.75 + 0.05 * Double((i * 3) % 4)) + sin(t + Double(i)) * 3
            g.fill(Path(ellipseIn: CGRect(x: x - 34, y: y - 9, width: 68, height: 20)), with: .color(Color(hex: 0x57A84A)))
            if i % 2 == 0 { for k in 0..<5 { g.turned(Double(k) * 36 - 72, x, y - 2).fill(Path(ellipseIn: CGRect(x: x - 5, y: y - 24, width: 10, height: 22)), with: .color(Color(hex: 0xF7A6C4))) } }
        }
        // Reeds, and a dragonfly.
        for i in 0..<9 {
            let x = i < 5 ? Double(i) * 13 + 4 : w - Double(i - 5) * 13 - 4, r = g.turned(sin(t * 1.2 + Double(i)) * 4, x, h)
            r.fill(Path(roundedRect: CGRect(x: x - 3, y: h - 150 - Double((i * 37) % 50), width: 6, height: 220), cornerRadius: 3), with: .color(Color(hex: 0x4E8F3C)))
            r.fill(Path(roundedRect: CGRect(x: x - 7, y: h - 160 - Double((i * 37) % 50), width: 14, height: 44), cornerRadius: 7), with: .color(Color(hex: 0x8A5A2E)))
        }
        let dx = loop(t, 17, 0) * (w + 80) - 40, dy = h * 0.5 + sin(t * 1.7) * 26
        for s in [-1.0, 1] { g.turned(s * (28 + sin(t * 30) * 12), dx, dy).fill(Path(ellipseIn: CGRect(x: dx - 5, y: dy - 26, width: 10, height: 26)), with: .color(.white.opacity(0.7))) }
        g.fill(Path(roundedRect: CGRect(x: dx - 17, y: dy - 3, width: 36, height: 6), cornerRadius: 3), with: .color(Color(hex: 0x2E7FC2)))
    }

    private func farm(_ g: GraphicsContext, _ size: CGSize, _ t: Double) {
        let w = size.width, h = size.height
        gradient(g, size, [0x8ED8F8, 0xD9F2FB, 0xF4F0C4])
        g.dot(w * 0.16, h * 0.17, 46 + sin(t) * 3, Color(hex: 0xFFD21F).opacity(0.3)); g.dot(w * 0.16, h * 0.17, 34, Color(hex: 0xFFD21F))
        for i in 0..<3 { cloud(g, loop(t, 58 + Double(i) * 18, Double(i) * 0.37 + 0.2) * (w + 180) - 90, h * (0.12 + 0.09 * Double(i))) }
        hill(g, size, y: 0.6, height: 28, waves: 1, shift: 0.2, color: 0xA5D46A)
        var b = g
        b.translateBy(x: w * 0.77, y: h * 0.63)
        b.fill("M-62 0V-70L-40-104H40L62-70V0Z", 0xC8423B)
        b.fill("M-70-66L-44-110H44L70-66L60-62L38-100H-38L-60-62Z", 0x7E2B2B)
        b.fill("M-24 0V-46H24V0Z", 0xFFF4E4); b.stroke("M-24 0L24-46M24 0L-24-46M-24 0V-46H24V0", 0xC8423B, 4)
        b.fill("M-13-66H13V-86H-13Z", 0xFFF4E4)
        hill(g, size, y: 0.72, height: 20, waves: 1.2, shift: 2.7, color: 0x86BF4E)
        for i in 0..<9 { // A fence.
            let x = w * (Double(i) + 0.5) / 9
            g.fill(Path(roundedRect: CGRect(x: x - 5, y: h * 0.73, width: 10, height: 46), cornerRadius: 4), with: .color(Color(hex: 0xFFF8EA)))
        }
        for y in [0.742, 0.765] { g.fill(Path(CGRect(x: 0, y: h * y, width: w, height: 7)), with: .color(Color(hex: 0xFFF8EA))) }
        hill(g, size, y: 0.85, height: 14, waves: 1.4, shift: 5, color: 0x67A63C)
        for i in 0..<9 { // Sunflowers.
            let x = w * (Double(i) + 0.5) / 9, y = h - 40 - Double((i * 23) % 30), f = g.turned(sin(t * 1.1 + Double(i)) * 4, x, h)
            f.fill(Path(CGRect(x: x - 2.5, y: y, width: 5, height: 90)), with: .color(Color(hex: 0x3F7F2E)))
            for k in 0..<10 { f.turned(Double(k) * 36, x, y).fill(Path(ellipseIn: CGRect(x: x - 5, y: y - 22, width: 10, height: 18)), with: .color(Color(hex: 0xFFC629))) }
            f.dot(x, y, 9, Color(hex: 0x7A4A1E))
        }
    }

    /// A back garden: a little house, a picket fence, tulips and butterflies.
    /// For colors, numbers and shapes: a soft rainbow over a wooden floor, with nothing colorful to mix up with the games.
    private func playroom(_ g: GraphicsContext, _ size: CGSize, _ t: Double) {
        let w = size.width, h = size.height
        gradient(g, size, [0xFFE4EF, 0xFFF4E0, 0xFFF9EE])
        let bands: [UInt32] = [0xFF8A80, 0xFFC27A, 0xFFE27A, 0x9EDB8F, 0x8EC5F2, 0xC3A6F0]
        for (i, c) in bands.enumerated() {
            let r = w * 0.62 - Double(i) * 16
            var arc = Path()
            arc.addArc(center: CGPoint(x: w * 0.5, y: h * 0.42), radius: r, startAngle: .degrees(180), endAngle: .degrees(360), clockwise: false)
            g.stroke(arc, with: .color(Color(hex: c).opacity(0.4)), lineWidth: 16)
        }
        for i in 0..<2 { cloud(g, loop(t, 70 + Double(i) * 20, Double(i) * 0.5) * (w + 180) - 90, h * (0.08 + 0.1 * Double(i))) }
        g.fill(Path(CGRect(x: 0, y: h * 0.82, width: w, height: h * 0.18)), with: .color(Color(hex: 0xE9C99B)))
        for k in 0..<8 { g.fill(Path(CGRect(x: 0, y: h * 0.82 + Double(k) * 26, width: w, height: 2)), with: .color(Color(hex: 0xD9B582))) }
    }

    private func garden(_ g: GraphicsContext, _ size: CGSize, _ t: Double) {
        let w = size.width, h = size.height
        gradient(g, size, [0x9ADCF9, 0xDDF3FC, 0xFFF3D6])
        g.dot(w * 0.82, h * 0.15, 44 + sin(t) * 3, Color(hex: 0xFFD21F).opacity(0.3)); g.dot(w * 0.82, h * 0.15, 32, Color(hex: 0xFFD21F))
        for i in 0..<3 { cloud(g, loop(t, 62 + Double(i) * 16, Double(i) * 0.41) * (w + 180) - 90, h * (0.1 + 0.08 * Double(i))) }
        hill(g, size, y: 0.62, height: 22, waves: 1, shift: 1.1, color: 0xB4DE7C)
        var house = g
        house.translateBy(x: w * 0.24, y: h * 0.64)
        house.fill("M-56 0V-64H56V0Z", 0xFFE3B3)
        house.fill("M-70-60L0-112L70-60Z", 0xE8644A)
        house.fill("M-14 0V-36C0-48 0-48 14-36V0Z", 0x8A5A3B)
        house.fill("M22-50H46V-28H22ZM-46-50H-22V-28H-46Z", 0x9ED9F5)
        house.stroke("M34-50V-28M22-39H46M-34-50V-28M-46-39H-22", 0xFFFFFF, 3)
        house.fill("M30-110H44V-86L30-76Z", 0xB0503A)
        hill(g, size, y: 0.72, height: 16, waves: 1.3, shift: 3.4, color: 0x8CCB57)
        for i in 0..<12 { // A picket fence.
            let x = w * (Double(i) + 0.5) / 12
            g.fill("M\(x - 7) \(h * 0.8)V\(h * 0.725)L\(x) \(h * 0.71)L\(x + 7) \(h * 0.725)V\(h * 0.8)Z", 0xFFFDF5)
        }
        for y in [0.738, 0.772] { g.fill(Path(CGRect(x: 0, y: h * y, width: w, height: 6)), with: .color(Color(hex: 0xF1EBDD))) }
        hill(g, size, y: 0.84, height: 12, waves: 1.5, shift: 0.6, color: 0x6DB544)
        let petals: [UInt32] = [0xFF6F91, 0xFFC629, 0xB57CF2, 0xFF8A3D]
        for i in 0..<10 { // Tulips nodding in the breeze.
            let x = w * (Double(i) + 0.5) / 10, y = h - 46 - Double((i * 29) % 34), f = g.turned(sin(t * 1.2 + Double(i)) * 5, x, h)
            f.fill(Path(CGRect(x: x - 2.5, y: y, width: 5, height: 90)), with: .color(Color(hex: 0x3F8F2E)))
            f.fill("M\(x - 11) \(y - 2)C\(x - 13) \(y - 22) \(x - 13) \(y - 22) \(x - 6) \(y - 26)L\(x) \(y - 16)L\(x + 6) \(y - 26)C\(x + 13) \(y - 22) \(x + 13) \(y - 22) \(x + 11) \(y - 2)C\(x) \(y + 6) \(x) \(y + 6) \(x - 11) \(y - 2)Z", petals[i % 4])
        }
        for i in 0..<2 { // Butterflies.
            let x = loop(t, 30 + Double(i) * 9, Double(i) * 0.5) * (w + 80) - 40, y = h * (0.42 + 0.1 * Double(i)) + sin(t * 1.5 + Double(i) * 2) * 22
            let flap = 0.35 + 0.65 * abs(sin(t * 9 + Double(i)))
            for side in [-1.0, 1.0] {
                g.fill(Path(ellipseIn: CGRect(x: x + (side < 0 ? -13 * flap : 0), y: y - 10, width: 13 * flap, height: 12)), with: .color(Color(hex: i == 0 ? 0xFF9A3D : 0x7FA8FF)))
                g.fill(Path(ellipseIn: CGRect(x: x + (side < 0 ? -9 * flap : 0), y: y, width: 9 * flap, height: 9)), with: .color(Color(hex: i == 0 ? 0xFFC629 : 0xB9A3FF)))
            }
            g.fill(Path(roundedRect: CGRect(x: x - 1.5, y: y - 10, width: 3, height: 19), cornerRadius: 1.5), with: .color(Color(hex: 0x3B2E2A)))
        }
    }

    private func ice(_ g: GraphicsContext, _ size: CGSize, _ t: Double) {
        let w = size.width, h = size.height
        gradient(g, size, [0x5FA9E0, 0xBFE2F7, 0xEAF6FD])
        for i in 0..<3 { // Northern-style ribbons of light.
            var r = Path()
            let y = h * (0.1 + 0.07 * Double(i))
            r.move(to: CGPoint(x: -10, y: y))
            for x in stride(from: -10.0, through: w + 10, by: 10) { r.addLine(to: CGPoint(x: x, y: y + sin(x / 70 + t * 0.4 + Double(i)) * 18)) }
            g.stroke(r, with: .color(.white.opacity(0.22)), lineWidth: 24)
        }
        var m = g
        m.translateBy(x: 0, y: h * 0.62)
        m.scaleBy(x: w / 400, y: 1)
        m.fill("M-20 0L50-130L96-70L150-170L226-40L290-120L420 0Z", 0xCFE8F8)
        m.fill("M50-130L96-70L74-50L50-74L30-60ZM150-170L188-104L164-84L146-110L126-92ZM290-120L330-78L304-64L288-80L268-70Z", 0xFFFFFF)
        hill(g, size, y: 0.62, height: 4, waves: 2, shift: t * 0.4, color: 0x3C8FCB)
        for i in 0..<3 { // Ice floating past.
            let x = loop(t, 70, Double(i) * 0.34) * (w + 200) - 100, y = h * (0.665 + 0.028 * Double(i)) + sin(t + Double(i)) * 3
            var c = g
            c.translateBy(x: x, y: y)
            c.fill("M-50 6L-36-12H34L52 6L36 16H-38Z", 0xFFFFFF); c.fill("M-50 6L-38 16H36L52 6Z", 0xB9DDF2)
        }
        hill(g, size, y: 0.77, height: 14, waves: 1.1, shift: 2, color: 0xF3FAFF)
        hill(g, size, y: 0.9, height: 10, waves: 1.5, shift: 4.4, color: 0xDDEFFA)
        for i in 0..<24 {
            let p = loop(t, 12 + Double(i % 5) * 2, Double(i) * 0.137)
            g.dot(w * loop(0, 1, Double(i) * 0.382 + 0.02) + sin(t * 0.8 + Double(i)) * 16, h * (p * 1.06 - 0.03), 2 + Double(i % 3), .white.opacity(0.9))
        }
    }

    private func jungle(_ g: GraphicsContext, _ size: CGSize, _ t: Double) {
        let w = size.width, h = size.height
        gradient(g, size, [0xCDEFA0, 0x8FD08A, 0x3F9460])
        for i in 0..<4 { // Sunbeams through the leaves.
            let x = w * (0.2 + 0.26 * Double(i)) + sin(t * 0.3 + Double(i)) * 16
            var ray = Path()
            ray.move(to: CGPoint(x: x, y: -10)); ray.addLine(to: CGPoint(x: x + 40, y: -10)); ray.addLine(to: CGPoint(x: x - 50, y: h * 0.8)); ray.addLine(to: CGPoint(x: x - 140, y: h * 0.8)); ray.closeSubpath()
            g.fill(ray, with: .linearGradient(Gradient(colors: [.white.opacity(0.3 + 0.08 * sin(t * 0.6 + Double(i))), .clear]), startPoint: .zero, endPoint: CGPoint(x: 0, y: h * 0.8)))
        }
        hill(g, size, y: 0.66, height: 26, waves: 1.3, shift: 0.5, color: 0x5FAE62)
        palm(g, x: w * 0.1, y: h * 0.75, s: 1.35, t); palm(g, x: w * 0.92, y: h * 0.73, s: 1.15, t + 2); palm(g, x: w * 0.62, y: h * 0.7, s: 0.75, t + 4)
        hill(g, size, y: 0.78, height: 18, waves: 1, shift: 3, color: 0x3E8F4C)
        for i in 0..<6 { // Vines.
            let x = w * (Double(i) + 0.4) / 6, long = h * (0.1 + 0.05 * Double((i * 3) % 4)), v = g.turned(sin(t * 0.7 + Double(i)) * 3, x, 0)
            v.fill(Path(CGRect(x: x - 2.5, y: -10, width: 5, height: long + 10)), with: .color(Color(hex: 0x2F7A3C)))
            for k in 0..<4 { v.fill(Path(ellipseIn: CGRect(x: x + (k % 2 == 0 ? 0 : -20), y: long * (0.25 + 0.22 * Double(k)), width: 20, height: 12)), with: .color(Color(hex: 0x4FA851))) }
        }
        for i in 0..<2 { // Butterflies.
            let x = loop(t, 24 + Double(i) * 6, Double(i) * 0.5) * (w + 80) - 40, y = h * (0.3 + 0.16 * Double(i)) + sin(t * 2 + Double(i)) * 18, f = abs(sin(t * 6 + Double(i))) * 13 + 4
            let c = Color(hex: i == 0 ? 0xFF8A3D : 0x5B8DEF)
            g.fill(Path(ellipseIn: CGRect(x: x - f, y: y - 12, width: f, height: 16)), with: .color(c)); g.fill(Path(ellipseIn: CGRect(x: x, y: y - 12, width: f, height: 16)), with: .color(c))
            g.fill(Path(roundedRect: CGRect(x: x - 1.5, y: y - 10, width: 3, height: 18), cornerRadius: 1.5), with: .color(Color.ink))
        }
        hill(g, size, y: 0.91, height: 10, waves: 1.6, shift: 1.4, color: 0x2C7340)
        for i in 0..<7 { fern(g, x: w * (Double(i) + 0.5) / 7, y: h + 6, s: 0.95 + Double((i * 5) % 4) * 0.16, t + Double(i)) }
    }

    private func palm(_ g: GraphicsContext, x: Double, y: Double, s: Double, _ t: Double) {
        var c = g
        c.translateBy(x: x, y: y); c.scaleBy(x: s, y: s)
        c.stroke("M0 10C-6-40 2-90 14-140", 0x8A5A2E, 13)
        for (i, angle) in [-100.0, -55, -15, 25, 65, 110].enumerated() {
            c.turned(angle + sin(t * 1.1 + Double(i)) * 4, 14, -140).fill("M14-140C2-160 0-190 14-216C28-190 26-160 14-140Z", i % 2 == 0 ? 0x2F9B46 : 0x47B85A)
        }
    }

    private func fern(_ g: GraphicsContext, x: Double, y: Double, s: Double, _ t: Double) {
        var c = g
        c.translateBy(x: x, y: y); c.scaleBy(x: s, y: s)
        for (i, angle) in [-58.0, -30, 0, 30, 58].enumerated() {
            c.turned(angle + sin(t * 1.4 + Double(i)) * 4, 0, 0).fill("M0 0C-10-24-8-54 0-74C8-54 10-24 0 0Z", i % 2 == 0 ? 0x2F8A3E : 0x3FA650)
        }
    }

    private func forest(_ g: GraphicsContext, _ size: CGSize, _ t: Double) {
        let w = size.width, h = size.height
        gradient(g, size, [0x2C3A7A, 0x6A6FC0, 0xC9B6E4])

        for i in 0..<34 {
            let x = w * loop(0, 1, Double(i) * 0.618), y = h * 0.5 * loop(0, 1, Double(i) * 0.7549 + 0.03)
            g.dot(x, y, 1.2 + Double(i % 3) * 0.8, .white.opacity(0.55 + 0.4 * sin(t * 1.6 + Double(i) * 2)))
        }
        let moon = CGPoint(x: w * 0.8, y: h * 0.2)
        g.dot(moon.x, moon.y, 62 + sin(t) * 3, Color(hex: 0xFFF3C4).opacity(0.22))
        g.dot(moon.x, moon.y, 42, Color(hex: 0xFFF3C4))
        g.dot(moon.x - 12, moon.y - 8, 8, Color(hex: 0xF0DFA0)); g.dot(moon.x + 14, moon.y + 12, 6, Color(hex: 0xF0DFA0)); g.dot(moon.x + 8, moon.y - 18, 4, Color(hex: 0xF0DFA0))
        for i in 0..<2 {
            let x = loop(t, 80 + Double(i) * 20, Double(i) * 0.5) * (w + 180) - 90, y = h * (0.15 + 0.13 * Double(i)), cloud = Color.white.opacity(0.22)
            g.dot(x - 26, y + 5, 17, cloud); g.dot(x, y - 5, 25, cloud); g.dot(x + 28, y + 4, 19, cloud)
        }
        hill(g, size, y: 0.62, height: 34, waves: 1.1, shift: 0.8, color: 0x8C92D4)
        for i in 0..<8 { pine(g, x: w * (Double(i) + 0.3) / 7.6, y: h * 0.7 + Double((i * 7) % 4) * 5, s: 0.6 + Double((i * 3) % 4) * 0.08, 0x46558F, 0xA9B3E6, t + Double(i)) }
        hill(g, size, y: 0.75, height: 20, waves: 1, shift: 2.6, color: 0xC3C9F0)
        pine(g, x: w * 0.09, y: h * 0.86, s: 1.15, 0x2E5E58, 0xEAF2FF, t)
        pine(g, x: w * 0.94, y: h * 0.84, s: 1, 0x2E5E58, 0xEAF2FF, t + 2)
        hill(g, size, y: 0.89, height: 12, waves: 1.4, shift: 5, color: 0xF1F4FF)
        // Slow snow.
        for i in 0..<26 {
            let p = loop(t, 13 + Double(i % 5) * 2, Double(i) * 0.137)
            g.dot(w * loop(0, 1, Double(i) * 0.382 + 0.02) + sin(t * 0.8 + Double(i)) * 16, h * (p * 1.06 - 0.03), 2 + Double(i % 3), .white.opacity(0.85))
        }
    }

    private func pine(_ g: GraphicsContext, x: Double, y: Double, s: Double, _ color: UInt32, _ snow: UInt32, _ t: Double) {
        var c = g
        c.translateBy(x: x, y: y); c.scaleBy(x: s, y: s)
        c.stroke("M0 8V-30", 0x5A4034, 12)
        let top = c.turned(sin(t * 0.7) * 1.2, 0, 0)
        top.fill("M0-96L54-20H-54Z", color); top.fill("M0-134L44-62H-44Z", color); top.fill("M0-170L32-106H-32Z", color)
        top.fill("M0-170L15-140C8-134 4-144-2-138C-8-132-10-140-15-140Z", snow)
    }

    private func fish(_ g: GraphicsContext, x: Double, y: Double, s: Double, _ right: Bool, _ color: UInt32, _ t: Double) {
        var f = g
        f.translateBy(x: x, y: y); f.scaleBy(x: right ? s : -s, y: s)
        var tail = f
        tail.translateBy(x: -20, y: 0); tail.scaleBy(x: 0.75 + 0.25 * sin(t * 9), y: 1)
        tail.fill("M4 0L-20-15C-14-5-14 5-20 15Z", color)
        f.fill("M-24 0C-12-20 16-20 28 0C16 20-12 20-24 0Z", color)
        f.stroke("M4-12C0-4 0 4 4 12", 0xFFFFFF, 4)
        f.dot(16, -3, 4.5, .white); f.dot(17, -3, 2.5, .ink)
    }

    private func shark(_ g: GraphicsContext, x: Double, y: Double, s: Double, _ t: Double) {
        var k = g
        k.translateBy(x: x, y: y); k.scaleBy(x: s, y: s); k.opacity = 0.55
        var tail = k
        tail.translateBy(x: -78, y: 0); tail.scaleBy(x: 0.8 + 0.2 * sin(t * 4), y: 1)
        tail.fill("M10 0L-34-38C-24-12-24 8-32 24Z", 0x1C5E8F)
        k.fill("M-80 0C-40-30 40-34 100-2C50 22-30 22-80 0Z", 0x1C5E8F)
        k.fill("M-8-22L8-56C22-44 26-32 30-24Z", 0x1C5E8F)
        k.fill("M18 12L-6 42C20 40 36 26 42 12Z", 0x1C5E8F)
        k.dot(76, -7, 3.5, .white)
    }
}

/// One burst of falling shapes for the end of a lesson.
struct Confetti: View {
    @State private var start = Date()
    @Environment(\.accessibilityReduceMotion) private var still
    private let colors: [UInt32] = [0xFFD45E, 0xE2483A, 0x3DB2E8, 0x47B85A, 0xFF8AB5, 0x9A6BE0]

    var body: some View {
        if !still {
            TimelineView(.animation) { timeline in
                let t = timeline.date.timeIntervalSince(start)
                Canvas { g, size in
                    guard t < 7 else { return }
                    for i in 0..<70 {
                        let d = Double(i), r = (d * 0.618).truncatingRemainder(dividingBy: 1), fall = t - r * 2.4
                        guard fall > 0 else { continue }
                        let x = size.width * (d * 0.7549).truncatingRemainder(dividingBy: 1) + sin(fall * 2 + d) * 24
                        let y = fall * (150 + 150 * (d * 0.5698).truncatingRemainder(dividingBy: 1)) - 30
                        var c = g.turned(fall * 140 + d * 40, x, y)
                        c.opacity = min(1, 7 - t)
                        let box = CGRect(x: x - 7, y: y - 5, width: 14, height: 10)
                        c.fill(i % 3 == 0 ? Path(ellipseIn: box) : Path(roundedRect: box, cornerRadius: 3), with: .color(Color(hex: colors[i % 6])))
                    }
                }
            }
            .allowsHitTesting(false).ignoresSafeArea().accessibilityHidden(true)
        }
    }
}
