import Foundation

/// Every lesson's own games, eight each. A visit plays three of them, so it takes three visits to see them all.
/// Keep the kinds different within a lesson. Debug builds check this list: launch with `-check YES`.
enum GameList {
    static let games: [String: [Game]] = [
        // Lion
        "a23-d001": [
            Game("Help the lion walk home to the family. Follow the path!", .path(traveler: "lion", goal: "many-lions", bends: 2, color: 0xF29A2E), "The lion is home! Good following."),
            Game("The lion is hungry! Feed the lion three pieces of meat.", .feed(mouth: "lion", food: "meat", sound: "lion-roar"), "Yum! The meat is all gone."),
            Game("Uh oh, the picture is in pieces! Can you fix the lion?", .puzzle(picture: "lion"), "You made a lion!"),
            Game("The lion is playing in the tall grass. Tap the lion when it pops up!", .peek("lion", from: "🌾"), "You found the lion every time!"),
            Game("It's night time. Move the light to find the animals.", .light(["lion", "elephant", "rabbit"]), "Good night, animals!"),
            Game("Wake up, lion! Stand up and stretch with the lion. Reach up high!", .move("lion", .stretch), "What a big stretch!"),
            Game("Three lions! Put them in order: small, medium, big.", .order("lion"), "Small, medium, big! What a family."),
            Game("The wind blew sand on the picture. Rub it away. Who is there?", .wipe(picture: "lion-resting", .sand), "It's a sleepy lion!"),
        ],
        // Duck
        "a23-d004": [
            Game("Bubbles on the pond! Pop all six.", .pop(["duck", "🐥"], count: 6, bubbles: true), "Pop, pop, pop! All done."),
            Game("The duck is hungry. Help the duck swim to the peas.", .gather("duck", "🫛"), "The duck ate all the peas!"),
            Game("Something is in the egg. Tap, tap, tap!", .hatch("🥚", inside: "🐥"), "It's a baby duck! Hello, duckling."),
            Game("How many ducks are on the pond? Touch each one.", .count("duck", 4), "Four ducks!"),
            Game("The duck is hiding in the reeds. Can you find the duck?", .hide("duck", behind: "🌾"), "There you are, duck!"),
            Game("Let's play a boat song. Tap the drum that lights up!", .music(.rowYourBoat, drum: "🛶"), "You played a song!"),
            Game("Drip, drop! Catch the raindrops in the bucket.", .catch("💧", with: "🪣"), "The bucket is full!"),
            Game("The duck rides the waves. Slide the duck up and down!", .trace(.wave, traveler: "duck", color: 0x3E9BD6), "Up and down! What a ride."),
        ],
        // Elephant
        "a23-d008": [
            Game("The elephant has water for the little tree. Press and hold to help it grow!", .hold(from: "🌱", to: "🌳", button: "💦"), "Look how tall it grew!"),
            Game("Look at the cards. Can you find two the same?", .memory(["elephant", "lion", "gorilla"]), "You found all the pairs!"),
            Game("The elephant wants a snack. Give the elephant three bananas.", .feed(mouth: "elephant-drinking", food: "🍌", sound: "elephant-trumpet"), "Thank you! says the elephant."),
            Game("Who is big? Who is small? Put them in the right place.", .sort(Bin(label: "Big", color: 0x8E6FC9), Bin(label: "Small", color: 0xF2A03D), [
                .item("elephant", "elephant", "big", first: true), .item("ladybug", "ladybug", "small", first: false), .item("whale", "whale", "big", first: true),
                .item("mouse", "mouse", "small", first: false), .item("🐜", "ant", "small", first: false)]), "The ant is small. You sorted them all!"),
            Game("Stand up! Stomp your feet like an elephant.", .move("elephant", .stomp), "Boom, boom! Good stomping."),
            Game("Who does each shadow belong to?", .shadow(["elephant", "duck", "lion"]), "Every shadow has a friend!"),
            Game("Join the dots to make a house. Start at number one!", .dots(.house, reveals: "elephant"), "A house for the elephant!"),
            Game("One of these is different. Can you find it?", .odd([("elephant", "mouse"), ("🍌", "🍎"), ("lion", "elephant")]), "Good looking!"),
        ],
        // Penguin
        "a23-d015": [
            Game("The penguin is sliding home to the others. Follow the icy path!", .path(traveler: "penguin", goal: "penguins-walking", bends: 3, color: 0x5BB8E8), "Whee! The penguin is home."),
            Game("Brrr, so much snow! Brush it off. Who is under there?", .wipe(picture: "penguin", .snow), "It's a chilly penguin!"),
            Game("Fish, snow, fish, snow. What comes next?", .pattern([(["🐟", "❄️", "🐟", "❄️"], "🐟"), (["⛄️", "🧊", "⛄️", "🧊"], "⛄️"), (["🐟", "🐟", "❄️", "🐟", "🐟"], "❄️")]), "You know what comes next!"),
            Game("Fish for lunch! Help the penguin catch them.", .catch("🐟", with: "penguin"), "That's a full tummy!"),
            Game("The penguin is hiding behind a snowman. Where is the penguin?", .hide("penguin", behind: "⛄️"), "Hello, penguin!"),
            Game("Hop, hop! Help the penguin cross the ice.", .hop("penguin", on: "🧊", to: "🐧"), "Safe on the other side!"),
            Game("Someone is behind each door. Find number three.", .doors(["fish", "whale", "penguin", "duck"], order: [3, 1, 4]), "Everybody is home."),
            Game("It's cold outside! Find all four mittens.", .findAll("🧤", among: ["🩳", "🕶️", "🍉", "🩴"]), "Now our hands are warm!"),
        ],
        // Frog
        "a23-d022": [
            Game("Hop, frog, hop! Tap the next leaf.", .hop("frog", on: "🍃", to: "🪷"), "The frog hopped across the pond!"),
            Game("Splash! The frog pops up. Tap the frog!", .peek("frog", from: "🪷"), "You were so quick!"),
            Game("Ribbit! Who said that? Listen.", .listen([
                .init(animal: "frog", sound: "frog-croak", others: ["duck", "pig"]), .init(animal: "duck", sound: "duck-quack", others: ["frog", "cow"]),
                .init(animal: "mouse", sound: "mouse-squeak", others: ["frog", "lion"])]), "Your ears are working well!"),
            Game("Zap! Help the frog get five flies.", .gather("frog", "🪰"), "Yum, says the frog!"),
            Game("Round and round goes the snail. Slide it to the middle!", .trace(.spiral, traveler: "🐌", color: 0x63B04A), "All curled up. Good night, snail."),
            Game("Oh no, the animals are mixed up! Tap to make a frog.", .mix(["frog", "cow", "pig"], target: "frog"), "That's the frog!"),
            Game("The frogs have a band. Tap the drum that lights up!", .music(.hotCrossBuns, drum: "🐸"), "What a good frog band!"),
            Game("This frog lost its color. Can you color it in?", .paint("frog"), "What a bright frog!"),
        ],
        // Turtle
        "a23-d025": [
            Game("The turtle is hiding behind a rock. Can you see it?", .hide("turtle", behind: "🪨"), "Peekaboo, turtle!"),
            Game("There is an egg in the sand. Tap it and see!", .hatch("🥚", inside: "🐢"), "It's a baby turtle!"),
            Game("Who is swimming up there? Match the shadows.", .shadow(["turtle-swimming", "shark", "fish"]), "You know them all!"),
            Game("Let's make the turtle fancy. Put the stickers on!", .sticker(picture: "turtle", ["⭐️", "🌸", "💛", "🌈", "🎀"]), "What a fancy turtle!"),
            Game("Turtles go for a walk. Small, medium, big!", .order("turtle"), "The turtles are all in a row."),
            Game("Can you make a star? Join the dots!", .dots(.star, reveals: "turtle"), "A star for the turtle!"),
            Game("The turtle picture broke apart. Can you fix it?", .puzzle(picture: "turtle-swimming"), "Swim, turtle, swim!"),
            Game("Jellyfish are floating by. Tap five of them!", .pop(["🪼"], count: 5, bubbles: false), "Bye bye, jellyfish!"),
        ],
        // Pig
        "a23-d029": [
            Game("What a muddy pig! Wash off all the mud.", .wipe(picture: "pig", .mud), "All clean! Hello, pig."),
            Game("Crunch! Feed the pig three apples.", .feed(mouth: "pig-nose", food: "🍎", sound: "pig-oink"), "The pig loves apples!"),
            Game("Potatoes grow under the ground. Pull them up!", .pull("🥔", .soil), "Three potatoes for dinner!"),
            Game("Who eats what? Give each animal some food.", .match([("🥕", "🐴"), ("🌽", "chicken"), ("🐟", "penguin")]), "Everybody is full!"),
            Game("The farm is all mixed up! Tap to make a pig.", .mix(["pig", "duck", "cow"], target: "pig"), "Oink! There's the pig."),
            Game("Turn over the farm cards. Find two the same.", .memory(["pig", "cow", "chicken"]), "You found the whole farm!"),
            Game("Something on the farm is different. Which one?", .odd([("pig", "chicken"), ("🥕", "🌽"), ("cow", "pig")]), "You have good eyes!"),
            Game("Dance with the pig! Wiggle side to side.", .move("pig", .sway), "Wiggle, wiggle! Good dancing."),
        ],
        // Cow
        "a23-d032": [
            Game("Moo! Cluck! Who is calling on the farm?", .listen([
                .init(animal: "cow", sound: "cow-moo", others: ["chicken", "pig"]), .init(animal: "chicken", sound: "chicken-cluck", others: ["cow", "duck"]),
                .init(animal: "pig", sound: "pig-oink", others: ["chicken", "cow"])]), "You know the farm sounds!"),
            Game("Munch, munch. Take the cow to the green grass.", .gather("cow", "🌿"), "The cow ate all the grass!"),
            Game("Sunflower, tulip, sunflower, tulip. What comes next?", .pattern([(["🌻", "🌷", "🌻", "🌷"], "🌻"), (["🐄", "🐓", "🐄", "🐓"], "🐄"), (["🌻", "🌻", "🌷", "🌻", "🌻"], "🌷")]), "You made a pretty row!"),
            Game("Knock, knock at the barn! Find number two.", .doors(["pig", "cow", "chicken", "rabbit"], order: [2, 4, 1]), "Good night, barn!"),
            Game("The cows are in the field. Find all four cows!", .findAll("cow", among: ["pig", "chicken", "duck", "🌻"]), "All the cows are here!"),
            Game("Fill up the milk! Press and hold.", .hold(from: "🥛", to: "🥛", button: "🐄"), "A big cup of milk!"),
            Game("A rainbow cow! Color her any way you like.", .paint("cow"), "I never saw a cow like that!"),
            Game("Let's play a farm song. Tap the drum that lights up!", .music(.oldMacDonald, drum: "🐮"), "E, I, E, I, O!"),
        ],
        // Shark
        "a23-d036": [
            Game("Help the shark swim down to the reef. Follow the path!", .path(traveler: "shark", goal: "fish-in-anemone", bends: 3, color: 0x35B37E), "The shark made it! Good swimming."),
            Game("Who lives in the sea? Who lives on the land? Move the fish home.", .sort(Bin(label: "Sea", color: 0x1679B8, sea: true), Bin(label: "Land", color: 0x84C45C), [.sea("fish"), .land("cow"), .sea("whale"), .land("lion"), .sea("shark")]),
                 "The shark lives in the sea. Everyone is home!"),
            Game("Uh oh, the picture is in pieces! Can you fix the shark?", .puzzle(picture: "shark-smile"), "You made a shark!"),
            Game("It's dark down in the deep sea. Who can you find with the light?", .light(["shark", "fish", "turtle-swimming"]), "Hello down there!"),
            Game("Count the fish before they swim away!", .count("fish", 5), "Five fish!"),
            Game("The shark jumps out of the waves. Tap the shark!", .peek("shark", from: "🌊"), "Splash! Great tapping."),
            Game("Shark teeth go zig, zag. Slide along the teeth!", .trace(.zigzag, traveler: "🦷", color: 0x6AA9D8), "Zig, zag, zig, zag!"),
            Game("Join the dots. What swims in the sea?", .dots(.fish, reveals: "fish"), "It's a fish!"),
        ],
        // Whale
        "a23-d039": [
            Game("The whale comes up to breathe. Press and hold. Whoosh!", .hold(from: "💧", to: "🐳", button: "💨"), "Whoosh! What a big breath."),
            Game("The whale eats tiny shrimp. Can you find them all?", .gather("whale", "🦐"), "Gulp! All the shrimp are gone."),
            Game("A whale family! Put the small whale first.", .order("whale"), "Swim together, whales!"),
            Game("It's foggy on the sea. Rub the fog away!", .wipe(picture: "whale-tail", .fog), "It's a whale tail! Bye bye, whale."),
            Game("The whale blows bubbles. Pop them all!", .pop(["🐠", "🦀", "🐙"], count: 6, bubbles: true), "No more bubbles!"),
            Game("Swim like a whale! Make big, slow waves with your arms.", .move("whale", .sway), "What good swimming!"),
            Game("Big shadows in the water! Who are they?", .shadow(["whale", "turtle-swimming", "penguin-swimming"]), "So many swimmers!"),
            Game("Sea animals are hiding under the cards. Find two the same.", .memory(["whale", "fish", "shark"]), "The sea is full of friends!"),
        ],
        // Gorilla
        "a23-d043": [
            Game("The gorilla eats crunchy greens. Give the gorilla three.", .feed(mouth: "gorilla", food: "🥬", sound: nil), "Crunch, crunch! All gone."),
            Game("Help the gorilla climb. Tap the next log!", .hop("gorilla", on: "🪵", to: "🌴"), "The gorilla is up high!"),
            Game("The gorilla is making a nest. Add some soft leaves.", .sticker(picture: "gorilla-rest", ["🍃", "🌿", "🍂", "🌱", "🍃"]), "So soft and cozy!"),
            Game("Where does everyone live? Take them home.", .match([("parrot", "🌳"), ("fish", "🌊"), ("rabbit", "🕳️")]), "Everyone is home!"),
            Game("Jungle mix-up! Tap to make a gorilla.", .mix(["gorilla", "parrot", "lion"], target: "gorilla"), "There's the gorilla!"),
            Game("Gorillas love fruit. Find all four bananas!", .findAll("🍌", among: ["🌿", "🥥", "🌺", "🍃"]), "A big pile of bananas!"),
            Game("The gorilla is behind a tree! Which one?", .hide("gorilla", behind: "🌴"), "Peekaboo, gorilla!"),
            Game("Look in the jungle. Which one is not the same?", .odd([("gorilla", "parrot"), ("🥥", "🍌"), ("🦋", "🐛")]), "You looked so carefully!"),
        ],
        // Parrot
        "a23-d046": [
            Game("Red, yellow, red, yellow. What comes next?", .pattern([(["🔴", "🟡", "🔴", "🟡"], "🔴"), (["🔵", "🔴", "🔵", "🔴"], "🔵"), (["🔴", "🟡", "🔵", "🔴", "🟡"], "🔵")]), "Just like parrot feathers!"),
            Game("Is it red? Is it yellow? Put each one with its color.", .sort(Bin(label: "Red", color: 0xE5484D), Bin(label: "Yellow", color: 0xF5C02E), [
                .item("🍎", "apple", "red", first: true), .item("🍌", "banana", "yellow", first: false), .item("🍓", "strawberry", "red", first: true),
                .item("🌻", "flower", "yellow", first: false), .item("parrot", "parrot", "red", first: true)]), "The parrot is red. You know your colors!"),
            Game("Squawk! Birds and friends are talking. Who is it?", .listen([
                .init(animal: "parrot", sound: "parrot-squawk", others: ["elephant", "cow"]), .init(animal: "elephant", sound: "elephant-trumpet", others: ["parrot", "duck"]),
                .init(animal: "chicken", sound: "chicken-cluck", others: ["parrot", "lion"])]), "You heard every one!"),
            Game("Parrots have so many colors. Paint this parrot!", .paint("parrot"), "Beautiful feathers!"),
            Game("The parrot flies in a circle. Slide the parrot around!", .trace(.circle, traveler: "parrot", color: 0xE5484D), "Round and round! Good flying."),
            Game("Wake up, birds! Tap the drum that lights up.", .music(.sleepingBrother, drum: "🪶"), "Good morning, birds!"),
            Game("Strawberries are falling! Catch them in the basket.", .catch("🍓", with: "🧺"), "A basket full of strawberries!"),
            Game("Who wants a party hat? Dress up the parrot!", .sticker(picture: "parrot", ["🎩", "🕶️", "🎀", "⭐️", "🎈"]), "It's a party parrot!"),
        ],
        // Dinosaur
        "a23-d050": [
            Game("The dinosaur wants to eat. Follow the path to the tall tree!", .path(traveler: "dinosaur", goal: "dinosaur-b", bends: 3, color: 0x6FB04A), "The dinosaur found the tree! Good following."),
            Game("The dinosaur is hungry! Feed the dinosaur three leaves.", .feed(mouth: "dinosaur-head", food: "leaf", sound: nil), "Munch, munch! The leaves are all gone."),
            Game("Uh oh, the picture is in pieces! Can you fix the dinosaur?", .puzzle(picture: "dinosaur-puzzle"), "You made a dinosaur!"),
            Game("A dinosaur egg! Tap it gently.", .hatch("🥚", inside: "🦕"), "It's a baby dinosaur!"),
            Game("Let's dig for bones! Pull them out of the sand.", .pull("🦴", .sand), "Three dinosaur bones!"),
            Game("The dinosaur lost her eggs! Find all four eggs.", .findAll("🥚", among: ["🌿", "🪨", "🌴", "🍄"]), "All the eggs are safe!"),
            Game("Dig, dig, dig! Rub away the dirt. What did we find?", .wipe(picture: "dinosaur", .dirt), "We found a dinosaur!"),
            Game("Look inside the caves. Find number four.", .doors(["🦖", "🌋", "🦴", "dinosaur"], order: [4]), "Hello, dinosaur!"),
        ],
        // Wolf
        "a23-d141": [
            Game("The wolf is looking for the pack. Follow the path!", .path(traveler: "wolf", goal: "wolf-pack", bends: 3, color: 0x7C83DB), "The wolf found the pack! Good following."),
            Game("Listen! Who said that?", .listen([
                .init(animal: "cow", sound: "cow-moo", others: ["wolf", "duck"]), .init(animal: "wolf", sound: "wolf-howl", others: ["pig", "cow"]),
                .init(animal: "duck", sound: "duck-quack", others: ["lion", "pig"]), .init(animal: "lion", sound: "lion-roar", others: ["duck", "wolf"])]), "Good listening! You heard them all."),
            Game("Uh oh, the picture is in pieces! Can you fix the wolf?", .puzzle(picture: "wolf"), "You made a wolf!"),
            Game("Who is awake in the forest at night? Move the light.", .light(["wolf", "mouse", "rabbit"]), "Good night, forest!"),
            Game("It's snowing! Get dressed. What goes where?", .match([("🧤", "✋"), ("🥾", "🦶"), ("🧢", "👧")]), "Now we are ready for the snow!"),
            Game("Stars are out! How many can you count?", .count("⭐️", 5), "Five stars!"),
            Game("Snowflakes are falling up! Touch six of them.", .pop(["❄️"], count: 6, bubbles: false), "The snow is all gone!"),
            Game("The moon is tiny. Press and hold to make it big and bright!", .hold(from: "🌙", to: "🌕", button: "🐺"), "Awoo! It's a full moon."),
        ],
    ]

