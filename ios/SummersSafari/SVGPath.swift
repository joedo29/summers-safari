import SwiftUI

/// Reads SVG path data, so drawings match the web app exactly. No arcs.
func svgPath(_ d: String) -> Path {
    var path = Path()
    let c = Array(d)
    var i = 0
    var command: Character = "M"
    var p = CGPoint.zero, start = CGPoint.zero, lastControl: CGPoint?

    func skip() { while i < c.count, c[i] == " " || c[i] == "," || c[i] == "\n" { i += 1 } }
    func number() -> CGFloat {
        skip()
        var s = ""
        while i < c.count {
            if c[i].isNumber || (c[i] == "-" && s.isEmpty) || (c[i] == "." && !s.contains(".")) { s.append(c[i]); i += 1 } else { break }
        }
        return CGFloat(Double(s) ?? 0)
    }
    func point(_ relative: Bool) -> CGPoint {
        let x = number(), y = number()
        return relative ? CGPoint(x: p.x + x, y: p.y + y) : CGPoint(x: x, y: y)
    }

    while true {
        skip()
        guard i < c.count else { break }
        if c[i].isLetter { command = c[i]; i += 1 }
        else if !(c[i].isNumber || c[i] == "-" || c[i] == ".") { assertionFailure("Unexpected path data: \(d)"); break }
        let relative = command.isLowercase
        var control: CGPoint?
        switch command.lowercased() {
        case "m":
            p = point(relative); start = p; path.move(to: p)
            command = relative ? "l" : "L"
        case "l": p = point(relative); path.addLine(to: p)
        case "h": p.x = number() + (relative ? p.x : 0); path.addLine(to: p)
        case "v": p.y = number() + (relative ? p.y : 0); path.addLine(to: p)
        case "c", "s":
            let a = command.lowercased() == "c" ? point(relative)
                : lastControl.map { CGPoint(x: 2 * p.x - $0.x, y: 2 * p.y - $0.y) } ?? p
            let b = point(relative), end = point(relative)
            path.addCurve(to: end, control1: a, control2: b)
            p = end; control = b
        case "z": path.closeSubpath(); p = start
        default: assertionFailure("Unsupported path command \(command)"); return path
        }
        lastControl = control
    }
    return path
}

extension GraphicsContext {
    func fill(_ d: String, _ color: UInt32) { fill(svgPath(d), with: .color(Color(hex: color))) }
    func stroke(_ d: String, _ color: UInt32, _ width: CGFloat) {
        stroke(svgPath(d), with: .color(Color(hex: color)), style: StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round))
    }
    func dot(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat, _ color: Color) {
        fill(Path(ellipseIn: CGRect(x: x - r, y: y - r, width: 2 * r, height: 2 * r)), with: .color(color))
    }
    func turned(_ degrees: Double, _ x: CGFloat, _ y: CGFloat) -> GraphicsContext {
        var g = self
        g.translateBy(x: x, y: y); g.rotate(by: .degrees(degrees)); g.translateBy(x: -x, y: -y)
        return g
    }
}
