import XCTest

/// Opens one game of each kind, plays it to the end with real taps and drags,
/// and checks that Pip says the last line. Run on an iPhone 17e or an iPad simulator.
class Play: XCTestCase {
    var app: XCUIApplication!

    func open(_ lesson: Int, _ game: Int) {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["-lesson", "\(lesson)", "-game", "\(game)"]
        app.launch()
        sleep(8) // Pip asks first.
    }
    /// How much an iPad scales the page up, and the game area's size on the page before that.
    lazy var fit: Double = { let s = app.frame.size; return app.windows.firstMatch.horizontalSizeClass == .compact ? 1 : min(s.height / 844, s.width / 390) }()
    lazy var bw = fit == 1 ? 350 : min(600, app.frame.width / fit - 40)
    lazy var bh = fit == 1 ? 468 : 844 - 24 / fit - 195 - 100 - 20 / fit
    var puzzleSide: Double { min(bw, (bh - 34) / 1.225) }
    /// The game area on the screen.
    lazy var box = fit == 1 ? CGRect(x: 20, y: 242, width: 350, height: 468)
        : CGRect(x: app.frame.width / 2 - bw * fit / 2, y: 24 + 195 * fit, width: bw * fit, height: bh * fit)
    func at(_ x: Double, _ y: Double) -> XCUICoordinate {
        app.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: box.minX + x * box.width, dy: box.minY + y * box.height))
    }
    func points(_ x: Double, _ y: Double) -> XCUICoordinate { at(x / bw, y / bh) }
    func drag(_ a: XCUICoordinate, _ b: XCUICoordinate) { a.press(forDuration: 0.05, thenDragTo: b, withVelocity: 500, thenHoldForDuration: 0.05) }
    func said(_ text: String) -> Bool { app.staticTexts.containing(NSPredicate(format: "label CONTAINS %@", text)).firstMatch.exists }
    func expect(_ text: String, within: TimeInterval = 6) {
        XCTAssertTrue(app.staticTexts.containing(NSPredicate(format: "label CONTAINS %@", text)).firstMatch.waitForExistence(timeout: within), "never heard: \(text)")
    }
    func all(_ label: String) -> [XCUIElement] { app.buttons.matching(NSPredicate(format: "label == %@", label)).allElementsBoundByIndex }
    /// Where it is right now; things that float or pop up may be gone a moment later.
    func middle(_ e: XCUIElement) -> XCUICoordinate { spot(e.frame) }
    func spot(_ f: CGRect) -> XCUICoordinate {
        let safe = f.midX.isFinite && f.midY.isFinite ? CGVector(dx: f.midX, dy: f.midY) : CGVector(dx: box.midX, dy: box.minY)
        return app.coordinate(withNormalizedOffset: .zero).withOffset(safe)
    }
    func follow(_ n: Int, _ p: (Double) -> CGPoint) {
        for i in 0..<n { let a = p(Double(i) / Double(n)), b = p(Double(i + 1) / Double(n)); drag(points(a.x, a.y), points(b.x, b.y)) }
    }
    func join(_ things: [(String, String)], shadows: Bool) {
        for (a, b) in things {
            let found = { (n: String) in self.app.descendants(matching: .any).matching(NSPredicate(format: "label == %@", n)).allElementsBoundByIndex.filter { $0.frame.width > 40 } }
            let from = found(a).max { $0.frame.midX < $1.frame.midX }!, to = found(b).min { $0.frame.midX < $1.frame.midX }!
            drag(middle(from), middle(to)); sleep(1)
        }
    }
    func dots(_ p: [(Double, Double)]) { for d in p { points(bw / 2 + (d.0 - 0.5) * (min(bw, bh) - 76), bh / 2 + (d.1 - 0.5) * (min(bw, bh) - 76)).tap(); usleep(400_000) } }
}

final class Drawing: Play {

