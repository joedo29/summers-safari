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
    var video: Video?
    /// A third, trickier picture for each question.
    let distractors: [String]
    /// For an animal whose sound isn't in the curriculum.
    var playSound: String?
}

/// What a lesson teaches. Each subject has its own trail on the home map.
enum Subject: String, CaseIterable {
    case animals, colors, numbers, shapes
    static func of(_ id: String) -> Subject {
        id.hasPrefix("col-") ? .colors : id.hasPrefix("num-") ? .numbers : id.hasPrefix("shp-") ? .shapes : .animals
    }
    var title: String { rawValue.capitalized }
    var icon: String {
        switch self { case .animals: "pawprint.fill"; case .colors: "paintpalette.fill"; case .numbers: "textformat.123"; case .shapes: "triangle.fill" }
    }
    var color: UInt32 {
        switch self { case .animals: 0xF28C28; case .colors: 0xD6453D; case .numbers: 0x2E8FA8; case .shapes: 0x3FA34D }
    }
}

enum Library {
    /// To add a lesson: add its id here and describe its scene below.
    /// Its games go in GameList.swift.
    static let order = ["a23-d001", "a23-d004", "a23-d008", "a23-d015", "a23-d022", "a23-d025", "a23-d029", "a23-d032", "a23-d036", "a23-d039", "a23-d043", "a23-d046", "a23-d050", "a23-d141",
                              "a23-d142", "a23-d011", "a23-d144", "a23-d018", "a23-d143", "a23-d053", "a23-d146", "a23-d057", "a23-d145", "a23-d060",
                              "a23-d147", "a23-d148", "a23-d149", "a23-d150", "a23-d151", "a23-d152", "a23-d153", "a23-d154", "a23-d155", "a23-d156",
                              "a23-d157", "a23-d158", "a23-d159", "a23-d160", "a23-d161", "a23-d162", "a23-d163", "a23-d164", "a23-d165", "a23-d166",
                              "col-red", "col-blue", "col-yellow", "col-green", "col-orange", "col-purple", "col-pink", "col-brown", "col-black", "col-white",
                              "num-1", "num-2", "num-3", "num-4", "num-5", "num-6", "num-7", "num-8", "num-9", "num-10",
                              "shp-circle", "shp-square", "shp-triangle", "shp-star", "shp-heart", "shp-oval", "shp-rectangle", "shp-diamond", "shp-moon", "shp-hexagon"]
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
            distractors: ["parrot", "whale"], playSound: "penguin-slide"),
        "a23-d022": LessonExtras(
            scene: .pond, color: Color(hex: 0x3E9B57), playLine: "Tap the frog! Make the frog croak!",
            video: Video(youtubeID: "pI5QX13eluQ", title: "Do-op Hop with Kermit", from: "Sesame Street"),
            distractors: ["turtle", "duck"]),
        "a23-d025": LessonExtras(
            scene: .pond, color: Color(hex: 0x7A8F2E), playLine: "Tap the turtle! Make the turtle wiggle!",
            video: Video(youtubeID: "Ck_D9Zh8zAA", title: "12 Tiny Turtles", from: "Sesame Street"),
            distractors: ["rabbit", "fish"], playSound: "turtle-wiggle"),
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
            distractors: ["whale", "turtle-swimming"], playSound: "shark-swish"),
        "a23-d039": LessonExtras(
            scene: .ocean, color: Color(hex: 0x2E5FA8), playLine: "Tap the whale! Make the whale sing!",
            video: Video(youtubeID: "FV5-N1wykfU", title: "Elmo and Whale", from: "Sesame Street"),
            distractors: ["shark", "penguin-swimming"]),
        "a23-d043": LessonExtras(
            scene: .jungle, color: Color(hex: 0x5A6470), playLine: "Tap the gorilla! Make the gorilla dance!",
            video: Video(youtubeID: "Mk3BUMHjOSU", title: "5 Little Monkeys", from: "Sesame Street"),
            distractors: ["lion", "elephant"], playSound: "gorilla-drum"),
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
        "a23-d142": LessonExtras(
            scene: .garden, color: Color(hex: 0xD98E2B), playLine: "Tap the puppy! Make the puppy bark!",
            video: Video(youtubeID: "7dPm5dLEwwQ", title: "Has Anybody Seen My Dog?", from: "Sesame Street"),
            distractors: ["cat", "rabbit"]),
        "a23-d011": LessonExtras(
            scene: .garden, color: Color(hex: 0xD6453D), playLine: "Tap the ladybug! Make the ladybug fly!",
            video: Video(youtubeID: "vX9J7WcYtxI", title: "Ladybugs' Picnic", from: "Sesame Street"),
            distractors: ["frog", "mouse"], playSound: "ladybug-buzz"),
        "a23-d144": LessonExtras(
            scene: .farm, color: Color(hex: 0x9B6B3F), playLine: "Tap the foal! Make the foal neigh!",
            video: Video(youtubeID: "1wWq48CC9zk", title: "Dance Like a Horse!", from: "Sesame Street"),
            distractors: ["cow", "dog"]),
        "a23-d018": LessonExtras(
            scene: .ocean, color: Color(hex: 0xF28C28), playLine: "Tap the fish! Make the fish swim!",
            video: Video(youtubeID: "vDG1rg6qCj4", title: "Seven Fish Song with Elmo", from: "Sesame Street"),
            distractors: ["shark", "turtle-swimming"], playSound: "fish-bubbles"),
        "a23-d143": LessonExtras(
            scene: .garden, color: Color(hex: 0x8E6FC9), playLine: "Tap the kitten! Make the kitten meow!",
            video: Video(youtubeID: "ciF2urs5C9g", title: "Cuatro Gatos (Four Cats)", from: "Sesame Street"),
            distractors: ["dog", "mouse"]),
        "a23-d053": LessonExtras(
            scene: .farm, color: Color(hex: 0xE0A030), playLine: "Tap the chicken! Make the chicken cluck!",
            video: Video(youtubeID: "7o53S5JROfg", title: "Go Chickens", from: "Sesame Street"),
            distractors: ["duck", "parrot"]),
        "a23-d146": LessonExtras(
            scene: .forest, color: Color(hex: 0x6A5BB0), playLine: "Tap the owl! Make the owl hoot!",
            video: Video(youtubeID: "TpGtSjvDiM0", title: "Good Night, Wake Up with Hoots the Owl", from: "Sesame Street"),
            distractors: ["parrot", "chicken"]),
        "a23-d057": LessonExtras(
            scene: .garden, color: Color(hex: 0xC9824F), playLine: "Tap the bunny! Make the bunny hop!",
            video: Video(youtubeID: "2lF-NUm1wAc", title: "Cookie Bunny Is Coming to Town", from: "Sesame Street"),
            distractors: ["mouse", "cat"], playSound: "rabbit-boing"),
        "a23-d145": LessonExtras(
            scene: .farm, color: Color(hex: 0x6FAF4A), playLine: "Tap the lamb! Make the lamb baa!",
            video: Video(youtubeID: "xONikEykMaU", title: "Ernie Counts Sheep", from: "Sesame Street"),
            distractors: ["dog", "cow"]),
        "a23-d060": LessonExtras(
            scene: .forest, color: Color(hex: 0x8B7A6A), playLine: "Tap the mouse! Make the mouse squeak!",
            video: Video(youtubeID: "2Ak-rGivF78", title: "The Farmer in the Dell", from: "Sesame Street"),
            distractors: ["rabbit", "owl"]),
        "a23-d147": LessonExtras(
            scene: .savanna, color: Color(hex: 0xE0A84A), playLine: "Tap the giraffe! Make the giraffe munch!",
            video: Video(youtubeID: "DKoEtcMxySk", title: "Take a Safari!", from: "Sesame Street"),
            distractors: ["elephant", "zebra"], playSound: "giraffe-munch"),
        "a23-d148": LessonExtras(
            scene: .jungle, color: Color(hex: 0xB07A4A), playLine: "Tap the monkey! Make the monkey say ooh ooh!",
            video: Video(youtubeID: "kDt6Awnex0A", title: "Kermit Counts Monkeys", from: "Sesame Street"),
            distractors: ["gorilla", "parrot"]),
        "a23-d149": LessonExtras(
            scene: .garden, color: Color(hex: 0xE8B020), playLine: "Tap the bee! Make the bee buzz!",
            video: Video(youtubeID: "azBiHYRV2Mw", title: "Honeybee Hullaballoo", from: "Sesame Street"),
            distractors: ["ladybug", "butterfly"]),
        "a23-d150": LessonExtras(
            scene: .savanna, color: Color(hex: 0x4A4A5A), playLine: "Tap the zebra! Make the zebra run!",
            video: Video(youtubeID: "pQZl9fRCQbo", title: "Z Zebra Song", from: "Sesame Street"),
            distractors: ["horse", "giraffe"], playSound: "zebra-gallop"),
        "a23-d151": LessonExtras(
            scene: .ocean, color: Color(hex: 0xE0607E), playLine: "Tap the octopus! Make the octopus wiggle!",
            video: Video(youtubeID: "WXjbcANwKDw", title: "All Around the Ocean Song", from: "Sesame Street"),
            distractors: ["fish", "shark"], playSound: "octopus-bloop"),
        "a23-d152": LessonExtras(
            scene: .forest, color: Color(hex: 0x7A5240), playLine: "Tap the bear! Make the bear growl!",
            video: Video(youtubeID: "tCkxFH1ZEEY", title: "Dance Like a Bear!", from: "Sesame Street"),
            distractors: ["dog", "gorilla"]),
        "a23-d153": LessonExtras(
            scene: .garden, color: Color(hex: 0xF08A3C), playLine: "Tap the butterfly! Make the butterfly flutter!",
            video: Video(youtubeID: "g99MjixGoFo", title: "Little Butterfly Friend Song", from: "Sesame Street"),
            distractors: ["bee", "ladybug"], playSound: "butterfly-flutter"),
        "a23-d154": LessonExtras(
            scene: .jungle, color: Color(hex: 0xF07A2A), playLine: "Tap the tiger! Make the tiger roar!",
            video: Video(youtubeID: "quO4OFOEwzk", title: "Cookie Monster Tiger Song", from: "Sesame Street"),
            distractors: ["lion", "zebra"]),
        "a23-d155": LessonExtras(
            scene: .farm, color: Color(hex: 0x8FAF5A), playLine: "Tap the goat! Make the goat say maa!",
            video: Video(youtubeID: "dd-h55lANuQ", title: "Animals on the Farm", from: "Sesame Street"),
            distractors: ["sheep", "cow"]),
        "a23-d156": LessonExtras(
            scene: .jungle, color: Color(hex: 0x4F5B66), playLine: "Tap the panda! Make the panda tumble!",
            video: Video(youtubeID: "u6yxtKCcO4Y", title: "Do the Bear with Baby Bear", from: "Sesame Street"),
            distractors: ["bear", "penguin"], playSound: "panda-tumble"),
        "a23-d157": LessonExtras(
            scene: .savanna, color: Color(hex: 0xC8783C), playLine: "Tap the kangaroo! Make the kangaroo hop!",
            video: nil,
            distractors: ["rabbit", "giraffe"], playSound: "kangaroo-hop"),
        "a23-d158": LessonExtras(
            scene: .pond, color: Color(hex: 0x3E9B57), playLine: "Tap the crocodile! Make the crocodile snap!",
            video: nil,
            distractors: ["frog", "turtle"], playSound: "crocodile-snap"),
        "a23-d159": LessonExtras(
            scene: .ocean, color: Color(hex: 0x3A8FD0), playLine: "Tap the dolphin! Make the dolphin whistle!",
            video: nil,
            distractors: ["shark", "whale"], playSound: "dolphin-whistle"),
        "a23-d160": LessonExtras(
            scene: .pond, color: Color(hex: 0x8268B8), playLine: "Tap the hippo! Make the hippo splash!",
            video: nil,
            distractors: ["elephant", "pig"], playSound: "hippo-splash"),
        "a23-d161": LessonExtras(
            scene: .jungle, color: Color(hex: 0x8A8F99), playLine: "Tap the koala! Make the koala snore!",
            video: nil,
            distractors: ["bear", "monkey"], playSound: "koala-snore"),
        "a23-d162": LessonExtras(
            scene: .garden, color: Color(hex: 0xC8783C), playLine: "Tap the snail! Make the snail slide!",
            video: nil,
            distractors: ["ladybug", "turtle"], playSound: "snail-slide"),
        "a23-d163": LessonExtras(
            scene: .ocean, color: Color(hex: 0xE5383B), playLine: "Tap the crab! Make the crab click its claws!",
            video: nil,
            distractors: ["octopus", "fish"], playSound: "crab-click"),
        "a23-d164": LessonExtras(
            scene: .forest, color: Color(hex: 0xC0602A), playLine: "Tap the squirrel! Make the squirrel crack a nut!",
            video: nil,
            distractors: ["mouse", "rabbit"], playSound: "squirrel-crunch"),
        "a23-d165": LessonExtras(
            scene: .pond, color: Color(hex: 0xF47EB4), playLine: "Tap the flamingo! Make the flamingo honk!",
            video: nil,
            distractors: ["duck", "chicken"], playSound: "flamingo-honk"),
        "a23-d166": LessonExtras(
            scene: .ice, color: Color(hex: 0x5A8FB8), playLine: "Tap the seal! Make the seal clap!",
            video: nil,
            distractors: ["penguin", "whale"], playSound: "seal-clap"),
        "col-orange": LessonExtras(scene: .playroom, color: Color(hex: 0xF5871F), playLine: "Tap the orange paint! Say orange with Pip!", video: nil, distractors: []),
        "col-purple": LessonExtras(scene: .playroom, color: Color(hex: 0x8E5BC8), playLine: "Tap the purple paint! Say purple with Pip!", video: nil, distractors: []),
        "col-pink": LessonExtras(scene: .playroom, color: Color(hex: 0xF47EB4), playLine: "Tap the pink paint! Say pink with Pip!", video: nil, distractors: []),
        "col-brown": LessonExtras(scene: .playroom, color: Color(hex: 0x8B5A2B), playLine: "Tap the brown paint! Say brown with Pip!", video: nil, distractors: []),
        "col-black": LessonExtras(scene: .playroom, color: Color(hex: 0x2B2B33), playLine: "Tap the black paint! Say black with Pip!", video: nil, distractors: []),
        "col-white": LessonExtras(scene: .playroom, color: Color(hex: 0x9AA5B1), playLine: "Tap the white paint! Say white with Pip!", video: nil, distractors: []),
        "num-5": LessonExtras(scene: .playroom, color: Color(hex: 0x3FA34D), playLine: "Tap the number five! Say five with Pip!", video: nil, distractors: []),
        "num-6": LessonExtras(scene: .playroom, color: Color(hex: 0xE0559A), playLine: "Tap the number six! Say six with Pip!", video: nil, distractors: []),
        "num-7": LessonExtras(scene: .playroom, color: Color(hex: 0xD98A00), playLine: "Tap the number seven! Say seven with Pip!", video: nil, distractors: []),
        "num-8": LessonExtras(scene: .playroom, color: Color(hex: 0x5A6BD6), playLine: "Tap the number eight! Say eight with Pip!", video: nil, distractors: []),
        "num-9": LessonExtras(scene: .playroom, color: Color(hex: 0x1F9E8F), playLine: "Tap the number nine! Say nine with Pip!", video: nil, distractors: []),
        "num-10": LessonExtras(scene: .playroom, color: Color(hex: 0xC0392B), playLine: "Tap the number ten! Say ten with Pip!", video: nil, distractors: []),
        "shp-heart": LessonExtras(scene: .playroom, color: Color(hex: 0xF2557F), playLine: "Tap the heart! Give it a hug!", video: nil, distractors: []),
        "shp-oval": LessonExtras(scene: .playroom, color: Color(hex: 0x8E5BC8), playLine: "Tap the oval! Long and round!", video: nil, distractors: []),
        "shp-rectangle": LessonExtras(scene: .playroom, color: Color(hex: 0xF5871F), playLine: "Tap the rectangle! Long sides, short sides!", video: nil, distractors: []),
        "shp-diamond": LessonExtras(scene: .playroom, color: Color(hex: 0x2E8FA8), playLine: "Tap the diamond! Make it sparkle!", video: nil, distractors: []),
        "shp-moon": LessonExtras(scene: .playroom, color: Color(hex: 0xE8A800), playLine: "Tap the moon! Say good night!", video: nil, distractors: []),
        "shp-hexagon": LessonExtras(scene: .playroom, color: Color(hex: 0x3FA34D), playLine: "Tap the hexagon! Count six sides!", video: nil, distractors: []),
        "col-red": LessonExtras(scene: .playroom, color: Color(hex: 0xE5383B), playLine: "Tap the red paint! Say red with Pip!", video: nil, distractors: []),
        "col-blue": LessonExtras(scene: .playroom, color: Color(hex: 0x2F7FE0), playLine: "Tap the blue paint! Say blue with Pip!", video: nil, distractors: []),
        "col-yellow": LessonExtras(scene: .playroom, color: Color(hex: 0xE8A800), playLine: "Tap the yellow paint! Say yellow with Pip!", video: nil, distractors: []),
        "col-green": LessonExtras(scene: .playroom, color: Color(hex: 0x3FA34D), playLine: "Tap the green paint! Say green with Pip!", video: nil, distractors: []),
        "num-1": LessonExtras(scene: .playroom, color: Color(hex: 0xF28C28), playLine: "Tap the number one! Say one with Pip!", video: nil, distractors: []),
        "num-2": LessonExtras(scene: .playroom, color: Color(hex: 0xD6453D), playLine: "Tap the number two! Say two with Pip!", video: nil, distractors: []),
        "num-3": LessonExtras(scene: .playroom, color: Color(hex: 0x8268B8), playLine: "Tap the number three! Say three with Pip!", video: nil, distractors: []),
        "num-4": LessonExtras(scene: .playroom, color: Color(hex: 0x2E8FA8), playLine: "Tap the number four! Say four with Pip!", video: nil, distractors: []),
        "shp-circle": LessonExtras(scene: .playroom, color: Color(hex: 0x2F7FE0), playLine: "Tap the circle! Round and round!", video: nil, distractors: []),
        "shp-square": LessonExtras(scene: .playroom, color: Color(hex: 0xE5383B), playLine: "Tap the square! Count the sides!", video: nil, distractors: []),
        "shp-triangle": LessonExtras(scene: .playroom, color: Color(hex: 0x3FA34D), playLine: "Tap the triangle! Pointy, pointy!", video: nil, distractors: []),
        "shp-star": LessonExtras(scene: .playroom, color: Color(hex: 0xE8A800), playLine: "Tap the star! Make it twinkle!", video: nil, distractors: []),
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
