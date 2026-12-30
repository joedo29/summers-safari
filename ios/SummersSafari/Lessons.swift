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
            let name = { (media: String) in Picture.letter(media).map { "letter \($0)" } ?? media.split(separator: "-").first.map { Picture.feelings.contains(String($0)) ? "\($0) face" : String($0) } ?? media }
            return "That's the \(name(choice.media)). Here's the \(name(right.media))!"
        }
    }
    struct Activity: Decodable { let title, instructions, say: String }

    func step(_ type: String) -> Step? { steps.first { $0.type == type } }
}

struct Video {
    let youtubeID, title, from: String
    /// For a long video, the seconds where the part about this lesson starts and ends.
    var start: Int?, end: Int?
    /// No video plays longer than this many seconds.
    static let longest = 180
    var stop: Int { min(end ?? .max, (start ?? 0) + Self.longest) }
}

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

    /// The App Store version has no videos, so their details are left out of it.
    init(scene: SceneKind, color: Color, playLine: String, video: @autoclosure () -> Video? = nil, distractors: [String], playSound: String? = nil) {
        self.scene = scene; self.color = color; self.playLine = playLine; self.distractors = distractors; self.playSound = playSound
        #if !STORE
        self.video = video()
        #endif
    }
}

/// What a lesson teaches. Each subject has its own trail on the home map.
enum Subject: String, CaseIterable {
    case animals, colors, numbers, shapes, letters, feelings
    /// Picture books, not lessons, so they have a shelf instead of a trail.
    case stories
    static func of(_ id: String) -> Subject {
        id.hasPrefix("col-") ? .colors : id.hasPrefix("num-") ? .numbers : id.hasPrefix("shp-") ? .shapes : id.hasPrefix("let-") ? .letters : id.hasPrefix("feel-") ? .feelings : .animals
    }
    var title: String { rawValue.capitalized }
    var icon: String {
        switch self { case .animals: "pawprint.fill"; case .colors: "paintpalette.fill"; case .numbers: "textformat.123"; case .shapes: "triangle.fill"; case .letters: "textformat.abc"; case .feelings: "face.smiling"; case .stories: "book.fill" }
    }
    var color: UInt32 {
        switch self { case .animals: 0xF28C28; case .colors: 0xD6453D; case .numbers: 0x2E8FA8; case .shapes: 0x3FA34D; case .letters: 0x8E5BC8; case .feelings: 0xE0559A; case .stories: 0x3A6FC4 }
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
                              "shp-circle", "shp-square", "shp-triangle", "shp-star", "shp-heart", "shp-oval", "shp-rectangle", "shp-diamond", "shp-moon", "shp-hexagon",
                              "let-a", "let-b", "let-c", "let-d", "let-e", "let-f", "let-g", "let-h", "let-i", "let-j", "let-k", "let-l",
                              "let-m", "let-n", "let-o", "let-p", "let-q", "let-r", "let-s", "let-t", "let-u", "let-v", "let-w", "let-x", "let-y", "let-z",
                              "feel-happy", "feel-sad", "feel-angry", "feel-scared", "feel-surprised", "feel-sleepy", "feel-shy", "feel-proud"]
    static let extras: [String: LessonExtras] = [
        "a23-d001": LessonExtras(
            scene: .savanna, color: Color(hex: 0xF29A2E), playLine: "Tap the lion! Make the lion roar!",
            video: Video(youtubeID: "_Z0ZQT0FttM", title: "Meet the Lion", from: "Ms. Rachel", start: 679, end: 817),
            distractors: ["elephant", "gorilla"]),
        "a23-d004": LessonExtras(
            scene: .pond, color: Color(hex: 0x2E8FA8), playLine: "Tap the duck! Make the duck quack!",
            video: Video(youtubeID: "XtHZ_8ILGgY", title: "Five Little Ducks", from: "Ms. Rachel", start: 1021, end: 1183),
            distractors: ["penguin", "frog"]),
        "a23-d008": LessonExtras(
            scene: .savanna, color: Color(hex: 0x8268B8), playLine: "Tap the elephant! Make the elephant trumpet!",
            video: Video(youtubeID: "_Z0ZQT0FttM", title: "Elephant Family", from: "Ms. Rachel", start: 9, end: 118),
            distractors: ["gorilla", "cow"]),
        "a23-d015": LessonExtras(
            scene: .ice, color: Color(hex: 0x3A8FD0), playLine: "Tap the penguin! Make the penguin slide!",
            video: Video(youtubeID: "_Z0ZQT0FttM", title: "Meet the Penguin", from: "Ms. Rachel", start: 1128, end: 1306),
            distractors: ["parrot", "whale"], playSound: "penguin-slide"),
        "a23-d022": LessonExtras(
            scene: .pond, color: Color(hex: 0x3E9B57), playLine: "Tap the frog! Make the frog croak!",
            video: Video(youtubeID: "8VCpa4blanQ", title: "Five Little Speckled Frogs", from: "Super Simple Songs", start: 5, end: 163),
            distractors: ["turtle", "duck"]),
        "a23-d025": LessonExtras(
            scene: .pond, color: Color(hex: 0x7A8F2E), playLine: "Tap the turtle! Make the turtle wiggle!",
            video: Video(youtubeID: "Ck_D9Zh8zAA", title: "12 Tiny Turtles", from: "Sesame Street"),
            distractors: ["rabbit", "fish"], playSound: "turtle-wiggle"),
        "a23-d029": LessonExtras(
            scene: .farm, color: Color(hex: 0xD9688A), playLine: "Tap the pig! Make the pig oink!",
            video: Video(youtubeID: "559QxICEleA", title: "A Pig in an Egg", from: "Ms. Rachel", start: 1700, end: 1801),
            distractors: ["cow", "chicken"]),
        "a23-d032": LessonExtras(
            scene: .farm, color: Color(hex: 0x4B7F3A), playLine: "Tap the cow! Make the cow moo!",
            video: Video(youtubeID: "559QxICEleA", title: "A Cow in an Egg", from: "Ms. Rachel", start: 1189, end: 1304),
            distractors: ["elephant", "pig"]),
        "a23-d036": LessonExtras(
            scene: .ocean, color: Color(hex: 0x1F86C9), playLine: "Tap the shark! Make the shark swish!",
            video: Video(youtubeID: "eeUz08JdIC4", title: "Baby Shark with Elmo", from: "Sesame Street", start: 1, end: 168),
            distractors: ["whale", "turtle-swimming"], playSound: "shark-swish"),
        "a23-d039": LessonExtras(
            scene: .ocean, color: Color(hex: 0x2E5FA8), playLine: "Tap the whale! Make the whale sing!",
            video: Video(youtubeID: "FV5-N1wykfU", title: "Elmo and Whale", from: "Sesame Street"),
            distractors: ["shark", "penguin-swimming"]),
        "a23-d043": LessonExtras(
            scene: .jungle, color: Color(hex: 0x5A6470), playLine: "Tap the gorilla! Make the gorilla dance!",
            video: Video(youtubeID: "_Z0ZQT0FttM", title: "Gorillas Make a Nest", from: "Ms. Rachel", start: 1987, end: 2095),
            distractors: ["lion", "elephant"], playSound: "gorilla-drum"),
        "a23-d046": LessonExtras(
            scene: .jungle, color: Color(hex: 0xD6453D), playLine: "Tap the parrot! Make the parrot squawk!",
            video: Video(youtubeID: "47MNn4bsmSw", title: "Real Parrots", from: "Ms. Rachel", start: 1590, end: 1643),
            distractors: ["chicken", "penguin"]),
        "a23-d050": LessonExtras(
            scene: .longAgo, color: Color(hex: 0x3E9B57), playLine: "Tap the dinosaur! Make the dinosaur stomp!",
            video: Video(youtubeID: "38io5l3Z024", title: "Whip Your Tail Like a Dinosaur", from: "Ms. Rachel", start: 0, end: 120),
            distractors: ["elephant", "turtle"], playSound: "dinosaur-stomp"),
        "a23-d141": LessonExtras(
            scene: .forest, color: Color(hex: 0x5B5FB0), playLine: "Tap the wolf! Make the wolf howl!",
            video: Video(youtubeID: "0Q9YRC4Z3_A", title: "Little Howler, the Wolf Pup", from: "Wild Kratts", start: 0, end: 83),
            distractors: ["lion", "rabbit"]),
        "a23-d142": LessonExtras(
            scene: .garden, color: Color(hex: 0xD98E2B), playLine: "Tap the puppy! Make the puppy bark!",
            video: Video(youtubeID: "559QxICEleA", title: "Wash the Doggy", from: "Ms. Rachel", start: 5298, end: 5396),
            distractors: ["cat", "rabbit"]),
        "a23-d011": LessonExtras(
            scene: .garden, color: Color(hex: 0xD6453D), playLine: "Tap the ladybug! Make the ladybug fly!",
            video: Video(youtubeID: "vX9J7WcYtxI", title: "Ladybugs' Picnic", from: "Sesame Street"),
            distractors: ["frog", "mouse"], playSound: "ladybug-buzz"),
        "a23-d144": LessonExtras(
            scene: .farm, color: Color(hex: 0x9B6B3F), playLine: "Tap the foal! Make the foal neigh!",
            video: Video(youtubeID: "559QxICEleA", title: "Meet the Horse", from: "Ms. Rachel", start: 1801, end: 1887),
            distractors: ["cow", "dog"]),
        "a23-d018": LessonExtras(
            scene: .ocean, color: Color(hex: 0xF28C28), playLine: "Tap the fish! Make the fish swim!",
            video: Video(youtubeID: "vDG1rg6qCj4", title: "Seven Fish Song with Elmo", from: "Sesame Street"),
            distractors: ["shark", "turtle-swimming"], playSound: "fish-bubbles"),
        "a23-d143": LessonExtras(
            scene: .garden, color: Color(hex: 0x8E6FC9), playLine: "Tap the kitten! Make the kitten meow!",
            video: Video(youtubeID: "559QxICEleA", title: "Here, Kitty!", from: "Ms. Rachel", start: 4945, end: 5050),
            distractors: ["dog", "mouse"]),
        "a23-d053": LessonExtras(
            scene: .farm, color: Color(hex: 0xE0A030), playLine: "Tap the chicken! Make the chicken cluck!",
            video: Video(youtubeID: "7o53S5JROfg", title: "Go Chickens", from: "Sesame Street"),
            distractors: ["duck", "parrot"]),
        "a23-d146": LessonExtras(
            scene: .forest, color: Color(hex: 0x6A5BB0), playLine: "Tap the owl! Make the owl hoot!",
            video: Video(youtubeID: "_Z0ZQT0FttM", title: "An Owl in the Tree", from: "Ms. Rachel", start: 4500, end: 4567),
            distractors: ["parrot", "chicken"]),
        "a23-d057": LessonExtras(
            scene: .garden, color: Color(hex: 0xC9824F), playLine: "Tap the bunny! Make the bunny hop!",
            video: Video(youtubeID: "38io5l3Z024", title: "Hop Little Bunnies", from: "Ms. Rachel", start: 582, end: 674),
            distractors: ["mouse", "cat"], playSound: "rabbit-boing"),
        "a23-d145": LessonExtras(
            scene: .farm, color: Color(hex: 0x6FAF4A), playLine: "Tap the lamb! Make the lamb baa!",
            video: Video(youtubeID: "E2_kRmS6y8A", title: "Mary Had a Little Lamb", from: "Ms. Rachel", start: 948, end: 1047),
            distractors: ["dog", "cow"]),
        "a23-d060": LessonExtras(
            scene: .forest, color: Color(hex: 0x8B7A6A), playLine: "Tap the mouse! Make the mouse squeak!",
            video: Video(youtubeID: "XtHZ_8ILGgY", title: "Hickory Dickory Dock", from: "Ms. Rachel", start: 2800, end: 2891),
            distractors: ["rabbit", "owl"]),
        "a23-d147": LessonExtras(
            scene: .savanna, color: Color(hex: 0xE0A84A), playLine: "Tap the giraffe! Make the giraffe munch!",
            video: Video(youtubeID: "_Z0ZQT0FttM", title: "Meet the Giraffe", from: "Ms. Rachel", start: 909, end: 1016),
            distractors: ["elephant", "zebra"], playSound: "giraffe-munch"),
        "a23-d148": LessonExtras(
            scene: .jungle, color: Color(hex: 0xB07A4A), playLine: "Tap the monkey! Make the monkey say ooh ooh!",
            video: Video(youtubeID: "38io5l3Z024", title: "Five Little Monkeys Swinging", from: "Ms. Rachel", start: 2566, end: 2651),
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
            video: Video(youtubeID: "uG8uI1WGkO8", title: "Ooh La La, Octopus", from: "Pinkfong", start: 12, end: 101),
            distractors: ["fish", "shark"], playSound: "octopus-bloop"),
        "a23-d152": LessonExtras(
            scene: .forest, color: Color(hex: 0x7A5240), playLine: "Tap the bear! Make the bear growl!",
            video: Video(youtubeID: "559QxICEleA", title: "Teddy Bear, Teddy Bear", from: "Ms. Rachel", start: 10665, end: 10758),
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
            video: Video(youtubeID: "E2_kRmS6y8A", title: "What Do Goats Do?", from: "Ms. Rachel", start: 1058, end: 1134),
            distractors: ["sheep", "cow"]),
        "a23-d156": LessonExtras(
            scene: .jungle, color: Color(hex: 0x4F5B66), playLine: "Tap the panda! Make the panda tumble!",
            video: Video(youtubeID: "SU1PxeIVLDE", title: "The Panda Song", from: "Pinkfong", start: 15, end: 88),
            distractors: ["bear", "penguin"], playSound: "panda-tumble"),
        "a23-d157": LessonExtras(
            scene: .savanna, color: Color(hex: 0xC8783C), playLine: "Tap the kangaroo! Make the kangaroo hop!",
            video: Video(youtubeID: "O9__f31AAWQ", title: "Looby Loo Kangaroo", from: "Pinkfong", start: 13, end: 79),
            distractors: ["rabbit", "giraffe"], playSound: "kangaroo-hop"),
        "a23-d158": LessonExtras(
            scene: .pond, color: Color(hex: 0x3E9B57), playLine: "Tap the crocodile! Make the crocodile snap!",
            video: Video(youtubeID: "7nvpr7zh39s", title: "Crocodile Song", from: "Little Baby Bum", start: 8, end: 117),
            distractors: ["frog", "turtle"], playSound: "crocodile-snap"),
        "a23-d159": LessonExtras(
            scene: .ocean, color: Color(hex: 0x3A8FD0), playLine: "Tap the dolphin! Make the dolphin whistle!",
            video: Video(youtubeID: "v2-vAyN1uGU", title: "Click Click Dolphin", from: "Pinkfong", start: 12, end: 82),
            distractors: ["shark", "whale"], playSound: "dolphin-whistle"),
        "a23-d160": LessonExtras(
            scene: .pond, color: Color(hex: 0x8268B8), playLine: "Tap the hippo! Make the hippo splash!",
            video: Video(youtubeID: "_Z0ZQT0FttM", title: "Hippo and Polar Bear", from: "Ms. Rachel", start: 1751, end: 1925),
            distractors: ["elephant", "pig"], playSound: "hippo-splash"),
        "a23-d161": LessonExtras(
            scene: .jungle, color: Color(hex: 0x8A8F99), playLine: "Tap the koala! Make the koala snore!",
            video: Video(youtubeID: "ALhA9WGqG0k", title: "Koala La La La", from: "Pinkfong", start: 13, end: 87),
            distractors: ["bear", "monkey"], playSound: "koala-snore"),
        "a23-d162": LessonExtras(
            scene: .garden, color: Color(hex: 0xC8783C), playLine: "Tap the snail! Make the snail slide!",
            video: Video(youtubeID: "47MNn4bsmSw", title: "Slowly Creeps the Garden Snail", from: "Ms. Rachel", start: 6967, end: 7033),
            distractors: ["ladybug", "turtle"], playSound: "snail-slide"),
        "a23-d163": LessonExtras(
            scene: .ocean, color: Color(hex: 0xE5383B), playLine: "Tap the crab! Make the crab click its claws!",
            video: Video(youtubeID: "XtHZ_8ILGgY", title: "Walk Like a Crab", from: "Ms. Rachel", start: 167, end: 249),
            distractors: ["octopus", "fish"], playSound: "crab-click"),
        "a23-d164": LessonExtras(
            scene: .forest, color: Color(hex: 0xC0602A), playLine: "Tap the squirrel! Make the squirrel crack a nut!",
            video: Video(youtubeID: "XtHZ_8ILGgY", title: "A Hungry Squirrel", from: "Ms. Rachel", start: 2257, end: 2300),
            distractors: ["mouse", "rabbit"], playSound: "squirrel-crunch"),
        "a23-d165": LessonExtras(
            scene: .pond, color: Color(hex: 0xF47EB4), playLine: "Tap the flamingo! Make the flamingo honk!",
            video: Video(youtubeID: "_Z0ZQT0FttM", title: "Stand Like a Flamingo", from: "Ms. Rachel", start: 2204, end: 2250),
            distractors: ["duck", "chicken"], playSound: "flamingo-honk"),
        "a23-d166": LessonExtras(
            scene: .ice, color: Color(hex: 0x5A8FB8), playLine: "Tap the seal! Make the seal clap!",
            video: Video(youtubeID: "_Z0ZQT0FttM", title: "Clap Like a Seal", from: "Ms. Rachel", start: 2373, end: 2397),
            distractors: ["penguin", "whale"], playSound: "seal-clap"),
        "col-orange": LessonExtras(scene: .playroom, color: Color(hex: 0xF5871F), playLine: "Tap the orange paint! Say orange with Pip!", video: Video(youtubeID: "XtHZ_8ILGgY", title: "The Orange Crayon", from: "Ms. Rachel", start: 465, end: 567), distractors: []),
        "col-purple": LessonExtras(scene: .playroom, color: Color(hex: 0x8E5BC8), playLine: "Tap the purple paint! Say purple with Pip!", video: Video(youtubeID: "XtHZ_8ILGgY", title: "The Purple Crayon", from: "Ms. Rachel", start: 249, end: 319), distractors: []),
        "col-pink": LessonExtras(scene: .playroom, color: Color(hex: 0xF47EB4), playLine: "Tap the pink paint! Say pink with Pip!", video: Video(youtubeID: "XtHZ_8ILGgY", title: "The Pink Crayon", from: "Ms. Rachel", start: 1698, end: 1837), distractors: []),
        "col-brown": LessonExtras(scene: .playroom, color: Color(hex: 0x8B5A2B), playLine: "Tap the brown paint! Say brown with Pip!", video: Video(youtubeID: "XtHZ_8ILGgY", title: "The Brown Crayon", from: "Ms. Rachel", start: 2234, end: 2398), distractors: []),
        "col-black": LessonExtras(scene: .playroom, color: Color(hex: 0x2B2B33), playLine: "Tap the black paint! Say black with Pip!", video: Video(youtubeID: "XtHZ_8ILGgY", title: "The Black Crayon", from: "Ms. Rachel", start: 2657, end: 2691), distractors: []),
        "col-white": LessonExtras(scene: .playroom, color: Color(hex: 0x9AA5B1), playLine: "Tap the white paint! Say white with Pip!", video: Video(youtubeID: "qLK6GULORA8", title: "It's White", from: "StoryBots", start: 5, end: 65), distractors: []),
        "num-5": LessonExtras(scene: .playroom, color: Color(hex: 0x3FA34D), playLine: "Tap the number five! Say five with Pip!", video: Video(youtubeID: "q7Ghyg8ZOyM", title: "Number 5 Song", from: "Sesame Street"), distractors: []),
        "num-6": LessonExtras(scene: .playroom, color: Color(hex: 0xE0559A), playLine: "Tap the number six! Say six with Pip!", video: Video(youtubeID: "4-usguSrIpM", title: "Number 6 Song", from: "Sesame Street"), distractors: []),
        "num-7": LessonExtras(scene: .playroom, color: Color(hex: 0xD98A00), playLine: "Tap the number seven! Say seven with Pip!", video: Video(youtubeID: "BdU7sH2LdMk", title: "Number 7 Song", from: "Sesame Street"), distractors: []),
        "num-8": LessonExtras(scene: .playroom, color: Color(hex: 0x5A6BD6), playLine: "Tap the number eight! Say eight with Pip!", video: Video(youtubeID: "cORUvLQRI_Y", title: "Number 8 Song", from: "Sesame Street"), distractors: []),
        "num-9": LessonExtras(scene: .playroom, color: Color(hex: 0x1F9E8F), playLine: "Tap the number nine! Say nine with Pip!", video: Video(youtubeID: "25SsCCCwmz8", title: "Number 9 Song", from: "Sesame Street"), distractors: []),
        "num-10": LessonExtras(scene: .playroom, color: Color(hex: 0xC0392B), playLine: "Tap the number ten! Say ten with Pip!", video: Video(youtubeID: "kRiUEr89ep0", title: "Number 10 Song", from: "Sesame Street"), distractors: []),
        "shp-heart": LessonExtras(scene: .playroom, color: Color(hex: 0xF2557F), playLine: "Tap the heart! Give it a hug!", video: Video(youtubeID: "BXAHBNln31Q", title: "I Spy Hearts", from: "Sesame Street", start: 5, end: 158), distractors: []),
        "shp-oval": LessonExtras(scene: .playroom, color: Color(hex: 0x8E5BC8), playLine: "Tap the oval! Long and round!", video: Video(youtubeID: "K_Aq4H03Nm4", title: "What Shape Is an Egg?", from: "Ms. Rachel", start: 1696, end: 1729), distractors: []),
        "shp-rectangle": LessonExtras(scene: .playroom, color: Color(hex: 0xF5871F), playLine: "Tap the rectangle! Long sides, short sides!", video: Video(youtubeID: "K_Aq4H03Nm4", title: "Find the Rectangles", from: "Ms. Rachel", start: 1232, end: 1395), distractors: []),
        "shp-diamond": LessonExtras(scene: .playroom, color: Color(hex: 0x2E8FA8), playLine: "Tap the diamond! Make it sparkle!", video: Video(youtubeID: "o-STrgl2JgE", title: "Diamond Song", from: "Happy Go English", start: 6, end: 106), distractors: []),
        "shp-moon": LessonExtras(scene: .playroom, color: Color(hex: 0xE8A800), playLine: "Tap the moon! Say good night!", video: Video(youtubeID: "lGhxemtWXq4", title: "I Don't Want to Live on the Moon", from: "Sesame Street", start: 2, end: 156), distractors: []),
        "shp-hexagon": LessonExtras(scene: .playroom, color: Color(hex: 0x3FA34D), playLine: "Tap the hexagon! Count six sides!", video: Video(youtubeID: "aVVifUTtoBw", title: "Hexagon", from: "Sesame Street", start: 0, end: 114), distractors: []),
        "col-red": LessonExtras(scene: .playroom, color: Color(hex: 0xE5383B), playLine: "Tap the red paint! Say red with Pip!", video: Video(youtubeID: "XtHZ_8ILGgY", title: "The Red Crayon", from: "Ms. Rachel", start: 16, end: 160), distractors: []),
        "col-blue": LessonExtras(scene: .playroom, color: Color(hex: 0x2F7FE0), playLine: "Tap the blue paint! Say blue with Pip!", video: Video(youtubeID: "XtHZ_8ILGgY", title: "The Blue Crayon", from: "Ms. Rachel", start: 1479, end: 1605), distractors: []),
        "col-yellow": LessonExtras(scene: .playroom, color: Color(hex: 0xE8A800), playLine: "Tap the yellow paint! Say yellow with Pip!", video: Video(youtubeID: "XtHZ_8ILGgY", title: "The Yellow Crayon", from: "Ms. Rachel", start: 678, end: 800), distractors: []),
        "col-green": LessonExtras(scene: .playroom, color: Color(hex: 0x3FA34D), playLine: "Tap the green paint! Say green with Pip!", video: Video(youtubeID: "XtHZ_8ILGgY", title: "The Green Crayon", from: "Ms. Rachel", start: 1300, end: 1422), distractors: []),
        "num-1": LessonExtras(scene: .playroom, color: Color(hex: 0xF28C28), playLine: "Tap the number one! Say one with Pip!", video: Video(youtubeID: "E45ZZKPXX80", title: "Number 1 Song", from: "Sesame Street", start: 0, end: 54), distractors: []),
        "num-2": LessonExtras(scene: .playroom, color: Color(hex: 0xD6453D), playLine: "Tap the number two! Say two with Pip!", video: Video(youtubeID: "E-kMsBMh6Ng", title: "Number 2 Song", from: "Sesame Street", start: 0, end: 57), distractors: []),
        "num-3": LessonExtras(scene: .playroom, color: Color(hex: 0x8268B8), playLine: "Tap the number three! Say three with Pip!", video: Video(youtubeID: "E2_kRmS6y8A", title: "Three Hungry Ants", from: "Ms. Rachel", start: 2449, end: 2513), distractors: []),
        "num-4": LessonExtras(scene: .playroom, color: Color(hex: 0x2E8FA8), playLine: "Tap the number four! Say four with Pip!", video: Video(youtubeID: "K_Aq4H03Nm4", title: "Four Little Dinosaurs", from: "Ms. Rachel", start: 17, end: 92), distractors: []),
        "shp-circle": LessonExtras(scene: .playroom, color: Color(hex: 0x2F7FE0), playLine: "Tap the circle! Round and round!", video: Video(youtubeID: "K_Aq4H03Nm4", title: "Find the Circles", from: "Ms. Rachel", start: 162, end: 312), distractors: []),
        "shp-square": LessonExtras(scene: .playroom, color: Color(hex: 0xE5383B), playLine: "Tap the square! Count the sides!", video: Video(youtubeID: "K_Aq4H03Nm4", title: "Find the Squares", from: "Ms. Rachel", start: 573, end: 735), distractors: []),
        "shp-triangle": LessonExtras(scene: .playroom, color: Color(hex: 0x3FA34D), playLine: "Tap the triangle! Pointy, pointy!", video: Video(youtubeID: "K_Aq4H03Nm4", title: "Find the Triangles", from: "Ms. Rachel", start: 1043, end: 1155), distractors: []),
        "shp-star": LessonExtras(scene: .playroom, color: Color(hex: 0xE8A800), playLine: "Tap the star! Make it twinkle!", video: Video(youtubeID: "XtHZ_8ILGgY", title: "Twinkle, Twinkle, Little Star", from: "Ms. Rachel", start: 895, end: 1021), distractors: []),
        "let-a": LessonExtras(scene: .playroom, color: Color(hex: 0xE5383B), playLine: "Tap the letter A! Can you say it with Pip?", video: Video(youtubeID: "GEQfcjWAsvI", title: "Letter A Song", from: "Sesame Street", start: 1, end: 50), distractors: ["m", "cow"]),
        "let-b": LessonExtras(scene: .playroom, color: Color(hex: 0x2F7FE0), playLine: "Tap the letter B! Can you say it with Pip?", video: Video(youtubeID: "9o1nbcwn_c0", title: "I Love the Letter B", from: "Sesame Street", start: 1, end: 61), distractors: ["o", "duck"]),
        "let-c": LessonExtras(scene: .playroom, color: Color(hex: 0xF5871F), playLine: "Tap the letter C! Can you say it with Pip?", video: Video(youtubeID: "3soC6VADpcw", title: "C Is for Cookie", from: "Sesame Street", start: 1, end: 86), distractors: ["t", "owl"]),
        "let-d": LessonExtras(scene: .playroom, color: Color(hex: 0x3FA34D), playLine: "Tap the letter D! Can you say it with Pip?", video: Video(youtubeID: "ZZXlea85LZw", title: "D Is for Dinosaur", from: "Sesame Street", start: 1, end: 78), distractors: ["m", "lion"]),
        "let-e": LessonExtras(scene: .playroom, color: Color(hex: 0x8E5BC8), playLine: "Tap the letter E! Can you say it with Pip?", video: Video(youtubeID: "A2jY4ot71zc", title: "I Love the Letter E", from: "Sesame Street", start: 1, end: 59), distractors: ["b", "frog"]),
        "let-f": LessonExtras(scene: .playroom, color: Color(hex: 0x2E8FA8), playLine: "Tap the letter F! Can you say it with Pip?", video: Video(youtubeID: "h9h9MDyPprA", title: "F Is for Fox", from: "Sesame Street", start: 1, end: 88), distractors: ["c", "penguin"]),
        "let-g": LessonExtras(scene: .playroom, color: Color(hex: 0xE0559A), playLine: "Tap the letter G! Can you say it with Pip?", video: Video(youtubeID: "5mwEhIs-3YU", title: "The Letter G Song", from: "Sesame Street", start: 0, end: 51), distractors: ["e", "owl"]),
        "let-h": LessonExtras(scene: .playroom, color: Color(hex: 0xD98A00), playLine: "Tap the letter H! Can you say it with Pip?", video: Video(youtubeID: "-Wlv_Ow9UaM", title: "Letter H Song", from: "Sesame Street", start: 2, end: 49), distractors: ["d", "cat"]),
        "let-i": LessonExtras(scene: .playroom, color: Color(hex: 0x5A6BD6), playLine: "Tap the letter I! Can you say it with Pip?", video: Video(youtubeID: "NG1nCrnUim4", title: "I in the Sky", from: "Sesame Street", start: 0, end: 53), distractors: ["g", "cow"]),
        "let-j": LessonExtras(scene: .playroom, color: Color(hex: 0xF2557F), playLine: "Tap the letter J! Can you say it with Pip?", video: Video(youtubeID: "_51aiCU32qg", title: "J Is for Jump", from: "Sesame Street", start: 1, end: 91), distractors: ["h", "lion"]),
        "let-k": LessonExtras(scene: .playroom, color: Color(hex: 0x1F9E8F), playLine: "Tap the letter K! Can you say it with Pip?", video: Video(youtubeID: "dNzavAhbFDA", title: "Letter K Things", from: "Sesame Street", start: 1, end: 66), distractors: ["g", "bee"]),
        "let-l": LessonExtras(scene: .playroom, color: Color(hex: 0xC0392B), playLine: "Tap the letter L! Can you say it with Pip?", video: Video(youtubeID: "4p3v96lktkA", title: "Letter L Dance", from: "Sesame Street", start: 2, end: 49), distractors: ["b", "duck"]),
        "let-m": LessonExtras(scene: .playroom, color: Color(hex: 0x8B5A2B), playLine: "Tap the letter M! Can you say it with Pip?", video: Video(youtubeID: "D1n4Lp2BWkY", title: "Mountain M", from: "Sesame Street", start: 1, end: 61), distractors: ["s", "cow"]),
        "let-n": LessonExtras(scene: .playroom, color: Color(hex: 0xE5383B), playLine: "Tap the letter N! Can you say it with Pip?", video: Video(youtubeID: "xXjc5KcU9bs", title: "The Letter N Museum", from: "Sesame Street", start: 1, end: 66), distractors: ["o", "pig"]),
        "let-o": LessonExtras(scene: .playroom, color: Color(hex: 0x2F7FE0), playLine: "Tap the letter O! Can you say it with Pip?", video: Video(youtubeID: "Ztq1Kjc7vnw", title: "The Letter O Show", from: "Sesame Street", start: 1, end: 101), distractors: ["k", "dog"]),
        "let-p": LessonExtras(scene: .playroom, color: Color(hex: 0xF5871F), playLine: "Tap the letter P! Can you say it with Pip?", video: Video(youtubeID: "1xJm-e6QEHU", title: "Letter P Foods", from: "Sesame Street", start: 2, end: 63), distractors: ["m", "cat"]),
        "let-q": LessonExtras(scene: .playroom, color: Color(hex: 0x3FA34D), playLine: "Tap the letter Q! Can you say it with Pip?", video: Video(youtubeID: "gik6uAIDBB8", title: "Quincy's Letter Q Song", from: "Sesame Street", start: 1, end: 84), distractors: ["s", "bee"]),
        "let-r": LessonExtras(scene: .playroom, color: Color(hex: 0x8E5BC8), playLine: "Tap the letter R! Can you say it with Pip?", video: Video(youtubeID: "if1TRq9duV4", title: "Chalk Letter R", from: "Sesame Street", start: 1, end: 66), distractors: ["c", "fish"]),
        "let-s": LessonExtras(scene: .playroom, color: Color(hex: 0x2E8FA8), playLine: "Tap the letter S! Can you say it with Pip?", video: Video(youtubeID: "ECpwm2rd1bc", title: "S Sandwich Song", from: "Sesame Street", start: 1, end: 49), distractors: ["m", "bear"]),
        "let-t": LessonExtras(scene: .playroom, color: Color(hex: 0xE0559A), playLine: "Tap the letter T! Can you say it with Pip?", video: Video(youtubeID: "nrf4kIl5nHs", title: "T Is for Turtle", from: "Sesame Street", start: 1, end: 90), distractors: ["s", "frog"]),
        "let-u": LessonExtras(scene: .playroom, color: Color(hex: 0xD98A00), playLine: "Tap the letter U! Can you say it with Pip?", video: Video(youtubeID: "Jiu-oIurSLw", title: "Letter U and the Martians", from: "Sesame Street", start: 1, end: 38), distractors: ["t", "lion"]),
        "let-v": LessonExtras(scene: .playroom, color: Color(hex: 0x5A6BD6), playLine: "Tap the letter V! Can you say it with Pip?", video: Video(youtubeID: "8OlELW3OsWg", title: "V Violin Song", from: "Sesame Street", start: 1, end: 50), distractors: ["o", "sheep"]),
        "let-w": LessonExtras(scene: .playroom, color: Color(hex: 0xF2557F), playLine: "Tap the letter W! Can you say it with Pip?", video: Video(youtubeID: "5T0a4jlNvc4", title: "W Is for Wheels", from: "Sesame Street", start: 1, end: 66), distractors: ["c", "duck"]),
        "let-x": LessonExtras(scene: .playroom, color: Color(hex: 0x1F9E8F), playLine: "Tap the letter X! Can you say it with Pip?", video: Video(youtubeID: "2GEeX5ztEOI", title: "The Letter X Song", from: "Sesame Street", start: 1, end: 51), distractors: ["o", "horse"]),
        "let-y": LessonExtras(scene: .playroom, color: Color(hex: 0xC0392B), playLine: "Tap the letter Y! Can you say it with Pip?", video: Video(youtubeID: "_qGHh0_6Xbc", title: "Why I Love the Letter Y", from: "Sesame Street", start: 1, end: 63), distractors: ["m", "hippo"]),
        "let-z": LessonExtras(scene: .playroom, color: Color(hex: 0x8B5A2B), playLine: "Tap the letter Z! Can you say it with Pip?", video: Video(youtubeID: "pQZl9fRCQbo", title: "Z Zebra Song", from: "Sesame Street", start: 1, end: 49), distractors: ["c", "monkey"]),
        "feel-happy": LessonExtras(scene: .playroom, color: Color(hex: 0xE8A800), playLine: "Tap the happy bear! Can you make a happy face too?", video: Video(youtubeID: "J8zeZXchYhw", title: "If You're Happy and You Know It", from: "Sesame Street", start: 1, end: 176), distractors: ["sleepy", "sad-icecream"]),
        "feel-sad": LessonExtras(scene: .playroom, color: Color(hex: 0x2F7FE0), playLine: "Tap the sad bear! Can you give the bear a pat?", video: Video(youtubeID: "2hBYDrBnMnc", title: "Sad", from: "Sesame Street", start: 1, end: 158), distractors: ["surprised", "sleepy-bed"]),
        "feel-angry": LessonExtras(scene: .playroom, color: Color(hex: 0xE5383B), playLine: "Tap the angry bear! Can you make an angry face too?", video: Video(youtubeID: "_mZbzDOpylA", title: "Belly Breathe", from: "Sesame Street", start: 1, end: 117), distractors: ["scared", "happy-dance"]),
        "feel-scared": LessonExtras(scene: .playroom, color: Color(hex: 0x8E5BC8), playLine: "Tap the scared bear! Can you say, it's okay?", video: Video(youtubeID: "nh74paUAmn0", title: "Being Afraid", from: "Sesame Street", start: 1, end: 124), distractors: ["proud", "sleepy-bed"]),
        "feel-surprised": LessonExtras(scene: .playroom, color: Color(hex: 0xF5871F), playLine: "Tap the surprised bear! Can you say, oh?", video: Video(youtubeID: "zhUciUSoN5s", title: "Surprise!", from: "Sesame Street", start: 1, end: 70), distractors: ["angry", "happy-dance"]),
        "feel-sleepy": LessonExtras(scene: .playroom, color: Color(hex: 0x5A6BD6), playLine: "Tap the sleepy bear! Can you do a big yawn?", video: Video(youtubeID: "x-6UCYoXGUQ", title: "1, 2, 3 Goodnight", from: "Sesame Street", start: 1, end: 133), distractors: ["happy", "surprised-party"]),
        "feel-shy": LessonExtras(scene: .playroom, color: Color(hex: 0xE0559A), playLine: "Tap the shy bear! Can you wave hello?", video: Video(youtubeID: "242mpIKcVRc", title: "I Feel Shy!", from: "Pinkfong", start: 8, end: 72), distractors: ["happy", "angry-blocks"]),
        "feel-proud": LessonExtras(scene: .playroom, color: Color(hex: 0x3FA34D), playLine: "Tap the proud bear! Can you say, I did it?", video: Video(youtubeID: "_BQYzXL2tHE", title: "Elmo Feels Proud", from: "Sesame Street", start: 1, end: 47), distractors: ["sad", "scared-storm"]),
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