    func testPath() {
        open(0, 0)
        follow(16) { u in CGPoint(x: bw / 2 - cos(.pi * 2 * u) * (bw / 2 - 52), y: 52 + u * (bh - 104)) }
        expect("The lion is home!")
    }
    func testTraceCircle() {
        open(11, 4)
        let r = min(bw, bh) / 2 - 52
        follow(20) { u in let a = (u * 360 - 90) * .pi / 180; return CGPoint(x: bw / 2 + cos(a) * r, y: bh / 2 + sin(a) * r) }
        expect("Good flying")
    }
    func testTraceSpiral() {
        open(4, 4)
        let r = min(bw, bh) / 2 - 52
        follow(30) { u in let k = (1 - 0.96 * u).squareRoot(), a = (k * 720 - 90) * .pi / 180; return CGPoint(x: bw / 2 + cos(a) * r * k, y: bh / 2 + sin(a) * r * k) }
        expect("All curled up")
    }
    /// Three strokes. After each one, the ant jumps to where the next begins.
    func testTraceLetter() {
        open(74, 0)
        let side = min(bw, bh) - 104
        for (a, b) in [((0.5, 0.0), (0.08, 1.0)), ((0.5, 0.0), (0.92, 1.0)), ((0.23, 0.65), (0.77, 0.65))] {
            follow(6) { u in CGPoint(x: bw / 2 + (a.0 + (b.0 - a.0) * u - 0.5) * side, y: bh / 2 + (a.1 + (b.1 - a.1) * u - 0.5) * side) }
            sleep(1)
        }
        expect("You made a letter A")
    }
    /// One long curve, there and back.
    func testTraceCurve() {
        open(94, 0)
        let side = min(bw, bh) - 104
        follow(10) { u in
            let x: Double, y: Double
            if u < 0.14 { (x, y) = (0.14, u / 0.14 * 0.64) }
            else if u > 0.86 { (x, y) = (0.86, (1 - u) / 0.14 * 0.64) }
            else { let a = (1 - (u - 0.14) / 0.72) * .pi; (x, y) = (0.5 + cos(a) * 0.36, 0.64 + sin(a) * 0.36) }
            return CGPoint(x: bw / 2 + (x - 0.5) * side, y: bh / 2 + (y - 0.5) * side)
        }
        expect("You made a letter U")
    }
    func testDots() {
        open(8, 7)
        dots([(1, 0.08)]); expect("Find number one")
        dots([(0, 0.5), (0.34, 0.12), (0.66, 0.34), (1, 0.08), (1, 0.92), (0.66, 0.66), (0.34, 0.88)]); expect("It's a fish")
    }
    func testPaint() {
        open(7, 6)
        for i in 0..<14 { if i == 5 { app.buttons["Color 5"].tap() }; let y = 60 + Double(i % 7) * 40; drag(points(bw / 2 - 135, y), points(bw / 2 + 135, y + 10)) }
        expect("never saw a cow like that")
    }
    func testWipe() {
        open(3, 1)
        for y in stride(from: 0.2, through: 0.8, by: 0.15) { drag(at(0.06, y), at(0.94, y)) }
        expect("chilly penguin")
    }
    func testLight() {
        open(8, 3)
        let p = [(0.24, 0.18), (0.76, 0.3), (0.26, 0.8), (0.74, 0.78)]
        for i in 0..<4 { drag(at(0.5, 0.5), at(p[i].0, p[i].1)); sleep(1) }
        expect("Hello down there")
    }
    func testGather() {
        open(7, 1)
        for p in [(0.5, 0.4), (0.2, 0.12), (0.82, 0.2), (0.84, 0.74), (0.16, 0.66)] { drag(at(0.5, 0.95), at(p.0, p.1)); usleep(300_000) }
        expect("ate all the grass")
    }
}

