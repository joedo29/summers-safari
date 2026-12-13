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
    /// Played in this order, one after each of the lesson's own activities.
    let games: [Game]
    /// A third, trickier picture for each question.
    let distractors: [String]
    var reviewOf: String?
    /// For an animal whose sound isn't in the curriculum.
    var playSound: String?
}

enum Library {
    /// To add a lesson: add its id here and describe its scene below.
    static let order = ["a23-d001", "a23-d036", "a23-d050", "a23-d141"]
    static let extras: [String: LessonExtras] = [
        "a23-d001": LessonExtras(
            scene: .savanna, color: Color(hex: 0xF29A2E),
            playLine: "Tap the lion! Make the lion roar!",
            video: Video(youtubeID: "kVHPCpTyaBY", title: "Play Pretend Zoo", from: "Ms. Rachel, on Netflix Jr."),
            games: [
                .path(ask: "Help the lion walk home to the family. Follow the path!", traveler: "lion", goal: "many-lions",
                      bends: 2, color: Color(hex: 0xF29A2E), end: "The lion is home! Good following."),
                .feed(ask: "The lion is hungry! Feed the lion three pieces of meat.", mouth: "lion-mouth", food: .meat, sound: "lion-roar",
                      end: "Yum! The meat is all gone."),
                .puzzle(ask: "Uh oh, the picture is in pieces! Can you fix the lion?", picture: "lion", end: "You made a lion!"),
            ],
            distractors: ["elephant", "gorilla"]),
        "a23-d036": LessonExtras(
            scene: .ocean, color: Color(hex: 0x1F86C9),
            playLine: "Tap the shark! Make the shark swish!",
            video: Video(youtubeID: "0IDLVs2gJDk", title: "Cookie Shark", from: "Sesame Street"),
            games: [
                .path(ask: "Help the shark swim down to the reef. Follow the path!", traveler: "shark", goal: "fish-in-anemone",
                      bends: 3, color: Color(hex: 0x35B37E), end: "The shark made it! Good swimming."),
                .sort(ask: "Who lives in the sea? Who lives on the land? Move the fish home.",
                      animals: [.init(name: "fish", sea: true), .init(name: "cow", sea: false), .init(name: "whale", sea: true),
                                .init(name: "lion", sea: false), .init(name: "shark", sea: true)],
                      end: "The shark lives in the sea. Everyone is home!"),
                .puzzle(ask: "Uh oh, the picture is in pieces! Can you fix the shark?", picture: "shark-teeth", end: "You made a shark!"),
            ],
            distractors: ["whale", "turtle-swimming"],
            reviewOf: "a23-d001"),
        "a23-d050": LessonExtras(
            scene: .longAgo, color: Color(hex: 0x3E9B57),
            playLine: "Tap the dinosaur! Make the dinosaur stomp!",
            video: Video(youtubeID: "mCBtRUsGQzk", title: "Do the Dinosaur Dance", from: "Sesame Street"),
            games: [
                .path(ask: "The dinosaur wants to eat. Follow the path to the tall tree!", traveler: "dinosaur", goal: "dinosaur-b",
                      bends: 3, color: Color(hex: 0x6FB04A), end: "The dinosaur found the tree! Good following."),
                .feed(ask: "The dinosaur is hungry! Feed the dinosaur three leaves.", mouth: "dinosaur-head", food: .leaf, sound: nil,
                      end: "Munch, munch! The leaves are all gone."),
                .puzzle(ask: "Uh oh, the picture is in pieces! Can you fix the dinosaur?", picture: "dinosaur-puzzle", end: "You made a dinosaur!"),
            ],
            distractors: ["elephant", "turtle"],
            reviewOf: "a23-d036", playSound: "dinosaur-stomp"),
        "a23-d141": LessonExtras(
            scene: .forest, color: Color(hex: 0x5B5FB0),
            playLine: "Tap the wolf! Make the wolf howl!",
            video: Video(youtubeID: "7gRO3rq2tBU", title: "One Big Family Song", from: "Sesame Street"),
            games: [
                .path(ask: "The wolf is looking for the pack. Follow the path!", traveler: "wolf", goal: "wolf-pack",
                      bends: 3, color: Color(hex: 0x7C83DB), end: "The wolf found the pack! Good following."),
                .listen(ask: "Listen! Who said that?", rounds: [
                    .init(animal: "cow", sound: "cow-moo", others: ["wolf", "duck"]),
                    .init(animal: "wolf", sound: "wolf-howl", others: ["pig", "cow"]),
                    .init(animal: "duck", sound: "duck-quack", others: ["lion", "pig"]),
                    .init(animal: "lion", sound: "lion-roar", others: ["duck", "wolf"]),
                ], end: "Good listening! You heard them all."),
                .puzzle(ask: "Uh oh, the picture is in pieces! Can you fix the wolf?", picture: "wolf", end: "You made a wolf!"),
            ],
            distractors: ["lion", "rabbit"],
            reviewOf: "a23-d050"),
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
