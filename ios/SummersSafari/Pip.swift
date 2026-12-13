import SwiftUI

/// Pip the shark, the same drawing as the web app's Pip.tsx, with moving parts.
struct Pip: View {
    enum Mood { case happy, cheer }
    var mood: Mood = .happy
    var talking = false
    @Environment(\.accessibilityReduceMotion) private var still

    var body: some View {
        TimelineView(.animation(paused: still && !talking)) { timeline in
            let t = still ? 1 : timeline.date.timeIntervalSinceReferenceDate
            Canvas { g, size in
                let s = min(size.width / 240, size.height / 300)
                g.translateBy(x: (size.width - 240 * s) / 2, y: size.height - 284 * s)
                g.scaleBy(x: s, y: s)
                draw(g, t)
            }
        }
        .aspectRatio(240 / 300, contentMode: .fit)
        .accessibilityElement()
        .accessibilityLabel("Pip the shark")
    }

    private func draw(_ g: GraphicsContext, _ t: Double) {
        let cheer = mood == .cheer
        var b = g.turned(sin(t * 1.7) * (cheer ? 5 : 2), 120, 240)
        b.translateBy(x: 0, y: cheer ? -abs(sin(t * 5)) * 12 : sin(t * 2.4) * 3)

        b.turned(sin(t * 3) * 8, 180, 140).fill("M176 96c26-16 42-12 46-8-12 10-16 28-18 48z", 0x2F6F93)
        b.fill("M120 44c-48 0-72 40-72 92v84h144v-84c0-52-24-92-72-92z", 0x4B93B8)
        b.fill("M120 112c-34 0-50 22-50 54v54h100v-54c0-32-16-54-50-54z", 0xF4FBFF)
        b.stroke("M56 150c5 5 5 13 0 18M66 148c5 6 5 16 0 22M184 150c-5 5-5 13 0 18M174 148c-5 6-5 16 0 22", 0x2F6F93, 5)

        let wave = cheer ? 48 + sin(t * 9) * 16 : sin(t * 2) * 6
        b.turned(wave, 62, 178).fill("M58 172c-26 2-38 16-42 30 18 4 36 0 46-10z", 0x3B82A7)
        // While he talks he waves the other fin.
        b.turned(talking && !cheer ? -50 + sin(t * 8) * 14 : -wave, 178, 178).fill("M182 172c26 2 38 16 42 30-18 4-36 0-46-10z", 0x3B82A7)

        if t.truncatingRemainder(dividingBy: 3.7) < 0.14 {
            b.stroke("M74 108c6 7 18 7 24 0M142 108c6 7 18 7 24 0", 0x10304A, 6)
        } else {
            for (x, pupil) in [(86.0, 88.0), (154.0, 152.0)] {
                b.dot(x, 108, 15, .white); b.dot(pupil, 110, 9, .ink); b.dot(pupil + 3, 106, 3, .white)
            }
        }
        for x in [72.0, 168.0] { b.dot(x, 134, 9, Color(hex: 0xFF9D85).opacity(0.75)) }

        var m = b
        let open = talking ? 0.55 + 0.5 * abs(sin(t * 8.5)) : 1
        m.translateBy(x: 0, y: 138); m.scaleBy(x: 1, y: open); m.translateBy(x: 0, y: -138)
        m.fill("M90 138c14 8 46 8 60 0 0 24-14 36-30 36s-30-12-30-36z", 0xA52F3C)
        m.fill("M96 141l7 9 7-7 10 9 10-9 7 7 7-9c-14 5-34 5-48 0z", 0xFFFFFF)
        m.fill("M104 166c8-8 24-8 32 0-9 10-23 10-32 0z", 0xFF8C8C)

        b.fill("M44 72c30-16 122-16 152 0 8 5 4 14-6 14H50c-10 0-14-9-6-14z", 0xC98B3C)
        b.fill("M76 66c2-34 22-46 44-46s42 12 44 46c-26-7-62-7-88 0z", 0xE0A552)
        b.fill("M76 66c26-8 62-8 88 0l-1-12c-26-7-60-7-86 0z", 0x8A3D1F)

        g.fill("M22 204h196l-16 52c-2 6-6 8-12 8H50c-6 0-10-2-12-8z", 0xE2483A)
        g.fill("M28 224h184l-5 14H33z", 0xFFD45E)
        var water = g
        water.translateBy(x: sin(t * 2.2) * 3, y: sin(t * 3) * 1.5)
        water.fill("M18 202c14-12 26 4 40-4s24 6 40-1 26 7 42 0 26 6 40 0 28-5 42 5v10H18z", 0x8FDCF2)
        for x in [66.0, 174.0] { g.dot(x, 262, 16, .ink); g.dot(x, 262, 6, .sun) }
    }
}