final class Dragging: Play {
    func testFeed() {
        open(6, 1)
        drag(points(bw * 0.2, bh - 62), points(bw / 2, 160)); sleep(1)
        points(bw / 2, bh - 62).tap(); sleep(1); points(bw * 0.8, bh - 62).tap()
        expect("The pig loves apples")
    }
    func testPuzzle() {
        open(5, 6)
        let side = puzzleSide, half = side / 2, left = (bw - side) / 2
        for i in 0..<4 { drag(middle(app.descendants(matching: .any)["Puzzle piece \(i + 1)"]), points(left + half * (Double(i % 2) + 0.5), half * (Double(i / 2) + 0.5))); sleep(1) }
        expect("Swim, turtle, swim")
    }
    func testSort() {
        open(2, 3)
        at(0.8, 0.8).tap(); expect("The elephant is big. Try again")
        drag(at(0.5, 0.2), at(0.2, 0.8)); expect("Where does the ladybug go")
        for x in [0.8, 0.2, 0.8, 0.8] { at(x, 0.8).tap(); sleep(1) }
        expect("You sorted them all")
    }
    func testShadow() { open(2, 5); join([("elephant", "elephant"), ("duck", "duck"), ("lion", "lion")], shadows: true); expect("Every shadow has a friend") }
    func testMatch() { open(10, 3); join([("parrot", "🌳"), ("fish", "🌊"), ("rabbit", "🕳️")], shadows: false); expect("Everyone is home") }
    func testOrder() {
        open(5, 4)
        let big = min(bw * 0.46, bh * 0.42), gap = (bw - big * 2.1) / 4, sizes = [0.42, 0.68, 1.0]
        for (i, n) in ["Small", "Medium", "Big"].enumerated() {
            let e = app.descendants(matching: .any)[n].firstMatch
            let x = sizes.prefix(i).reduce(0, +) * big + gap * Double(i + 1) + sizes[i] * big / 2
            drag(middle(e), points(x, bh * 0.47 - sizes[i] * big / 2)); sleep(1)
        }
        expect("all in a row")
    }
    func testPull() {
        open(6, 2)
        drag(at(0.18, 0.6), at(0.18, 0.25)); sleep(1); drag(at(0.5, 0.6), at(0.5, 0.25)); sleep(1); at(0.82, 0.6).tap()
        expect("Three potatoes for dinner")
    }
    func testSticker() {
        open(5, 3)
        for i in 0..<5 { let x = bw * (Double(i) + 0.5) / 5; i % 2 == 0 ? drag(points(x, bh - 44), points(bw / 2 - 115 + 55 * Double(i), 120)) : points(x, bh - 44).tap(); usleep(500_000) }
        expect("What a fancy turtle")
    }
}

final class Tapping: Play {
    func testPop() {
        open(1, 0)
        for _ in 0..<60 where !said("Pop, pop, pop") {
            for n in ["duck", "🐥"] { if let f = all(n).map(\.frame).first(where: { $0.midY > box.minY + 48 * fit && $0.midY < box.maxY - 20 * fit }) { spot(f).tap() } }
        }
        expect("Pop, pop, pop")
    }
    func testHide() {
        open(5, 0)
        for round in 0..<3 {
            // The button with the turtle in it is the one she is behind.
            let b = app.buttons.containing(NSPredicate(format: "label CONTAINS 'turtle'")).firstMatch
            let c = app.buttons.matching(NSPredicate(format: "label CONTAINS 'turtle'")).firstMatch
            middle(c.exists ? c : b).tap(); sleep(round < 2 ? 5 : 1)
        }
        expect("Peekaboo, turtle")
    }
    func testMemory() {
        open(6, 5)
        var names: [Int: String] = [:]
        func spot(_ i: Int) -> XCUICoordinate { let s = min((bw - 12) / 2, (bh - 24) / 3); return points(bw / 2 + (i % 2 == 0 ? -1 : 1) * (s / 2 + 6), bh / 2 + Double(i / 2 - 1) * (s + 12)) }
        // Learn the cards two at a time, then match them.
        for k in stride(from: 0, to: 6, by: 2) {
            for i in [k, k + 1] {
                spot(i).tap()
                // Wait for the card to turn over; a busy Mac can be slow.
                for _ in 0..<12 where names[i] == nil {
                    usleep(150_000)
                    for n in ["pig", "cow", "chicken"] where all(n).contains(where: { $0.frame.contains(spot(i).screenPoint) }) { names[i] = n }
                }
            }
            sleep(2)
        }
        for n in ["pig", "cow", "chicken"] { for i in 0..<6 where names[i] == n { spot(i).tap() }; sleep(1) }
        expect("You found the whole farm")
    }
    func testCount() {
        open(1, 3)
        for p in [(0.2, 0.16), (0.78, 0.2), (0.5, 0.45), (0.18, 0.76)] { points(p.0 * bw, p.1 * (bh - 100)).tap(); usleep(500_000) }
        expect("How many?", within: 8)
        app.buttons["5"].tap(); expect("count them again")
        app.buttons["4"].tap(); expect("Four ducks!")
    }
    func testCatch() {
        open(3, 3)
        for _ in 0..<60 where !said("full tummy") {
            let f = app.descendants(matching: .any)["🐟"].firstMatch
            // The fish goes away after the last catch, so look once instead of checking and then reading.
            if let x = try? f.snapshot().frame.midX, x.isFinite { points((x - box.minX) / fit, bh - 68).tap() }
        }
        expect("full tummy")
    }
    func testPeek() {
        open(0, 3)
        for _ in 0..<60 where !said("every time") {
            let e = app.descendants(matching: .any).matching(NSPredicate(format: "label == 'lion'")).firstMatch
            if e.exists { middle(e).tap() }
        }
        expect("every time")
    }
    func testHatch() { open(1, 2); for _ in 0..<6 { at(0.5, 0.5).tap(); usleep(300_000) }; expect("Hello, duckling") }
    func testHop() { open(4, 0); for i in 1...5 { app.buttons["Step \(i)"].tap(); usleep(700_000) }; expect("across the pond") }
    func testMusic() {
        open(4, 6)
        for _ in 0..<13 { app.buttons["Lit drum"].firstMatch.tap(); usleep(300_000) }
        expect("good frog band")
    }
}

