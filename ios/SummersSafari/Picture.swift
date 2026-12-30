import SwiftUI

/// A photo from the shared library, or one of the few drawn objects.
struct Picture: View {
    let name: String
    /// Which part stays when the top and bottom are cut off: 0 is the top, 1 the bottom.
    private static let focus: [String: CGFloat] = ["lion": 0.1, "lion-resting": 0, "cow": 0.25, "pig": 0.35, "duck": 0.1, "elephant": 0.2, "gorilla": 0.05, "turtle-swimming": 0.15, "wolf": 0.15, "dinosaur": 0.3, "dinosaur-b": 0.5, "parrot": 0, "penguin": 0.45, "wolf-running": 0.4, "rabbit": 0.35, "frog": 0.2, "penguin-swimming": 0.4, "elephant-drinking": 0.1, "parrot-blue": 0.2, "gorilla-rest": 0.1, "shoe": 0.6, "chicken": 0.25, "mouse": 0.3, "wolf-howling": 0, "whale": 0.3, "turtle": 0.6]
    private static let cache = NSCache<NSString, UIImage>()

    var body: some View {
        GeometryReader { box in
            if let image = Self.load(name) {
                // Photos are square. In a wide frame, keep the part with the face.
                let side = max(box.size.width, box.size.height)
                Image(uiImage: image).resizable().frame(width: side, height: side)
                    .offset(x: (box.size.width - side) / 2, y: (box.size.height - side) * (Self.isCartoon(name) ? 0.4 : Self.focus[name] ?? 0.5))
            } else if !name.allSatisfy(\.isASCII) {
                Emoji(text: name, size: box.size)
            } else { Canvas { g, size in Self.draw(name, g, size) } }
        }
        .clipped()
        .accessibilityElement()
        .accessibilityLabel(Self.letter(name).map { "Letter \($0)" } ?? name.replacingOccurrences(of: "-", with: " "))
        .accessibilityAddTraits(.isImage)
    }

    /// Cartoons come first, then "Cute": baby animal photos that stand in for the web app's photos of the same name.
    static func load(_ name: String, from folders: [String] = ["Cartoon", "Cute", "photos", "Art"]) -> UIImage? {
        let key = (folders[0] + name) as NSString
        if let hit = cache.object(forKey: key) { return hit }
        guard let path = folders.lazy.compactMap({ Bundle.main.path(forResource: name, ofType: "webp", inDirectory: $0) }).first,
              let image = UIImage(contentsOfFile: path) else { return nil }
        cache.setObject(image, forKey: key)
        return image
    }

    /// Cartoons are centered, so they don't need the photos' focus points.
    static func isCartoon(_ name: String) -> Bool { Bundle.main.path(forResource: name, ofType: "webp", inDirectory: "Cartoon") != nil }

    /// Colors, shapes and numbers are drawn, not photographed.
    static let paints: [String: UInt32] = ["red": 0xE5383B, "blue": 0x2F7FE0, "yellow": 0xFFC629, "green": 0x3FA34D, "orange": 0xF5871F,
                                           "purple": 0x8E5BC8, "pink": 0xF47EB4, "brown": 0x8B5A2B, "black": 0x2B2B33, "white": 0xFFFFFF]
    static let shapes: [String: (Game.Shape, UInt32)] = ["circle": (.circle, 0x2F7FE0), "square": (.square, 0xE5383B), "triangle": (.triangle, 0x3FA34D), "star": (.star, 0xFFB000),
                                                          "heart": (.heart, 0xF2557F), "oval": (.oval, 0x8E5BC8), "rectangle": (.rectangle, 0xF5871F),
                                                          "diamond": (.diamond, 0x2E8FA8), "moon": (.moon, 0xF2C230), "hexagon": (.hexagon, 0x3FA34D)]
    /// One little bear with eight faces.
    static let feelings = ["happy", "sad", "angry", "scared", "surprised", "sleepy", "shy", "proud"]
    static let numbers = ["one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten"]
    /// A picture called "a" is the capital letter A.
    static func letter(_ name: String) -> String? {
        guard name.count == 1, let c = name.first, c.isASCII, c.isLowercase else { return nil }
        return name.uppercased()
    }
    /// Each letter keeps its color everywhere.
    static func ink(_ letter: String) -> UInt32 {
        let inks: [UInt32] = [0xE5383B, 0x2F7FE0, 0xF5871F, 0x3FA34D, 0x8E5BC8, 0x2E8FA8, 0xE0559A, 0xD98A00, 0x5A6BD6, 0xF2557F, 0x1F9E8F, 0xC0392B, 0x8B5A2B]
        return inks[Int(letter.unicodeScalars.first!.value - 65) % inks.count]
    }
    static func drawn(_ name: String) -> Bool { letter(name) != nil || ["ball", "cup"].contains(name) || paints[name] != nil || shapes[name] != nil || numbers.contains(name) || !name.allSatisfy(\.isASCII) }

