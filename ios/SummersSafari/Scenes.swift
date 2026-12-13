import SwiftUI

enum SceneKind { case savanna, ocean, longAgo, forest }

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