final class Choosing: Play {
    func testListen() {
        open(4, 2)
        for n in ["frog", "duck", "mouse"] { let b = app.buttons[n].firstMatch; XCTAssertTrue(b.waitForExistence(timeout: 8)); b.tap(); sleep(6) }
        expect("Your ears are working")
    }
    func testOdd() {
        open(6, 6)
        for n in ["chicken", "🌽", "pig"] { app.buttons[n].firstMatch.tap(); sleep(5) }
        expect("You have good eyes")
    }
    func testPattern() {
        open(11, 0)
        for n in ["🔴", "🔵", "🔵"] { app.buttons[n].firstMatch.tap(); sleep(5) }
        expect("Just like parrot feathers")
    }
    func testFeel() {
        open(100, 0)
        app.buttons["sleepy"].firstMatch.tap(); expect("That's the sleepy face")
        app.buttons["happy"].firstMatch.tap(); expect("How does the bunny feel", within: 8); sleep(6)
        app.buttons["sad"].firstMatch.tap(); expect("You know how friends feel")
    }
    func testMix() {
        open(4, 5)
        for half in ["Top", "Bottom"] {
            for _ in 0..<4 {
                let b = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", half)).firstMatch
                if b.label.hasSuffix("frog") { break }
                middle(b).tap(); sleep(1)
            }
        }
        expect("That's the frog")
    }
    func testHold() { open(2, 0); at(0.5, 0.86).press(forDuration: 2); XCTAssertFalse(said("Look how tall")); at(0.5, 0.86).press(forDuration: 5); expect("Look how tall") }
    func testMove() { open(2, 4); expect("Good stomping", within: 20) }
    func testFindAll() {
        open(7, 4)
        app.buttons["pig"].firstMatch.tap(); expect("Look again")
        for b in all("cow").map({ middle($0) }) { b.tap(); usleep(400_000) }
        expect("All the cows are here")
    }
    func testDoors() {
        open(7, 3)
        app.buttons["Door 1"].tap(); expect("Find number two")
        for n in [2, 4, 1] { app.buttons["Door \(n)"].tap(); sleep(1) }
        expect("Good night, barn")
    }
}

class WholeLesson: Play {

    /// A whole lesson, start to finish, using only the arrow.
    func testWholeLesson() { playLesson("9") }

    func playLesson(_ number: String) {
        continueAfterFailure = false
        app = XCUIApplication(); app.launchArguments = ["-lesson", number]; app.launch()
        // Questions wait for an answer; everywhere else the arrow comes by itself in under a minute.
        for _ in 0..<20 {
            let button = app.buttons.matching(NSPredicate(format: "label IN {'Next', 'Finish'}")).firstMatch
            let start = Date()
            // It grows from almost nothing, and asking about it before then is an error.
            while !(button.exists && button.isEnabled && button.frame.width > 60 && button.isHittable) {
                XCTAssertLessThan(Date().timeIntervalSince(start), 100, "the arrow never came")
                sleep(3)
                if app.staticTexts.containing(NSPredicate(format: "label BEGINSWITH 'Can you find' OR label BEGINSWITH 'Where ' OR label BEGINSWITH 'Which '")).firstMatch.exists, !button.isEnabled {
                    at(0.5, 0.2).tap(); sleep(2); if !button.isEnabled { at(0.5, 0.75).tap() }
                }
            }
            if button.label == "Finish" { return }
            button.tap(); sleep(1)
        }
        XCTFail("never reached the end")
    }
}