    /// Copied from the web app's drawings.tsx, on its 200 x 200 grid.
    private static func draw(_ name: String, _ context: GraphicsContext, _ size: CGSize) {
        var g = context
        let s = min(size.width, size.height) / 200
        g.translateBy(x: (size.width - 200 * s) / 2, y: (size.height - 200 * s) / 2)
        g.scaleBy(x: s, y: s)
        context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(hex: name == "cup" ? 0xFFF1C9 : 0xE4F5FB)))
        if let paint = paints[name] {
            // A splash of paint.
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(hex: 0xFFF8E7)))
            g.fill("M100 22C128 20 140 44 160 52C186 62 184 96 176 116C168 140 180 160 156 176C132 190 112 172 94 180C70 190 40 178 34 152C28 128 14 112 26 86C38 60 48 50 68 36C78 28 88 22 100 22Z", paint)
            for (x, y, r) in [(176.0, 40.0, 10.0), (22.0, 172.0, 12.0), (186.0, 160.0, 7.0), (30.0, 40.0, 7.0)] { g.dot(x, y, r, Color(hex: paint)) }
            if name == "white" {
                // White on cream needs an outline to be seen.
                g.stroke(svgPath("M100 22C128 20 140 44 160 52C186 62 184 96 176 116C168 140 180 160 156 176C132 190 112 172 94 180C70 190 40 178 34 152C28 128 14 112 26 86C38 60 48 50 68 36C78 28 88 22 100 22Z"),
                         with: .color(Color(hex: 0xC9C2B4)), lineWidth: 4)
                for (x, y, r) in [(176.0, 40.0, 10.0), (22.0, 172.0, 12.0), (186.0, 160.0, 7.0), (30.0, 40.0, 7.0)] {
                    g.stroke(Path(ellipseIn: CGRect(x: x - r, y: y - r, width: 2 * r, height: 2 * r)), with: .color(Color(hex: 0xC9C2B4)), lineWidth: 3)
                }
            }
            g.dot(76, 66, 14, .white.opacity(0.55)); g.dot(98, 56, 7, .white.opacity(0.45))
            return
        }
        if let (shape, color) = shapes[name] {
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(hex: 0xFFF8E7)))
            let points = shape == .star
                ? (0..<10).map { k in let a = (-90 + 36 * Double(k)) * .pi / 180, r = k % 2 == 0 ? 80.0 : 34.0; return CGPoint(x: 100 + cos(a) * r, y: 108 + sin(a) * r) }
                : shape.corners.map { CGPoint(x: 100 + ($0.x - 0.5) * 150, y: 104 + ($0.y - 0.5) * 150) }
            let outline: Path = switch shape {
            case .circle: Path(ellipseIn: CGRect(x: 28, y: 32, width: 144, height: 144))
            case .oval: Path(ellipseIn: CGRect(x: 22, y: 56, width: 156, height: 104))
            case .heart: Path { p in p.addLines((0...60).map { let q = shape.point(Double($0) / 60); return CGPoint(x: 100 + (q.x - 0.5) * 156, y: 108 + (q.y - 0.5) * 150) }); p.closeSubpath() }
            case .moon: Path { p in p.addLines((0...80).map { let q = shape.point(Double($0) / 80); return CGPoint(x: 118 + (q.x - 0.5) * 156, y: 102 + (q.y - 0.5) * 156) }); p.closeSubpath() }
            default: Path { p in p.addLines(points); p.closeSubpath() }
            }
            g.fill(outline, with: .color(Color(hex: color)))
            g.stroke(outline, with: .color(.white.opacity(0.9)), style: StrokeStyle(lineWidth: 6, lineJoin: .round))
            // The shine sits well inside each shape.
            let shine: CGPoint = switch shape {
            case .triangle: CGPoint(x: 94, y: 82)
            case .star: CGPoint(x: 94, y: 78)
            case .oval: CGPoint(x: 66, y: 88)
            case .rectangle: CGPoint(x: 52, y: 80)
            case .diamond: CGPoint(x: 86, y: 76)
            case .moon: CGPoint(x: 66, y: 78)
            default: CGPoint(x: 70, y: 70)
            }
            g.dot(shine.x, shine.y, 10, .white.opacity(0.5))
            return
        }
        if let n = numbers.firstIndex(of: name) {
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(hex: 0xFFF8E7)))
            let colors: [UInt32] = [0xF28C28, 0xD6453D, 0x8268B8, 0x2E8FA8, 0x3FA34D, 0xE0559A, 0xD98A00, 0x5A6BD6, 0x1F9E8F, 0xC0392B]
            let ink = Color(hex: colors[n]), rows = n < 5 ? [n + 1] : [5, n - 4]
            g.draw(Text("\(n + 1)").font(.system(size: rows.count == 1 ? 130 : 112, weight: .heavy, design: .rounded)).foregroundStyle(ink),
                   at: CGPoint(x: 100, y: rows.count == 1 ? 84 : 74))
            // One dot for each: five in a row, then the rest below.
            for (r, count) in rows.enumerated() {
                let gap = 30.0, start = 100 - gap * Double(count - 1) / 2, y = rows.count == 1 ? 172.0 : 150 + 28 * Double(r)
                for k in 0..<count { g.dot(start + gap * Double(k), y, rows.count == 1 ? 11 : 10, ink) }
            }
            return
        }
        if let letter = letter(name) {
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(hex: 0xFFF8E7)))
            Glyph.draw(letter, g, CGRect(x: 0, y: 0, width: 200, height: 200))
            return
        }
        switch name {
        case "ball":
            g.translateBy(x: 100, y: 104); g.scaleBy(x: 1.32, y: 1.32)
            g.dot(0, 0, 50, Color(hex: 0x2B7FD6))
            g.clip(to: Path(ellipseIn: CGRect(x: -50, y: -50, width: 100, height: 100)))
            g.stroke("M-48-14C-20-30 20-30 48-14M-48 14C-20 30 20 30 48 14", 0xFFFFFF, 9)
            g.dot(-17, -29, 7, .white.opacity(0.8))
        case "cup":
            g.stroke("M140 76h14c34 0 34 56 0 56h-18", 0x178A6D, 15)
            g.fill("M44 52h102l-11 102c-1 8-6 12-14 12H69c-8 0-13-4-14-12z", 0x1FA884)
            g.fill(Path(ellipseIn: CGRect(x: 44, y: 42, width: 102, height: 24)), with: .color(Color(hex: 0x0F6E56)))
        default: assertionFailure("No picture called \(name)")
        }
    }
}

