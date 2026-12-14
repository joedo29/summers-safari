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
                    .offset(x: (box.size.width - side) / 2, y: (box.size.height - side) * (Self.focus[name] ?? 0.5))
            } else { Canvas { g, size in Self.draw(name, g, size) } }
        }
        .clipped()
        .accessibilityElement()
        .accessibilityLabel(name.replacingOccurrences(of: "-", with: " "))
        .accessibilityAddTraits(.isImage)
    }

    /// "Cute" comes first: baby animals that stand in for the web app's photos of the same name.
    static func load(_ name: String, from folders: [String] = ["Cute", "photos", "Art"]) -> UIImage? {
        let key = (folders[0] + name) as NSString
        if let hit = cache.object(forKey: key) { return hit }
        guard let path = folders.lazy.compactMap({ Bundle.main.path(forResource: name, ofType: "webp", inDirectory: $0) }).first,
              let image = UIImage(contentsOfFile: path) else { return nil }
        cache.setObject(image, forKey: key)
        return image
    }

    /// Copied from the web app's drawings.tsx, on its 200 x 200 grid.
    private static func draw(_ name: String, _ context: GraphicsContext, _ size: CGSize) {
        var g = context
        let s = min(size.width, size.height) / 200
        g.translateBy(x: (size.width - 200 * s) / 2, y: (size.height - 200 * s) / 2)
        g.scaleBy(x: s, y: s)
        context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(hex: name == "cup" ? 0xFFF1C9 : 0xE4F5FB)))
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