/// The newest lesson, start to finish, so new lessons get a whole run too.
final class NewestLesson: WholeLesson {
    override func testWholeLesson() { playLesson("last") }
}

/// The map at home: what she has played, what's next, and that tapping an animal starts its lesson.
final class Home: Play {
    func testMap() {
        continueAfterFailure = false
        app = XCUIApplication(); app.launchArguments = ["-finished", "a23-d004 a23-d001 "]; app.launch() // The lion was last, so the elephant is next.
        XCTAssertTrue(app.buttons["Animals"].waitForExistence(timeout: 10))
        app.buttons["Animals"].tap()
        let elephant = app.buttons["Elephant"]
        XCTAssertTrue(elephant.waitForExistence(timeout: 10))
        XCTAssertEqual(elephant.value as? String, "Play next")
        XCTAssertEqual(app.buttons["Lion"].value as? String, "Played")
        XCTAssertEqual(app.buttons["Giraffe"].value as? String, "Not played yet")
        elephant.tap()
        expect("Pip feels the ground shake", within: 10)
    }

    /// Each subject has its own trail, and its own next lesson.
    func testSubjects() {
        continueAfterFailure = false
        app = XCUIApplication(); app.launchArguments = ["-finished", "a23-d001 col-red "]; app.launch()
        XCTAssertTrue(app.buttons["Colors"].waitForExistence(timeout: 10))
        app.buttons["Colors"].tap()
        let blue = app.buttons["Blue"]
        XCTAssertTrue(blue.waitForExistence(timeout: 5))
        XCTAssertEqual(blue.value as? String, "Play next")
        XCTAssertEqual(app.buttons["Red"].value as? String, "Played")
        XCTAssertFalse(app.buttons["Elephant"].exists)
        app.buttons["Shapes"].tap()
        XCTAssertEqual(app.buttons["Circle"].value as? String, "Play next")
        app.buttons["Circle"].tap()
        expect("Pip is rolling a ball", within: 10)
    }

    /// Every button in the row at the bottom can be reached, also when the row has to slide.
    func testSubjectRow() {
        continueAfterFailure = false
        // Not launched with -subject: a setting given at launch can't be changed by tapping.
        app = XCUIApplication(); app.launch()
        XCTAssertTrue(app.buttons["Shapes"].firstMatch.waitForExistence(timeout: 10)); sleep(1)
        app.buttons["Shapes"].firstMatch.swipeRight(); sleep(1)
        app.buttons["Animals"].firstMatch.tap(); sleep(1)
        // Choosing one brings the next into view, so tapping along the row reaches the end.
        for name in ["Colors", "Numbers", "Shapes", "Letters", "Feelings", "Stories"] {
            let b = app.buttons[name].firstMatch
            XCTAssertTrue(app.frame.intersects(b.frame) && b.frame.minX < app.frame.maxX - 20, "\(name) is out of sight")
            app.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: min(b.frame.midX, app.frame.maxX - 32), dy: b.frame.midY)).tap(); sleep(1)
            XCTAssertTrue(app.buttons[name].firstMatch.isSelected, name)
        }
    }
}

/// Tapping Pip's words says what to do again.
final class Replaying: Play {
    private var speaker: XCUIElement { app.buttons["Say it again"].firstMatch }

    private let ducks = [(0.2, 0.16), (0.78, 0.2), (0.5, 0.45), (0.18, 0.76)]

    /// Pip's last words are "One!", but asking again gives the instructions.
    func testReplayInGame() {
        open(1, 3)
        points(ducks[0].0 * bw, ducks[0].1 * (bh - 100)).tap(); expect("One!"); sleep(2)
        speaker.tap(); expect("How many")
        XCTAssertFalse(said("One!"))
    }
    /// After she has counted them all, the question is how many, not how to count.
    func testReplayCurrentQuestion() {
        open(1, 3)
        for p in ducks { points(p.0 * bw, p.1 * (bh - 100)).tap(); usleep(500_000) }
        expect("How many?", within: 8); sleep(2)
        app.buttons["5"].tap(); expect("count them again"); sleep(3)
        speaker.tap()
        XCTAssertTrue(app.staticTexts["How many?"].waitForExistence(timeout: 5))
    }
    func testHintForNewUsers() {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["-lesson", "0", "-page", "0", "-replayed", "NO", "-replayHints", "0"]
        app.launch()
        expect("Tap Pip's words any time", within: 20)
        XCTAssertTrue(speaker.isHittable)
    }
}

