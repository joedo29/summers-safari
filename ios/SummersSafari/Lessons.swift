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
    var reviewOf: String?
}

enum Library {
    /// To add a lesson: add its id here and describe its scene below.
    static let order = ["a23-d001", "a23-d036"]
    static let extras: [String: LessonExtras] = [
        "a23-d001": LessonExtras(
            scene: .savanna, color: Color(hex: 0xF29A2E),
            playLine: "Tap the lion! Make the lion roar!",
            video: Video(youtubeID: "kVHPCpTyaBY", title: "Play Pretend Zoo", from: "Ms. Rachel, on Netflix Jr.")),
        "a23-d036": LessonExtras(
            scene: .ocean, color: Color(hex: 0x1F86C9),
            playLine: "Tap the shark! Make the shark swish!",
            video: Video(youtubeID: "0IDLVs2gJDk", title: "Cookie Shark", from: "Sesame Street"),
            reviewOf: "a23-d001"),
    ]
    static let lessons: [Lesson] = {
        guard let url = Bundle.main.url(forResource: "lessons", withExtension: "json") else { assertionFailure("lessons.json is missing"); return [] }
        let all: [Lesson]
        do { all = try JSONDecoder().decode([Lesson].self, from: Data(contentsOf: url)) }
        catch { assertionFailure("lessons.json: \(error)"); return [] }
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