    // MARK: Choosing what to play

    private static let countsKey = "gamesPlayed", recentKey = "recentKinds"

    /// Three games for this visit: ones she has played least in this lesson, and
    /// kinds that haven't come up in the last few lessons.
    static func deal(for lesson: String, from defaults: UserDefaults = .standard) -> [Game] {
        var counts = defaults.dictionary(forKey: countsKey) as? [String: Int] ?? [:]
        var recent = defaults.stringArray(forKey: recentKey) ?? []
        let cost = { (g: Game) in 10 * counts[g.ask, default: 0] + (recent.suffix(3).contains(g.kind.name) ? 6 : recent.contains(g.kind.name) ? 3 : 0) }
        let dealt = Array((games[lesson] ?? []).shuffled().map { (cost($0), $0) }.sorted { $0.0 < $1.0 }.prefix(3).map(\.1)).shuffled()
        for g in dealt { counts[g.ask, default: 0] += 1 }
        recent = (recent + dealt.map(\.kind.name)).suffix(9)
        defaults.set(counts, forKey: countsKey)
        defaults.set(recent, forKey: recentKey)
        return dealt
    }

    #if DEBUG
    /// Looks for missing pictures, repeated games and poor shuffling, and prints what it finds.
    static func check() {
        var bad: [String] = []
        let all = Library.lessons.flatMap { l in games[l.id, default: []].map { (l, $0) } }
        func thing(_ n: String) { if n != "meat", n != "leaf", Picture.load(n, from: ["Cutouts"]) == nil, n.allSatisfy(\.isASCII) { bad.append("no cutout: \(n)") } }
        func photo(_ n: String) { if Picture.load(n) == nil, n != "ball", n != "cup" { bad.append("no photo: \(n)") } }
        func sound(_ n: String) { if Bundle.main.url(forResource: n, withExtension: "mp3", subdirectory: "sounds") == nil { bad.append("no sound: \(n)") } }
        if Set(all.map(\.1.ask)).count != all.count { bad.append("two games share the same words") }
        if Library.lessons.count != Library.order.count { bad.append("a lesson is missing") }
        for l in Library.lessons {
            let g = games[l.id, default: []]
            if Set(g.map(\.kind.name)).count != g.count || g.count != 8 { bad.append("\(l.animal): \(g.map(\.kind.name))") }
            for r in l.step("interact")?.rounds ?? [] { r.choices.forEach { photo($0.media) } }
            l.step("learn")?.media?.forEach(photo); Library.extras[l.id]!.distractors.forEach(photo); photo(l.animal.lowercased())
            l.step("learn")?.soundEffect.map(sound)
        }
        for (_, g) in all {
            switch g.kind {
            case .path(let a, let b, _, _): photo(a); photo(b)
            case .trace(_, let a, _), .order(let a), .count(let a, _), .pull(let a, _), .move(let a, _), .paint(let a), .dots(_, let a), .music(_, let a): thing(a)
            case .feed(let a, let b, let s): photo(a); thing(b); s.map(sound)
            case .puzzle(let a), .wipe(let a, _): photo(a)
            case .sort(_, _, let i): i.forEach { thing($0.thing) }
            case .listen(let r): r.forEach { photo($0.animal); $0.others.forEach(photo); sound($0.sound) }
            case .pop(let a, _, _), .memory(let a), .shadow(let a), .light(let a), .doors(let a, _): a.forEach(thing)
            case .hide(let a, let b), .catch(let a, let b), .gather(let a, let b), .hatch(let a, let b), .peek(let a, let b): thing(a); thing(b)
            case .match(let p), .odd(let p): p.forEach { thing($0.0); thing($0.1) }
            case .pattern(let r): r.forEach { $0.row.forEach(thing); thing($0.next) }
            case .sticker(let a, let b): photo(a); b.forEach(thing)
            case .hop(let a, let b, let c), .hold(let a, let b, let c): thing(a); thing(b); thing(c)
            case .mix(let a, _): a.forEach(photo)
            case .findAll(let a, let b): thing(a); b.forEach(thing)
            }
        }
        // Play everything in order, three times over, as a new family would.
        let box = UserDefaults(suiteName: "check")!
        box.removePersistentDomain(forName: "check")
        var repeats = 0, last: Set<String> = [], seen: [String: Set<String>] = [:]
        for _ in 0..<3 { for id in Library.order {
            let kinds = deal(for: id, from: box)
            seen[id, default: []].formUnion(kinds.map(\.ask))
            repeats += kinds.filter { last.contains($0.kind.name) }.count
            last = Set(kinds.map(\.kind.name))
        } }
        box.removePersistentDomain(forName: "check")
        let lines = Set(Library.lessons.flatMap(\.spokenLines)).count
        let every = Set(Library.lessons.flatMap(\.spokenLines) + [Voice.hello]).sorted()
        // ios/voice/make.py reads these.
        try? JSONEncoder().encode(every).write(to: URL.documentsDirectory.appending(path: "lines.json"))
        let silent = every.filter { Voice.pip($0) == nil }
        if !silent.isEmpty { bad.append("\(silent.count) lines have no voice, like: \(silent[0])") }
        print("CHECK lessons \(Library.lessons.count), games \(all.count), kinds \(Set(all.map(\.1.kind.name)).count), spoken lines \(lines)")
        print("CHECK after three visits each lesson has shown \(seen.values.map(\.count).sorted()) of 8; kinds repeated from the lesson before: \(repeats) of 126")
        print("CHECK problems: \(bad.isEmpty ? "none" : bad.joined(separator: "; "))")
    }
    #endif
}