/// The white arrow goes back one step, and steps she has done don't hold her up.
final class GoingBack: Play {
    private func step(_ n: Int) -> XCUIElement {
        app.descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH %@", "Step \(n) of")).firstMatch
    }
    func testBackAndForward() {
        continueAfterFailure = false
        app = XCUIApplication(); app.launchArguments = ["-lesson", "0", "-page", "1"]; app.launch()
        let back = app.buttons["Back"].firstMatch, next = app.buttons["Next"].firstMatch
        let ready = { (b: XCUIElement, t: TimeInterval) in
            self.wait(for: [self.expectation(for: NSPredicate(format: "isEnabled == true"), evaluatedWith: b)], timeout: t)
        }
        XCTAssertTrue(step(2).waitForExistence(timeout: 10))
        ready(next, 30); next.tap()
        XCTAssertTrue(step(3).waitForExistence(timeout: 5)); sleep(1)
        // Two quick taps go back only one step.
        back.doubleTap()
        XCTAssertTrue(step(2).waitForExistence(timeout: 5)); sleep(1)
        XCTAssertTrue(step(2).exists)
        // It's done already, so the arrow is there before Pip finishes talking.
        XCTAssertTrue(next.isEnabled); next.tap()
        XCTAssertTrue(step(3).waitForExistence(timeout: 5)); sleep(1)
        back.tap(); sleep(1); back.tap()
        XCTAssertTrue(step(1).waitForExistence(timeout: 5)); sleep(1)
        XCTAssertFalse(back.isEnabled && back.isHittable)
    }
}

/// The check mark goes home to the lesson she just did, with the next one on the trail in view.
final class ComingHome: Play {
    private func finish(_ lesson: Int, _ name: String) {
        continueAfterFailure = false
        app = XCUIApplication(); app.launchArguments = ["-finish", "\(lesson)"]; app.launch()
        let check = app.buttons["Finish"].firstMatch
        wait(for: [expectation(for: NSPredicate(format: "isEnabled == true"), evaluatedWith: check)], timeout: 40)
        check.tap(); sleep(3)
        let done = app.buttons[name].firstMatch
        let next = app.buttons.matching(NSPredicate(format: "value == 'Play next'")).firstMatch
        XCTAssertEqual(done.value as? String, "Played")
        XCTAssertTrue(done.isHittable, "can't see \(name)")
        XCTAssertTrue(next.isHittable, "can't see the next lesson")
        let gap = next.frame.midY - done.frame.midY
        XCTAssertTrue(gap > 50 && gap < 400, "the next lesson isn't the one after it: \(gap)")
    }
    func testFirstLesson() { finish(0, "Lion") }
    func testSeal() { finish(43, "Seal") }
    func testColor() { finish(44, "Red") }
    func testNumber() { finish(54, "One") }
    func testShape() { finish(64, "Circle") }
    func testLetter() { finish(74, "A") }
    func testFeeling() { finish(100, "Happy") }
    /// The very last lesson has nothing after it, so the first letter is next.
    func testLastLetter() { finishLast(99, "Z", next: "A") }
    func testLastFeeling() { finishLast(107, "Proud", next: "Happy") }
    /// Finishing number 10 doesn't count number 1 as done: that's the one to play next.
    func testNumberTen() { finishLast(63, "Ten", next: "One") }
    private func finishLast(_ lesson: Int, _ name: String, next: String) {
        continueAfterFailure = false
        app = XCUIApplication(); app.launchArguments = ["-finish", "\(lesson)"]; app.launch()
        let check = app.buttons["Finish"].firstMatch
        wait(for: [expectation(for: NSPredicate(format: "isEnabled == true"), evaluatedWith: check)], timeout: 40)
        check.tap(); sleep(3)
        XCTAssertEqual(app.buttons[name].firstMatch.value as? String, "Played")
        XCTAssertEqual(app.buttons[next].firstMatch.value as? String, "Play next")
    }
}