/// One emoji, or a few in a row, as a picture: "🦆🦆🦆" is three ducks.
private struct Emoji: View {
    let text: String
    let size: CGSize
    var body: some View {
        let things = text.map(String.init)
        let rows = things.count <= 2 ? [things] : [Array(things.prefix((things.count + 1) / 2)), Array(things.dropFirst((things.count + 1) / 2))]
        let across = CGFloat(rows.map(\.count).max() ?? 1), side = min(size.width, size.height)
        ZStack {
            Color(hex: 0xFFF8E7)
            VStack(spacing: side * 0.02) {
                ForEach(rows.indices, id: \.self) { r in
                    HStack(spacing: side * 0.02) { ForEach(rows[r].indices, id: \.self) { Text(rows[r][$0]) } }
                }
            }
            .font(.system(size: side * 0.62 / max(across, CGFloat(rows.count)) ))
        }
        .frame(width: size.width, height: size.height)
    }
}

/// A capital letter, for the games. The letter I gets its two short bars, so it isn't just a line.
struct Glyph: View {
    let letter: String
    var body: some View { Canvas { g, size in Self.draw(letter, g, CGRect(origin: .zero, size: size)) } }

    static func draw(_ letter: String, _ g: GraphicsContext, _ box: CGRect) {
        let side = min(box.width, box.height), ink = Color(hex: Picture.ink(letter))
        if letter == "I" {
            let p = Path { p in
                for (a, b) in [((0.5, 0.2), (0.5, 0.8)), ((0.33, 0.2), (0.67, 0.2)), ((0.33, 0.8), (0.67, 0.8))] {
                    p.move(to: CGPoint(x: box.midX + (a.0 - 0.5) * side, y: box.midY + (a.1 - 0.5) * side))
                    p.addLine(to: CGPoint(x: box.midX + (b.0 - 0.5) * side, y: box.midY + (b.1 - 0.5) * side))
                }
            }
            g.stroke(p, with: .color(ink), style: StrokeStyle(lineWidth: side * 0.14, lineCap: .round))
        } else {
            g.draw(Text(letter).font(.system(size: side * 0.98, weight: .heavy, design: .rounded)).foregroundStyle(ink), at: CGPoint(x: box.midX, y: box.midY))
        }
    }
}
