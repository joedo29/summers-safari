import SwiftUI

// The parts of curriculum/age-2-3/lessons.json that this app uses.
struct Lesson: Decodable, Identifiable {
    let id: String
    let animal: String
    /// Weekly recap lessons have none.
    var reviewPrompt: Round?
    let steps: [Step]
    let parentActivity: Activity

    struct Step: Decodable {
        let type: String
        var narration: [String]?
        var media: [String]?
        var parentPrompt: String?
        var soundEffect: String?
        var rounds: [Round]?
    }
    struct Choice: Decodable, Identifiable {
        let media: String
        let correct: Bool
        var id: String { media }
    }
    struct Round: Decodable {
        let prompt: String
        let choices: [Choice]
        var correctFeedback: String?
        var gentleFeedback: String?
        var answer: String?
        var praise: String { correctFeedback ?? answer ?? "You found it!" }
        var help: String { gentleFeedback ?? answer ?? "Here it is!" }

        /// What Pip says about a choice. `extra` is the picture this app added to the curriculum's two.
        func reply(to choice: Choice, extra: String?) -> String {
            if choice.correct { return praise }
            guard choice.media == extra, let right = choices.first(where: \.correct) else { return help }
            let name = { (media: String) in media.split(separator: "-").first.map(String.init) ?? media }
            return "That's the \(name(choice.media)). Here's the \(name(right.media))!"
        }
    }
    struct Activity: Decodable { let title, instructions, say: String }

    func step(_ type: String) -> Step? { steps.first { $0.type == type } }
}

struct Video { let youtubeID, title, from: String }

/// What the native app adds to a lesson from the shared curriculum.
struct LessonExtras {
    let scene: SceneKind
    let color: Color
    /// A second thing to try on the animal's own picture.
    let playLine: String
    let video: Video
    /// A third, trickier picture for each question.
    let distractors: [String]
    /// For an animal whose sound isn't in the curriculum.
    var playSound: String?
}