/// Whatever a lesson screen can do, it does in every subject. When you add a feature, check it here.
final class EverySubject: Play {
    private func check(_ lesson: Int) {
        continueAfterFailure = false
        app = XCUIApplication(); app.launchArguments = ["-lesson", "\(lesson)", "-page", "1"]; app.launch()
        let speaker = app.buttons["Say it again"].firstMatch, back = app.buttons["Back"].firstMatch, next = app.buttons["Next"].firstMatch
        XCTAssertTrue(speaker.waitForExistence(timeout: 10)); XCTAssertTrue(speaker.isHittable)
        wait(for: [expectation(for: NSPredicate(format: "isEnabled == true"), evaluatedWith: next)], timeout: 40)
        speaker.tap()
        XCTAssertTrue(back.isHittable); back.tap()
        XCTAssertTrue(app.descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH 'Step 1 of'")).firstMatch.waitForExistence(timeout: 5)); sleep(1)
        XCTAssertFalse(back.isEnabled && back.isHittable)
        XCTAssertTrue(speaker.isHittable)
    }
    func testAnimal() { check(20) }
    func testColor() { check(46) }
    func testNumber() { check(57) }
    func testShape() { check(68) }
    func testLetter() { check(76) }
    func testFeeling() { check(102) }
}

/// Each lesson's video plays once. After that the lesson has one step fewer.
final class VideoOnce: Play {
    private func steps(_ lesson: Int, watched: String) -> Int {
        app = XCUIApplication(); app.launchArguments = ["-lesson", "\(lesson)", "-watched", watched]; app.launch()
        let trail = app.descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH 'Step 1 of'")).firstMatch
        XCTAssertTrue(trail.waitForExistence(timeout: 10))
        return Int(trail.label.split(separator: " ").last ?? "") ?? 0
    }
    func testEverySubject() throws {
        try XCTSkipIf(Bundle(for: Self.self).bundleIdentifier?.contains("hellopip") == true, "Hello Pip has no videos")
        for (lesson, id) in [(0, "a23-d001"), (44, "col-red"), (54, "num-1"), (64, "shp-circle"), (74, "let-a"), (100, "feel-happy")] {
            let before = steps(lesson, watched: "another")
            XCTAssertGreaterThan(before, 5)
            XCTAssertEqual(steps(lesson, watched: "another \(id)"), before - 1, "\(id) still offers its video")
        }
    }
}

/// The bookshelf: Pip reads one story from cover to end, and another is read without Pip.
final class Stories: Play {
    private func tap(_ name: String, within: TimeInterval = 5) {
        let b = app.buttons[name].firstMatch
        XCTAssertTrue(b.waitForExistence(timeout: within), "no button: \(name)"); b.tap(); sleep(1)
    }
    func testReadToMe() {
        continueAfterFailure = false
        app = XCUIApplication(); app.launchArguments = ["-storiesRead", ""]; app.launch()
        tap("Stories", within: 10)
        for title in ["The Little Red Hen", "The Three Bears", "The Three Little Pigs", "The Lion and the Mouse"] { XCTAssertTrue(app.buttons[title].exists, title) }
        XCTAssertEqual(app.buttons["The Lion and the Mouse"].value as? String, "Not read yet")
        tap("The Lion and the Mouse"); tap("Read to me")
        expect("A big lion was fast asleep.")
        for _ in 0..<8 { tap("Next") }
        expect("The end!")
        tap("Finish")
        XCTAssertTrue(app.buttons["The Lion and the Mouse"].waitForExistence(timeout: 5))
        // The next test starts on the animals again.
        tap("Animals"); XCTAssertTrue(app.buttons["Lion"].waitForExistence(timeout: 5))
    }
    func testReadItMyself() {
        continueAfterFailure = false
        app = XCUIApplication(); app.launchArguments = ["-subject", "stories"]; app.launch()
        tap("The Little Red Hen", within: 10); tap("I'll read it")
        expect("Once there was a little red hen.")
        tap("Next"); expect("she found some wheat seeds")
        tap("Read this page"); tap("Back"); expect("Once there was a little red hen.")
        tap("Leave story"); tap("Leave")
        XCTAssertTrue(app.buttons["The Little Red Hen"].waitForExistence(timeout: 5))
    }
}
