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
        // Dog
        "a23-d142": [
            Game("The puppy wants to play ball. Follow the path!", .path(traveler: "dog", goal: "dog-ball", bends: 2, color: 0xD98E2B), "The puppy found the ball! Good following."),
            Game("The puppy is hungry! Give the puppy three bones.", .feed(mouth: "dog", food: "🦴", sound: "dog-bark"), "Woof! Thank you, says the puppy."),
            Game("Bath time! The puppy is covered in bubbles. Rub them away!", .wipe(picture: "dog-running", .suds), "A clean, happy puppy!"),
            Game("Wag your tail like a puppy! Wiggle side to side.", .move("dog", .sway), "Wiggle, waggle! Good puppy."),
            Game("Who lives in each little house? Find number one.", .doors(["dog", "cat", "rabbit", "mouse"], order: [1, 3, 2]), "Hello, friends!"),
            Game("Here come the balls! Slide the puppy to catch them.", .catch("⚽️", with: "dog"), "What a good catch!"),
            Game("Join the dots to make a heart for the puppy!", .dots(.heart, reveals: "dog"), "We love you, puppy!"),
            Game("The puppy hid bones in the garden. Find all four!", .findAll("🦴", among: ["⚽️", "🧸", "🌼", "🥎"]), "All four bones! Woof!"),
        ],
        // Ladybug
        "a23-d011": [
            Game("Ladybugs are flying! Tap six of them.", .pop(["🐞"], count: 6, bubbles: false), "Bye bye, ladybugs!"),
            Game("How many ladybugs are on the leaf? Touch each one.", .count("ladybug", 3), "Three ladybugs!"),
            Game("The ladybug goes for a walk. Slide her around the heart!", .trace(.heart, traveler: "ladybug", color: 0xE5484D), "Round the heart! Good walking."),
            Game("Let's give the ladybug more spots! Put the stickers on.", .sticker(picture: "ladybug", ["⚫️", "⚫️", "❤️", "⭐️", "🌸"]), "What a spotty ladybug!"),
            Game("Find all four ladybugs in the garden!", .findAll("ladybug", among: ["🐝", "🦋", "🌼", "🍃"]), "You found every ladybug!"),
            Game("This ladybug lost her color. Can you paint her?", .paint("ladybug"), "A bright, beautiful ladybug!"),
            Game("Which one is different? Look carefully.", .odd([("ladybug", "🐝"), ("🌼", "🍄"), ("🦋", "ladybug")]), "You have sharp eyes!"),
            Game("Garden shadows! Who does each one belong to?", .shadow(["ladybug", "rabbit", "dog"]), "Everyone found a shadow!"),
        ],
        // Horse
        "a23-d144": [
            Game("The foal wants to see mom. Follow the path across the field!", .path(traveler: "horse", goal: "horse-eating", bends: 3, color: 0x9B6B3F), "The foal found mom! Good following."),
            Game("The horse is hungry. Give the horse three carrots.", .feed(mouth: "horse", food: "🥕", sound: "horse-neigh"), "Neigh! Crunchy carrots!"),
            Game("Clip, clop! Help the horse jump over the logs.", .hop("horse", on: "🪵", to: "🏡"), "The horse is home!"),
            Game("Gallop to the music! Tap the drum that lights up.", .music(.hotCrossBuns, drum: "🐴"), "What a galloping song!"),
            Game("Neigh! Baa! Who is calling on the farm?", .listen([
                .init(animal: "horse", sound: "horse-neigh", others: ["cow", "pig"]), .init(animal: "sheep", sound: "sheep-baa", others: ["horse", "duck"]),
                .init(animal: "dog", sound: "dog-bark", others: ["horse", "cat"])]), "You know all the farm friends!"),
            Game("Three horses! Put them in order: small, medium, big.", .order("horse"), "Small, medium, big! Giddy up!"),
            Game("The horse wants apples. Lead the horse to each one.", .gather("horse", "🍎"), "Crunch! All the apples are gone."),
            Game("Gallop over the hills! Slide the horse up and down.", .trace(.wave, traveler: "horse", color: 0x9B6B3F), "Up and down the hills!"),
        ],
        // Fish
        "a23-d018": [
            Game("Join the dots to make a sparkly diamond!", .dots(.diamond, reveals: "fish"), "A diamond for the fish!"),
            Game("Food is sinking down! Help the fish catch it.", .catch("🦐", with: "fish"), "Yum! The fish is full."),
            Game("The fish is hiding in the coral. Where is the fish?", .hide("fish", behind: "🪸"), "There you are, little fish!"),
            Game("Fish, shell, fish, shell. What comes next?", .pattern([(["🐟", "🐚", "🐟", "🐚"], "🐟"), (["🐠", "⭐️", "🐠", "⭐️"], "🐠"), (["🐟", "🐟", "🐠", "🐟", "🐟"], "🐠")]), "You know the pattern!"),
            Game("Who lives in the sea, in the flowers, in a house? Take them home.", .match([("fish", "🌊"), ("ladybug", "🌸"), ("dog", "🏠")]), "Everyone is home again!"),
            Game("Deep, deep down. Move the light to find the sea friends.", .light(["fish", "whale", "penguin-swimming"]), "Hello, sea friends!"),
            Game("The fish picture broke apart! Can you fix it?", .puzzle(picture: "fish"), "You made a fish!"),
            Game("The fish blows bubbles. Pop them all!", .pop(["🐟", "🐠"], count: 6, bubbles: true), "Pop! No more bubbles."),
        ],
        // Cat
        "a23-d143": [
            Game("The kitten is hiding in the flowers. Tap her when she peeks out!", .peek("cat", from: "🌷"), "You found the kitten every time!"),
            Game("The kitten is hungry. Give the kitten three fish.", .feed(mouth: "cat", food: "🐟", sound: "cat-meow"), "Meow! Thank you!"),
            Game("The kitten plays with yarn. Slide it round and round!", .trace(.spiral, traveler: "🧶", color: 0xE57FA4), "Round and round! What fun yarn."),
            Game("Pets are hiding under the cards. Find two the same.", .memory(["cat", "dog", "rabbit"]), "You found all the pets!"),
            Game("Chase your tail like a kitten! Spin around.", .move("cat", .spin), "Round and round! Silly kitten."),
            Game("The pets are mixed up! Tap to make a kitten.", .mix(["cat", "dog", "rabbit"], target: "cat"), "There's the kitten!"),
            Game("The kitten is sleepy. Press and hold for night time.", .hold(from: "☀️", to: "🌙", button: "🐱"), "Good night, kitten."),
            Game("How many kittens are playing? Touch each one.", .count("cat", 3), "Three kittens!"),
        ],
        // Chicken
        "a23-d053": [
            Game("Crack, crack! Tap the egg. Who is coming out?", .hatch("🥚", inside: "🐣"), "It's a baby chick! Peep, peep!"),
            Game("The chicken is hungry. Help her find the corn.", .gather("chicken", "🌽"), "Peck, peck! All the corn is gone."),
            Game("The chickens have little houses. Find number four.", .doors(["chicken", "🐣", "🥚", "duck"], order: [4, 2]), "Good night, chickens!"),
            Game("How many eggs are in the nest? Touch each one.", .count("🥚", 4), "Four eggs!"),
            Game("Cluck! Quack! Who said that?", .listen([
                .init(animal: "chicken", sound: "chicken-cluck", others: ["duck", "cow"]), .init(animal: "duck", sound: "duck-quack", others: ["chicken", "pig"]),
                .init(animal: "cow", sound: "cow-moo", others: ["chicken", "sheep"])]), "Super listening!"),
            Game("Is it soft? Is it hard? Put each one in its place.", .sort(Bin(label: "Soft", color: 0xF29AB8), Bin(label: "Hard", color: 0x7D8A96), [
                .item("🐣", "chick", "soft", first: true), .item("🥚", "egg", "hard", first: false), .item("🧸", "teddy bear", "soft", first: true),
                .item("🪨", "rock", "hard", first: false), .item("🪶", "feather", "soft", first: true)]), "The feather is soft. Great sorting!"),
            Game("This chick lost her color. Can you paint her?", .paint("chicken"), "What a pretty chick!"),
            Game("Walk like a chicken! Flap your wings and waddle.", .move("chicken", .waddle), "Bawk, bawk! Great chicken walk."),
        ],
        // Owl
        "a23-d146": [
            Game("Owls can see in the dark. Move the light. Who is in the forest?", .light(["owl", "mouse", "wolf"]), "Hoo, hoo! Good night!"),
            Game("Join the dots to make the moon!", .dots(.moon, reveals: "owl"), "A moon for the owl!"),
            Game("The owl picture is in pieces. Can you fix it?", .puzzle(picture: "owl-eyes"), "Look at those big eyes!"),
            Game("Help the owl hop from branch to branch!", .hop("owl", on: "🌿", to: "🌳"), "The owl made it to the tree!"),
            Game("Moon, star, moon, star. What comes next?", .pattern([(["🌙", "⭐️", "🌙", "⭐️"], "🌙"), (["🦉", "🌙", "🦉", "🌙"], "🦉"), (["⭐️", "⭐️", "🌙", "⭐️", "⭐️"], "🌙")]), "You know the night sky!"),
            Game("Night shadows! Match each friend to its shadow.", .shadow(["owl", "wolf", "rabbit"]), "Every friend found a shadow!"),
            Game("Which one is not the same? Look closely.", .odd([("owl", "mouse"), ("🌙", "☀️"), ("⭐️", "🍎")]), "Hoo! You found them all!"),
            Game("The forest is foggy. Rub the fog away. Who is there?", .wipe(picture: "owl", .fog), "It's a baby owl!"),
        ],
        // Rabbit
        "a23-d057": [
            Game("Carrots grow in the ground. Pull them up for the bunny!", .pull("🥕", .soil), "Three carrots for the bunny!"),
            Game("Hop, bunny, hop! Tap the next stone.", .hop("rabbit", on: "🪨", to: "🕳️"), "The bunny hopped home!"),
            Game("The bunny wants a treat. Give the bunny three strawberries.", .feed(mouth: "rabbit", food: "🍓", sound: nil), "Nibble, nibble! All gone."),
            Game("Jump like a bunny! Hop, hop, hop!", .move("rabbit", .jump), "Hop, hop! What a good bunny."),
            Game("The bunny is hiding behind a tree. Can you find her?", .hide("rabbit", behind: "🌳"), "Peekaboo, bunny!"),
            Game("Lunch time! Give each friend the food they like.", .match([("🥕", "rabbit"), ("🦴", "dog"), ("🐟", "cat")]), "Yum! Everybody is happy."),
            Game("Three bunnies! Put them in order: small, medium, big.", .order("rabbit"), "Small, medium, big! Hop along, bunnies."),
            Game("The bunny dug a hole! Rub away the dirt. Who is there?", .wipe(picture: "rabbit-burrow", .dirt), "Hello, bunny!"),
        ],
        // Sheep
        "a23-d145": [
            Game("Let's play Mary Had a Little Lamb! Tap the drum that lights up.", .music(.littleLamb, drum: "🐑"), "Baa, baa! What a lovely song."),
            Game("Let's count the sheep. Touch each one!", .count("sheep", 5), "Five sheep! Time to sleep."),
            Game("This lamb needs some color. Paint the lamb any way you like!", .paint("sheep"), "A rainbow lamb!"),
            Game("The lamb is looking for mom. Follow the path!", .path(traveler: "sheep", goal: "sheep-lambs", bends: 2, color: 0x84C45C), "The lamb found mom! Good following."),
            Game("The farm got mixed up! Tap to make a lamb.", .mix(["sheep", "horse", "cow"], target: "sheep"), "Baa! There's the lamb."),
            Game("Let's dress up the lamb. Put the stickers on!", .sticker(picture: "sheep", ["🎀", "🌸", "⭐️", "💛", "🌼"]), "What a pretty lamb!"),
            Game("The sheep are hungry. Press and hold to make the grass grow!", .hold(from: "🌱", to: "🌾", button: "🐑"), "Yum! Tall grass for the sheep."),
            Game("Fluffy clouds, just like sheep! Tap six of them.", .pop(["☁️"], count: 6, bubbles: false), "The sky is all clear!"),
        ],
        // Mouse
        "a23-d060": [
            Game("The mouse loves cheese. Help the mouse find it all.", .gather("mouse", "🧀"), "Squeak! All the cheese is gone."),
            Game("The mouse is hiding behind the cheese! Where is she?", .hide("mouse", behind: "🧀"), "There you are, little mouse!"),
            Game("The mouse runs zig and zag. Slide the mouse along!", .trace(.zigzag, traveler: "mouse", color: 0xB58B6A), "Zip, zip! What a fast mouse."),
            Game("Night friends are under the cards. Find two the same.", .memory(["mouse", "owl", "rabbit"]), "You found all the friends!"),
            Game("Little mouse holes! Find number three.", .doors(["mouse", "🧀", "ladybug", "🐌"], order: [3, 1]), "Squeak! Hello, mouse!"),
            Game("The mouse is small. Who else is small? Put each one in its place.", .sort(Bin(label: "Small", color: 0xF2A03D), Bin(label: "Big", color: 0x8E6FC9), [
                .item("mouse", "mouse", "small", first: true), .item("horse", "horse", "big", first: false), .item("ladybug", "ladybug", "small", first: true),
                .item("whale", "whale", "big", first: false), .item("🐣", "chick", "small", first: true)]), "The chick is small. You sorted them all!"),
            Game("The mouse peeks out of her hole. Tap the mouse!", .peek("mouse", from: "🕳️"), "So quick! Good tapping."),
            Game("The mouse is hungry. Give the mouse three nuts.", .feed(mouth: "mouse", food: "🌰", sound: "mouse-squeak"), "Squeak! Yummy nuts."),
        ],
        // Giraffe
        "a23-d147": [
            Game("The baby giraffe wants mom. Follow the path!", .path(traveler: "giraffe", goal: "giraffe-family", bends: 2, color: 0xE0A84A), "The giraffe found mom! Good following."),
            Game("Leaves are falling from the tall tree! Tap six of them.", .pop(["🍃"], count: 6, bubbles: false), "The leaves are all gone!"),
            Game("Stretch up tall like a giraffe! Reach for the sky!", .move("giraffe", .stretch), "So tall! Great stretching."),
            Game("Three giraffes! Put them in order: small, medium, big.", .order("giraffe"), "Small, medium, big! So tall!"),
            Game("Snack time! Who eats leaves, bananas, bones? Give each friend the food they like.", .match([("🍃", "giraffe"), ("🍌", "monkey"), ("🦴", "dog")]), "Yum! Everyone has a snack."),
            Game("The giraffe picture is in pieces! Can you fix it?", .puzzle(picture: "giraffe"), "You made a giraffe!"),
            Game("Night on the savanna. Move the light to find the animals.", .light(["giraffe", "zebra", "lion"]), "Good night, savanna friends!"),
            Game("How many giraffes are there? Touch each one.", .count("giraffe", 4), "Four giraffes!"),
        ],
        // Monkey
        "a23-d148": [
            Game("Bananas are falling! Slide the monkey to catch them.", .catch("🍌", with: "monkey"), "Yum! So many bananas!"),
            Game("Help the monkey swing from vine to vine!", .hop("monkey", on: "🌿", to: "🌴"), "The monkey made it to the palm tree!"),
            Game("Jungle friends are under the cards. Find two the same.", .memory(["monkey", "gorilla", "parrot"]), "You found all the jungle friends!"),
            Game("The jungle got mixed up! Tap to make a monkey.", .mix(["monkey", "tiger", "parrot"], target: "monkey"), "Ooh ooh! There's the monkey!"),
            Game("Banana, coconut, banana, coconut. What comes next?", .pattern([(["🍌", "🥥", "🍌", "🥥"], "🍌"), (["🐒", "🌴", "🐒", "🌴"], "🐒"), (["🥥", "🥥", "🍌", "🥥", "🥥"], "🍌")]), "Ooh ooh! You know the pattern!"),
            Game("Join the dots to make a star for the monkey!", .dots(.star, reveals: "monkey"), "A star for the monkey!"),
            Game("The monkey is playing in the trees. Tap the monkey when it peeks out!", .peek("monkey", from: "🌴"), "Ooh ooh! You found the monkey!"),
            Game("Ooh ooh! Squawk! Who is calling in the jungle?", .listen([
                .init(animal: "monkey", sound: "monkey-ooh", others: ["parrot", "lion"]), .init(animal: "parrot", sound: "parrot-squawk", others: ["monkey", "elephant"]),
                .init(animal: "elephant", sound: "elephant-trumpet", others: ["monkey", "gorilla"])]), "You know the jungle sounds!"),
        ],
        // Bee
        "a23-d149": [
            Game("The bee is looking for flowers. Fly to each one!", .gather("bee", "🌸"), "Buzz! The bee visited every flower."),
            Game("The bee flies round and round. Slide the bee around!", .trace(.circle, traveler: "bee", color: 0xE8B020), "Round and round! Busy bee."),
            Game("Press and hold to fill the jar with honey!", .hold(from: "🫙", to: "🍯", button: "🐝"), "Sweet, sticky honey!"),
            Game("Find all four bees in the garden!", .findAll("🐝", among: ["🦋", "🐞", "🌼", "🍃"]), "You found every bee! Buzz!"),
            Game("Buzz! Match each garden friend to its shadow.", .shadow(["bee", "butterfly", "frog"]), "Every garden friend has a shadow!"),
            Game("Pop the honey bubbles! Tap six of them.", .pop(["🍯", "🐝"], count: 6, bubbles: true), "Pop, pop! So sweet!"),
            Game("Bugs live in little houses. Find number two.", .doors(["bee", "ladybug", "butterfly", "🐛"], order: [2, 4]), "Hello, garden bugs!"),
            Game("Buzz along to the music! Tap the drum that lights up.", .music(.sleepingBrother, drum: "🐝"), "What a buzzy song!"),
        ],
        // Zebra
        "a23-d150": [
            Game("Let's color the zebra! Paint any way you like.", .paint("zebra"), "A rainbow zebra!"),
            Game("The zebra rolled in the mud! Rub it away. Who is there?", .wipe(picture: "zebra-walking", .mud), "A clean zebra! Look at those stripes."),
            Game("Which one is different? Look closely at the stripes.", .odd([("zebra", "giraffe"), ("⚫️", "⚪️"), ("🦓", "🦒")]), "You have zebra eyes!"),
            Game("The zebra picture broke apart! Can you fix it?", .puzzle(picture: "zebra-family"), "You made a zebra family!"),
            Game("Let's dress up the zebra. Put the stickers on!", .sticker(picture: "zebra", ["🎀", "⭐️", "🌸", "💛", "🌼"]), "What a fancy zebra!"),
            Game("How many zebras are running? Touch each one.", .count("zebra", 5), "Five zebras!"),
            Game("Who lives on the grass, in the sea, in the flowers? Take them home.", .match([("zebra", "🌾"), ("octopus", "🌊"), ("bee", "🌸")]), "Everyone is home!"),
            Game("The zebra is hiding in the grass. Tap the zebra when it peeks out!", .peek("zebra", from: "🌾"), "Peekaboo, zebra!"),
        ],
        // Octopus
        "a23-d151": [
            Game("The octopus is hiding behind a rock. Can you find it?", .hide("octopus", behind: "🪨"), "There you are, octopus!"),
            Game("Deep in the sea. Move the light to find who is there.", .light(["octopus", "shark", "turtle-swimming"]), "Hello, octopus!"),
            Game("The octopus blew bubbles! Pop them all.", .pop(["🐙", "🐟"], count: 6, bubbles: true), "Pop! The bubbles are gone."),
            Game("Shells are sinking down! Slide the octopus to catch them.", .catch("🐚", with: "octopus"), "What a lot of shells!"),
            Game("The octopus curls its arm round and round. Slide along!", .trace(.spiral, traveler: "🐙", color: 0xE0607E), "Curly, swirly arm!"),
            Game("Wiggle like an octopus! Sway side to side.", .move("octopus", .sway), "Wiggle, wiggle! Great dancing."),
            Game("Sea shadows! Match each friend to its shadow.", .shadow(["octopus", "fish", "whale"]), "Every sea friend found a shadow!"),
            Game("Sea friends are hiding under the cards. Find two the same.", .memory(["octopus", "fish", "shark"]), "You found all the sea friends!"),
        ],
        // Bear
        "a23-d152": [
            Game("The bear is hungry! Give the bear three pots of honey.", .feed(mouth: "bear", food: "🍯", sound: "bear-growl"), "Grrr! Yummy honey!"),
            Game("Berries are hiding under the leaves. Pull them up for the bear!", .pull("🫐", .leaves), "Three berries for the bear!"),
            Game("The bear cub wants to climb with the other cub. Follow the path!", .path(traveler: "bear", goal: "bear-climbing", bends: 2, color: 0x7A5240), "The cubs are together! Good following."),
            Game("Three bears! Put them in order: small, medium, big.", .order("bear"), "Small, medium, big! Just like the three bears."),
            Game("Join the dots to make a fish for the bear!", .dots(.fish, reveals: "bear"), "A fish for the bear! Yum!"),
            Game("The bear is fishing! Help the bear get each fish.", .gather("bear", "🐟"), "Splash! The bear got every fish!"),
            Game("The bear sleeps all winter. Press and hold to make spring come!", .hold(from: "❄️", to: "🌷", button: "🐻"), "Spring is here! Wake up, bear!"),
            Game("Grrr! Hoo! Who is in the forest?", .listen([
                .init(animal: "bear", sound: "bear-growl", others: ["owl", "mouse"]), .init(animal: "owl", sound: "owl-hoot", others: ["bear", "rabbit"]),
                .init(animal: "wolf", sound: "wolf-howl", others: ["bear", "owl"])]), "You know the forest sounds!"),
        ],
        // Butterfly
        "a23-d153": [
            Game("A tiny egg is on the leaf. Tap, tap, tap!", .hatch("🥚", inside: "🐛"), "It's a little caterpillar!"),
            Game("Let's color the butterfly's wings! Paint any way you like.", .paint("butterfly"), "What beautiful wings!"),
            Game("The butterfly flutters up and down. Slide it along!", .trace(.wave, traveler: "butterfly", color: 0xF08A3C), "Flutter, flutter! Lovely flying."),
            Game("Butterflies are everywhere! Tap six of them.", .pop(["🦋"], count: 6, bubbles: false), "Bye bye, butterflies!"),
            Game("The bugs got mixed up! Tap to make a butterfly.", .mix(["butterfly", "bee", "ladybug"], target: "butterfly"), "There's the butterfly!"),
            Game("Find all four caterpillars hiding in the garden!", .findAll("🐛", among: ["🐞", "🌸", "🍃", "🐌"]), "You found every caterpillar!"),
            Game("Butterfly, flower, butterfly, flower. What comes next?", .pattern([(["🦋", "🌸", "🦋", "🌸"], "🦋"), (["🐛", "🍃", "🐛", "🍃"], "🐛"), (["🌸", "🌸", "🦋", "🌸", "🌸"], "🦋")]), "Clever patterns!"),
            Game("Twirl like a butterfly! Spin around.", .move("butterfly", .spin), "What a pretty twirl!"),
        ],
        // Tiger
        "a23-d154": [
            Game("The tiger cub is playing in the leaves. Tap the tiger when it peeks out!", .peek("tiger", from: "🌿"), "Pounce! You found the tiger!"),
            Game("Oh no, the tiger picture is in pieces! Can you fix it?", .puzzle(picture: "tiger-cubs"), "Two tiger cubs!"),
            Game("Help the tiger jump across the river on the rocks!", .hop("tiger", on: "🪨", to: "🌴"), "The tiger made it across!"),
            Game("The tiger is hungry! Give the tiger three pieces of meat.", .feed(mouth: "tiger", food: "🍖", sound: "tiger-roar"), "Roar! Thank you!"),
            Game("Wild friends are under the cards. Find two the same.", .memory(["tiger", "lion", "monkey"]), "You found all the wild friends!"),
            Game("The jungle is misty. Rub the mist away. Who is there?", .wipe(picture: "tiger", .fog), "It's a tiger cub!"),
            Game("How many tiger cubs are playing? Touch each one.", .count("tiger", 3), "Three tiger cubs!"),
            Game("Which one doesn't belong? Look carefully.", .odd([("tiger", "duck"), ("🍖", "🍓"), ("lion", "tiger")]), "Sharp tiger eyes!"),
        ],
        // Goat
        "a23-d155": [
            Game("The baby goat wants to play with friends. Follow the path!", .path(traveler: "goat", goal: "goat-friends", bends: 2, color: 0x8FAF5A), "The goats are together! Good following."),
            Game("Maa! Baa! Moo! Who is calling?", .listen([
                .init(animal: "goat", sound: "goat-bleat", others: ["sheep", "cow"]), .init(animal: "sheep", sound: "sheep-baa", others: ["goat", "pig"]),
                .init(animal: "cow", sound: "cow-moo", others: ["goat", "horse"])]), "Great farm listening!"),
            Game("Jump like a baby goat! Boing, boing!", .move("goat", .jump), "Boing! What a bouncy goat!"),
            Game("The goat is hungry. Help the goat find the lettuce.", .gather("goat", "🥬"), "Munch! All the lettuce is gone."),
            Game("Farm animals live in little barns. Find number two.", .doors(["goat", "sheep", "cow", "pig"], order: [2, 3]), "Hello, farm friends!"),
            Game("Who lives on the farm? Who lives in the sea? Put each one in its place.", .sort(Bin(label: "Farm", color: 0x8FAF5A), Bin(label: "Sea", color: 0x3E9BD6), [
                .item("goat", "goat", "on the farm", first: true), .item("whale", "whale", "in the sea", first: false), .item("pig", "pig", "on the farm", first: true),
                .item("fish", "fish", "in the sea", first: false), .item("octopus", "octopus", "in the sea", first: false)]), "The octopus is in the sea. Great sorting!"),
            Game("Old MacDonald had a goat! Tap the drum that lights up.", .music(.oldMacDonald, drum: "🐐"), "E-I-E-I-O! Great drumming!"),
            Game("The goat climbs up the mountain and down. Slide the goat along!", .trace(.triangle, traveler: "goat", color: 0x8FAF5A), "Up and down the mountain!"),
        ],
        // Panda
        "a23-d156": [
            Game("The panda is hungry! Give the panda three bamboo leaves.", .feed(mouth: "panda", food: "🌿", sound: nil), "Munch! The leaves are all gone."),
            Game("The panda is hiding in the leaves. Can you find the panda?", .hide("panda", behind: "🌿"), "Peekaboo, panda!"),
            Game("Three pandas! Put them in order: small, medium, big.", .order("panda"), "Small, medium, big! A panda family."),
            Game("Black and white friends! Match each one to its shadow.", .shadow(["panda", "zebra", "penguin"]), "All the shadows match!"),
            Game("How many pandas are playing? Touch each one.", .count("panda", 4), "Four pandas!"),
            Game("Snow fell on the picture. Rub it away. Who is there?", .wipe(picture: "panda", .snow), "It's a fluffy panda!"),
            Game("Pandas love to climb. Press and hold to grow a big tree!", .hold(from: "🌱", to: "🌳", button: "🐼"), "A big tree for the panda to climb!"),
            Game("Join the dots to make a big round circle!", .dots(.circle, reveals: "panda"), "Round, just like a panda!"),
        ],        // Red
        "col-red": [
            Game("Red balloons are floating up! Pop six of them.", .pop(["🎈"], count: 6, bubbles: false), "Pop, pop! Red balloons!"),
            Game("Find all four red strawberries!", .findAll("🍓", among: ["🫐", "🍌", "🥦", "🍇"]), "You found every red strawberry!"),
            Game("Red things go here, blue things go there. Can you sort them?", .sort(Bin(label: "Red", color: 0xE5383B), Bin(label: "Blue", color: 0x2F7FE0), [
                .item("🍎", "apple", "red", first: true), .item("🫐", "blueberry", "blue", first: false), .item("🍓", "strawberry", "red", first: true),
                .item("🐳", "whale", "blue", first: false), .item("🚒", "fire truck", "red", first: true)]), "The fire truck is red. Great sorting!"),
            Game("Red, blue, red, blue. What comes next?", .pattern([(["🍎", "🫐", "🍎", "🫐"], "🍎"), (["❤️", "💙", "❤️", "💙"], "❤️"), (["🍓", "🍓", "🫐", "🍓", "🍓"], "🫐")]), "You know color patterns!"),
            Game("Red apples are falling! Slide the basket to catch them.", .catch("🍎", with: "🧺"), "A basket full of red apples!"),
            Game("The ladybug walks around a big red heart. Slide along!", .trace(.heart, traveler: "🐞", color: 0xE5383B), "A big red heart!"),
            Game("Which one is not red? Look closely.", .odd([("🍎", "🫐"), ("❤️", "💚"), ("🍓", "🍌")]), "Clever! You know what's red."),
            Game("Press and hold to make the green apple turn red!", .hold(from: "🍏", to: "🍎", button: "☀️"), "A shiny red apple!"),
        ],
        // Blue
        "col-blue": [
            Game("Blue bubbles! Pop six of them.", .pop(["💙", "🫐"], count: 6, bubbles: true), "Pop! All the blue bubbles are gone."),
            Game("Find all four blueberries!", .findAll("🫐", among: ["🍓", "🍌", "🍏", "🍊"]), "You found every blueberry!"),
            Game("Blue things are under the cards. Find two the same.", .memory(["🐳", "🫐", "💙"]), "You found all the blue pairs!"),
            Game("The blue whale is hiding behind a wave. Can you find it?", .hide("whale", behind: "🌊"), "There you are, blue whale!"),
            Game("The fish swims up and down in the blue sea. Slide along!", .trace(.wave, traveler: "🐟", color: 0x2F7FE0), "Swish, swish! Blue waves."),
            Game("Match each fruit to the heart of the same color.", .match([("🫐", "💙"), ("🍓", "❤️"), ("🍌", "💛")]), "Every fruit found its color!"),
            Game("Help the duck hop on the blue puddles to the pond!", .hop("duck", on: "💧", to: "🌊"), "Splash! The duck made it!"),
            Game("Row, row, row your boat on the blue sea! Tap the drum that lights up.", .music(.rowYourBoat, drum: "🐳"), "What a splashy song!"),
        ],
        // Yellow
        "col-yellow": [
            Game("Yellow bananas are falling! Slide the monkey to catch them.", .catch("🍌", with: "monkey"), "Yum! Yellow bananas!"),
            Game("A little egg! Tap, tap, tap. What's inside?", .hatch("🥚", inside: "🐥"), "A yellow chick! Peep, peep!"),
            Game("The bee loves yellow flowers. Fly to each one!", .gather("bee", "🌼"), "Buzz! Every yellow flower!"),
            Game("Find all four yellow chicks!", .findAll("🐥", among: ["🐸", "🐞", "🐟", "🫐"]), "Peep! You found every chick!"),
            Game("Yellow, purple, yellow, purple. What comes next?", .pattern([(["🍌", "🍇", "🍌", "🍇"], "🍌"), (["💛", "💚", "💛", "💚"], "💛"), (["🌻", "🌻", "🌷", "🌻", "🌻"], "🌷")]), "Sunny patterns!"),
            Game("Press and hold to make the yellow sun come up!", .hold(from: "🌙", to: "☀️", button: "🐓"), "Good morning, sunshine!"),
            Game("Join the dots to make a yellow star!", .dots(.star, reveals: "⭐"), "A shiny yellow star!"),
            Game("Which one is not yellow? Look closely.", .odd([("🍌", "🍎"), ("💛", "💙"), ("🐥", "🐸")]), "Yes! You know yellow."),
        ],
        // Green
        "col-green": [
            Game("Hop the green frog across the green leaves!", .hop("frog", on: "🍃", to: "🌿"), "Ribbit! The frog made it!"),
            Game("Green lettuce is growing! Pull it up.", .pull("🥬", .soil), "Three green lettuces!"),
            Game("Find all four green frogs!", .findAll("🐸", among: ["🐞", "🦆", "🐟", "🍓"]), "Ribbit! You found every frog!"),
            Game("The turtle is hungry. Help it find the green leaves.", .gather("turtle", "🍃"), "Munch! All the green leaves are gone."),
            Game("Green things go here, red things go there. Can you sort them?", .sort(Bin(label: "Green", color: 0x3FA34D), Bin(label: "Red", color: 0xE5383B), [
                .item("🍏", "apple", "green", first: true), .item("🍓", "strawberry", "red", first: false), .item("🥦", "broccoli", "green", first: true),
                .item("🍒", "cherry", "red", first: false), .item("🐸", "frog", "green", first: true)]), "The frog is green. Great sorting!"),
            Game("Green friends are under the cards. Find two the same.", .memory(["🐸", "🥦", "🍏"]), "You found all the green pairs!"),
            Game("The green caterpillar wiggles zig and zag. Slide along!", .trace(.zigzag, traveler: "🐛", color: 0x3FA34D), "Wiggle, wiggle! Clever caterpillar."),
            Game("The frog is hiding in the green leaves. Tap the frog when it peeks out!", .peek("frog", from: "🍃"), "Ribbit! Peekaboo!"),
        ],
        // One
        "num-1": [
            Game("Animals live in little houses. Find number one.", .doors(["lion", "duck", "cow", "pig"], order: [1]), "Number one!"),
            Game("One teddy bear is hiding in a box. Can you find it?", .hide("🧸", behind: "📦"), "There's one teddy bear!"),
            Game("One egg! Tap, tap, tap until it opens.", .hatch("🥚", inside: "🦕"), "One baby dinosaur!"),
            Game("Join the dots to make one big sun!", .dots(.circle, reveals: "☀️"), "One big sunny sun!"),
            Game("Jump one big jump like a bunny!", .move("rabbit", .jump), "One big bunny jump!"),
            Game("One-a-penny, two-a-penny! Tap the drum that lights up.", .music(.hotCrossBuns, drum: "🥁"), "Hot cross buns! Great drumming!"),
            Game("One bunny is playing peekaboo. Tap the bunny when it peeks out!", .peek("rabbit", from: "🌳"), "Peekaboo, little bunny!"),
            Game("Let's decorate the number one. Put the stickers on!", .sticker(picture: "one", ["⭐", "🎀", "🌸", "💛", "🌼"]), "What a fancy number one!"),
        ],
        // Two
        "num-2": [
            Game("Let's knock on the doors. Find number two.", .doors(["cow", "pig", "sheep", "horse"], order: [2]), "Number two!"),
            Game("Things that come in twos are under the cards. Find two the same.", .memory(["👟", "🧦", "🧤"]), "Two and two and two! Great matching!"),
            Game("Pop two bubbles! One, two!", .pop(["🫧"], count: 2, bubbles: true), "Two bubbles! Pop, pop!"),
            Game("How many bunnies are hopping? Touch each one.", .count("rabbit", 2), "Two bunnies!"),
            Game("Waddle on your two feet like a penguin!", .move("penguin", .waddle), "Waddle, waddle! Two happy feet."),
            Game("One, two, one, two. What comes next?", .pattern([(["1️⃣", "2️⃣", "1️⃣", "2️⃣"], "1️⃣"), (["🐶", "🐱", "🐶", "🐱"], "🐶"), (["👟", "👟", "🧦", "👟", "👟"], "🧦")]), "One, two! Great patterns!"),
            Game("A sock is missing! Can you find where it's hiding?", .hide("🧦", behind: "🛏️"), "Now we have two socks!"),
            Game("The kitten is playing peekaboo in a box. Tap the kitten when it peeks out!", .peek("cat", from: "📦"), "Peekaboo, kitty! Two pointy ears!"),
        ],
        // Three
        "num-3": [
            Game("Pip found some eggs. Touch each one and count to three!", .count("🥚", 3), "Three eggs!"),
            Game("Little, middle, big! Put the three ducks in order.", .order("duck"), "Three ducks in a row!"),
            Game("The piglet is hungry! Give it three apples.", .feed(mouth: "pig", food: "🍎", sound: nil), "Oink! Three apples, all gone!"),
            Game("Three carrots are growing! Pull them up.", .pull("🥕", .soil), "One, two, three carrots!"),
            Game("Count the corners: one, two, three! Slide around the triangle.", .trace(.triangle, traveler: "🐭", color: 0x8268B8), "Three corners! Well done."),
            Game("Knock, knock! Find door number three.", .doors(["horse", "chicken", "goat", "sheep"], order: [3, 1]), "Hello, farm friends!"),
            Game("Three balloons are floating up! Pop them: one, two, three.", .pop(["🎈"], count: 3, bubbles: false), "Pop, pop, pop! Three balloons!"),
            Game("Jump three times like a frog! Jump, jump, jump!", .move("frog", .jump), "Three big frog jumps!"),
        ],
        // Four
        "num-4": [
            Game("Let's count the ladybugs. Touch each one: one, two, three, four!", .count("ladybug", 4), "Four ladybugs!"),
            Game("Find all four puppies!", .findAll("🐶", among: ["🐱", "🐰", "🐭", "🐹"]), "Woof! Four puppies!"),
            Game("Four little houses! Find number four.", .doors(["dog", "cat", "rabbit", "mouse"], order: [4, 2]), "Hello, friends!"),
            Game("A square has four sides. Drive the car around the square!", .trace(.square, traveler: "🚗", color: 0x2E8FA8), "Vroom! Four sides!"),
            Game("Blue, red, blue, red. What comes next?", .pattern([(["🔵", "🔴", "🔵", "🔴"], "🔵"), (["🐶", "🐶", "🐱", "🐶", "🐶"], "🐱"), (["🚗", "🚕", "🚗", "🚕"], "🚗")]), "You're great at patterns!"),
            Game("Pop four bubbles! One, two, three, four.", .pop(["🫧"], count: 4, bubbles: true), "Four bubbles popped!"),
            Game("Spin around like a happy puppy! Not too fast.", .move("dog", .spin), "Wheee! Dizzy puppy!"),
            Game("Bones are falling! Slide the puppy to catch them.", .catch("🦴", with: "dog"), "Woof! So many bones!"),
        ],
        // Circle
        "shp-circle": [
            Game("Roll the ball around the circle!", .trace(.circle, traveler: "⚽", color: 0x2F7FE0), "Round and round! A circle!"),
            Game("Join the dots to make a round moon!", .dots(.circle, reveals: "🌕"), "A big round moon!"),
            Game("Bubbles are round like circles! Pop six of them.", .pop(["🫧"], count: 6, bubbles: true), "Pop! Round bubbles, all gone."),
            Game("Find all four round cookies!", .findAll("🍪", among: ["📦", "🍕", "⭐", "🎁"]), "Yum! Four round cookies!"),
            Game("Which one is not round? Look closely.", .odd([("⚽", "📦"), ("🌕", "⭐"), ("🍩", "🍕")]), "Clever! You know what's round."),
            Game("Balls are bouncing down! Slide the puppy to catch them.", .catch("⚽", with: "dog"), "Woof! So many balls!"),
            Game("Bang the round drum! Tap the drum that lights up.", .music(.littleLamb, drum: "🥁"), "Boom, boom! Round drum music!"),
            Game("Round things go here. Things that aren't round go there. Can you sort them?", .sort(Bin(label: "Round", color: 0x2F7FE0), Bin(label: "Not round", color: 0xF28C28), [
                .item("⚽", "ball", "round", first: true), .item("📦", "box", "not round", first: false), .item("🍪", "cookie", "round", first: true),
                .item("🍕", "pizza slice", "not round", first: false), .item("🌕", "moon", "round", first: true)]), "The moon is round. Great sorting!"),
        ],
        // Square
        "shp-square": [
            Game("Slide the mouse around the square: one side, two, three, four!", .trace(.square, traveler: "🐭", color: 0xE5383B), "Around the square! Clever mouse."),
            Game("Join the dots to make a square!", .dots(.square, reveals: "🎁"), "A square present! Surprise!"),
            Game("The kitten is hiding behind a square present. Can you find it?", .hide("cat", behind: "🎁"), "Surprise! It's the kitten!"),
            Game("Find all four square presents!", .findAll("🎁", among: ["⚽", "🍕", "🍩", "🌙"]), "Four presents! Surprise!"),
            Game("Square, circle, square, circle. What comes next?", .pattern([(["🟥", "🔵", "🟥", "🔵"], "🟥"), (["🟦", "🟦", "🔺", "🟦", "🟦"], "🔺"), (["🎁", "⚽", "🎁", "⚽"], "🎁")]), "Shape patterns! Clever!"),
            Game("Shapes are hiding under the cards. Find two the same.", .memory(["🟥", "🔵", "🔺"]), "You matched all the shapes!"),
            Game("Which one is not a square? Look closely.", .odd([("🟦", "🔵"), ("🎁", "⚽"), ("🟥", "🔺")]), "Yes! You know squares."),
            Game("Press and hold to build a house with square windows!", .hold(from: "🧱", to: "🏠", button: "🔨"), "A house with square windows!"),
        ],
        // Triangle
        "shp-triangle": [
            Game("Help the ant walk around the triangle!", .trace(.triangle, traveler: "🐜", color: 0x3FA34D), "Three sides! Busy ant."),
            Game("Join the dots to make a triangle!", .dots(.triangle, reveals: "⛺"), "A triangle tent! Let's camp!"),
            Game("Find all four triangle pizza slices!", .findAll("🍕", among: ["🍩", "🍪", "🎁", "⚽"]), "Yum! Four pizza slices!"),
            Game("Which one is not a triangle? Look closely.", .odd([("🔺", "🔵"), ("🍕", "🍩"), ("⛺", "🎁")]), "Yes! You know triangles."),
            Game("Triangles go here, circles go there. Can you sort them?", .sort(Bin(label: "Triangle", color: 0x3FA34D), Bin(label: "Circle", color: 0x2F7FE0), [
                .item("🍕", "pizza slice", "a triangle", first: true), .item("⚽", "ball", "a circle", first: false), .item("⛺", "tent", "a triangle", first: true),
                .item("🍩", "donut", "a circle", first: false), .item("🔺", "red shape", "a triangle", first: true)]), "The red shape is a triangle. Great sorting!"),
            Game("Help the goat hop across the triangles to the mountain!", .hop("goat", on: "🔺", to: "⛰️"), "The goat climbed the mountain!"),
            Game("Make a triangle roof! Stretch your arms up high.", .move("giraffe", .stretch), "A big triangle roof!"),
            Game("Ding! Tap the triangle that lights up to play music.", .music(.sleepingBrother, drum: "🔺"), "Ding, ding! Triangle music!"),
        ],
        // Star
        "shp-star": [
            Game("Slide the sparkle around the star!", .trace(.star, traveler: "✨", color: 0xE8A800), "A twinkly star!"),
            Game("Join the dots to make a shining star!", .dots(.star, reveals: "🌟"), "Twinkle, twinkle!"),
            Game("Stars are floating up! Tap six of them.", .pop(["⭐"], count: 6, bubbles: false), "Pop! What sparkly stars!"),
            Game("Find all four stars in the night sky!", .findAll("⭐", among: ["🌙", "☁️", "🪐", "🌕"]), "Four twinkly stars!"),
            Game("It's dark! Move the light to find who is looking at the stars.", .light(["owl", "bear", "mouse"]), "Good night, star friends!"),
            Game("Stars are falling! Slide the basket to catch them.", .catch("⭐", with: "🧺"), "A basket full of stars!"),
            Game("Let's decorate the star. Put the stickers on!", .sticker(picture: "star", ["✨", "💛", "🌈", "🎀", "🌟"]), "What a sparkly star!"),
            Game("Press and hold to make night come. Then the stars come out!", .hold(from: "☀️", to: "🌙", button: "🦉"), "Good night! Twinkle, twinkle."),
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
        var used: [String: Set<String>] = ["photos": [], "cutouts": []]
        func thing(_ n: String) {
            if n.allSatisfy(\.isASCII), n != "meat", n != "leaf" { used["cutouts"]!.insert(n) }
            if n != "meat", n != "leaf", Picture.load(n, from: ["Cutouts"]) == nil, n.allSatisfy(\.isASCII) { bad.append("no cutout: \(n)") }
        }
        func photo(_ n: String) {
            if !Picture.drawn(n) { used["photos"]!.insert(n) }
            if Picture.load(n) == nil, !Picture.drawn(n) { bad.append("no photo: \(n)") }
        }
        defer { try? JSONEncoder().encode(used.mapValues { $0.sorted() }).write(to: URL.documentsDirectory.appending(path: "pictures.json")) }
        func sound(_ n: String) {
            if Bundle.main.url(forResource: n, withExtension: "mp3", subdirectory: "sounds") ?? Bundle.main.url(forResource: n, withExtension: "mp3") == nil { bad.append("no sound: \(n)") }
        }
        if Set(all.map(\.1.ask)).count != all.count { bad.append("two games share the same words") }
        if Library.lessons.count != Library.order.count { bad.append("a lesson is missing") }
        for l in Library.lessons {
            let g = games[l.id, default: []]
            if Set(g.map(\.kind.name)).count != g.count || g.count != 8 { bad.append("\(l.animal): \(g.map(\.kind.name))") }
            for r in l.step("interact")?.rounds ?? [] { r.choices.forEach { photo($0.media) } }
            l.step("learn")?.media?.forEach(photo); Library.extras[l.id]!.distractors.forEach(photo); photo(l.animal.lowercased())
            l.step("learn")?.soundEffect.map(sound)
            // Every animal makes a sound when she taps it on the play page.
            let tapSound = Library.extras[l.id]!.playSound ?? l.step("learn")?.soundEffect
            if Subject.of(l.id) == .animals { if let t = tapSound { sound(t) } else { bad.append("\(l.animal) has no tap sound") } }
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
        print("CHECK after three visits each lesson has shown \(seen.values.map(\.count).sorted()) of 8; kinds repeated from the lesson before: \(repeats) of \(Library.order.count * 9)")
        print("CHECK problems: \(bad.isEmpty ? "none" : bad.joined(separator: "; "))")
    }
    #endif
}