enum Library {
    /// To add a lesson: add its id here and describe its scene below.
    /// Its games go in GameList.swift.
    static let order = ["a23-d001", "a23-d004", "a23-d008", "a23-d015", "a23-d022", "a23-d025", "a23-d029", "a23-d032", "a23-d036", "a23-d039", "a23-d043", "a23-d046", "a23-d050", "a23-d141"]
    static let extras: [String: LessonExtras] = [
        "a23-d001": LessonExtras(
            scene: .savanna, color: Color(hex: 0xF29A2E), playLine: "Tap the lion! Make the lion roar!",
            video: Video(youtubeID: "kVHPCpTyaBY", title: "Play Pretend Zoo", from: "Ms. Rachel, on Netflix Jr."),
            distractors: ["elephant", "gorilla"]),
        "a23-d004": LessonExtras(
            scene: .pond, color: Color(hex: 0x2E8FA8), playLine: "Tap the duck! Make the duck quack!",
            video: Video(youtubeID: "w6CX_atYwus", title: "Elmo's Ducks", from: "Sesame Street"),
            distractors: ["penguin", "frog"]),
        "a23-d008": LessonExtras(
            scene: .savanna, color: Color(hex: 0x8268B8), playLine: "Tap the elephant! Make the elephant trumpet!",
            video: Video(youtubeID: "_GWYDWgMEiw", title: "Homer the Pet Elephant", from: "Sesame Street"),
            distractors: ["gorilla", "cow"]),
        "a23-d015": LessonExtras(
            scene: .ice, color: Color(hex: 0x3A8FD0), playLine: "Tap the penguin! Make the penguin slide!",
            video: Video(youtubeID: "ifTDDvEqU-0", title: "Zero Penguins at the Movies", from: "Sesame Street"),
            distractors: ["parrot", "whale"]),
        "a23-d022": LessonExtras(
            scene: .pond, color: Color(hex: 0x3E9B57), playLine: "Tap the frog! Make the frog croak!",
            video: Video(youtubeID: "pI5QX13eluQ", title: "Do-op Hop with Kermit", from: "Sesame Street"),
            distractors: ["turtle", "duck"]),
        "a23-d025": LessonExtras(
            scene: .pond, color: Color(hex: 0x7A8F2E), playLine: "Tap the turtle! Make the turtle wiggle!",
            video: Video(youtubeID: "Ck_D9Zh8zAA", title: "12 Tiny Turtles", from: "Sesame Street"),
            distractors: ["rabbit", "fish"]),
        "a23-d029": LessonExtras(
            scene: .farm, color: Color(hex: 0xD9688A), playLine: "Tap the pig! Make the pig oink!",
            video: Video(youtubeID: "AZwskb8_2H8", title: "Old MacDonald Had a Farm", from: "Sesame Street"),
            distractors: ["cow", "chicken"]),
        "a23-d032": LessonExtras(
            scene: .farm, color: Color(hex: 0x4B7F3A), playLine: "Tap the cow! Make the cow moo!",
            video: Video(youtubeID: "wfIImuOW44w", title: "Farm Animal Song", from: "Sesame Street"),
            distractors: ["elephant", "pig"]),
        "a23-d036": LessonExtras(
            scene: .ocean, color: Color(hex: 0x1F86C9), playLine: "Tap the shark! Make the shark swish!",
            video: Video(youtubeID: "0IDLVs2gJDk", title: "Cookie Shark", from: "Sesame Street"),
            distractors: ["whale", "turtle-swimming"]),
        "a23-d039": LessonExtras(
            scene: .ocean, color: Color(hex: 0x2E5FA8), playLine: "Tap the whale! Make the whale sing!",
            video: Video(youtubeID: "FV5-N1wykfU", title: "Elmo and Whale", from: "Sesame Street"),
            distractors: ["shark", "penguin-swimming"]),
        "a23-d043": LessonExtras(
            scene: .jungle, color: Color(hex: 0x5A6470), playLine: "Tap the gorilla! Make the gorilla dance!",
            video: Video(youtubeID: "Mk3BUMHjOSU", title: "5 Little Monkeys", from: "Sesame Street"),
            distractors: ["lion", "elephant"]),
        "a23-d046": LessonExtras(
            scene: .jungle, color: Color(hex: 0xD6453D), playLine: "Tap the parrot! Make the parrot squawk!",
            video: Video(youtubeID: "4EZcsZbluFE", title: "You Can Be a Birdketeer", from: "Sesame Street"),
            distractors: ["chicken", "penguin"]),
        "a23-d050": LessonExtras(
            scene: .longAgo, color: Color(hex: 0x3E9B57), playLine: "Tap the dinosaur! Make the dinosaur stomp!",
            video: Video(youtubeID: "mCBtRUsGQzk", title: "Do the Dinosaur Dance", from: "Sesame Street"),
            distractors: ["elephant", "turtle"], playSound: "dinosaur-stomp"),
        "a23-d141": LessonExtras(
            scene: .forest, color: Color(hex: 0x5B5FB0), playLine: "Tap the wolf! Make the wolf howl!",
            video: Video(youtubeID: "7gRO3rq2tBU", title: "One Big Family Song", from: "Sesame Street"),
            distractors: ["lion", "rabbit"]),
    ]
    static let lessons: [Lesson] = {
        let all = ["lessons", "more-lessons"].flatMap { file -> [Lesson] in
            guard let url = Bundle.main.url(forResource: file, withExtension: "json") else { assertionFailure("\(file).json is missing"); return [] }
            do { return try JSONDecoder().decode([Lesson].self, from: Data(contentsOf: url)) }
            catch { assertionFailure("\(file).json: \(error)"); return [] }
        }
        return order.compactMap { id in all.first { $0.id == id } }
    }()
}

extension Color {
    init(hex: UInt32) {
        self.init(red: Double(hex >> 16 & 255) / 255, green: Double(hex >> 8 & 255) / 255, blue: Double(hex & 255) / 255)
    }
    static let ink = Color(hex: 0x10304A)
    static let cream = Color(hex: 0xFFF8E7)
    static let sun = Color(hex: 0xFFD45E)
}
