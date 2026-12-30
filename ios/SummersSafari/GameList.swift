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
        // Kangaroo
        "a23-d157": [
            Game("The joey wants to go back to mommy. Follow the path!", .path(traveler: "kangaroo", goal: "kangaroo-pouch", bends: 2, color: 0xC8783C), "Back in the pouch! Snug and cozy."),
            Game("Boing! Help the kangaroo hop across the rocks.", .hop("kangaroo", on: "🪨", to: "🌳"), "Boing, boing! The kangaroo made it!"),
            Game("Jump like a kangaroo! Big, bouncy jumps!", .move("kangaroo", .jump), "Boing! What big kangaroo jumps!"),
            Game("The joey is hiding behind a tree. Can you find the joey?", .hide("kangaroo", behind: "🌳"), "Peekaboo, little joey!"),
            Game("Oh no, the kangaroo picture is in pieces! Can you fix it?", .puzzle(picture: "kangaroo-hopping"), "A hopping kangaroo!"),
            Game("How many kangaroos are hopping? Touch each one.", .count("kangaroo", 3), "Three kangaroos!"),
            Game("Hoppy friends and tall friends! Match each one to its shadow.", .shadow(["kangaroo", "rabbit", "giraffe"]), "Every shadow found its friend!"),
            Game("Leaves are blowing down! Slide the kangaroo to catch them.", .catch("🍃", with: "kangaroo"), "Munch! A leafy snack."),
        ],
        // Crocodile
        "a23-d158": [
            Game("Snap! The crocodile is hungry. Give it three fish.", .feed(mouth: "crocodile", food: "🐟", sound: "crocodile-snap"), "Snap, snap! All gone."),
            Game("The crocodile is hiding in the reeds. Tap it when it peeks out!", .peek("crocodile", from: "🌾"), "Snap! Peekaboo, crocodile!"),
            Game("Three crocodiles! Put them in order: small, medium, big.", .order("crocodile"), "Small, medium, big! A crocodile family."),
            Game("The crocodile splashed mud on the picture! Rub it away.", .wipe(picture: "crocodile-swimming", .mud), "There's the crocodile, swimming!"),
            Game("The river friends got mixed up! Tap to make a crocodile.", .mix(["crocodile", "frog", "hippo"], target: "crocodile"), "Snap! That's the crocodile!"),
            Game("This crocodile lost its color. Can you paint it?", .paint("crocodile"), "What a colorful crocodile!"),
            Game("The crocodile's teeth go zig and zag. Slide along!", .trace(.zigzag, traveler: "crocodile", color: 0x3E9B57), "Zig, zag! Pointy teeth."),
            Game("A crocodile egg! Tap, tap, tap. Who is inside?", .hatch("🥚", inside: "crocodile"), "A baby crocodile! Hello!"),
        ],
        // Dolphin
        "a23-d159": [
            Game("The dolphin blows bubbles! Pop six of them.", .pop(["🫧"], count: 6, bubbles: true), "Pop! Bubbly dolphin fun."),
            Game("Help the dolphin jump over the waves!", .hop("dolphin", on: "🌊", to: "🏝️"), "Splash! The dolphin made it!"),
            Game("The dolphin picture is in pieces! Can you fix it?", .puzzle(picture: "dolphin-jumping"), "A jumping dolphin!"),
            Game("Who lives in the sea? Who lives on the land? Sort them.", .sort(Bin(label: "Sea", color: 0x2F7FE0, sea: true), Bin(label: "Land", color: 0x3FA34D), [
                .sea("dolphin"), .land("kangaroo"), .sea("crab"), .land("koala"), .sea("octopus")]), "The octopus lives in the sea. Great sorting!"),
            Game("Sea friends are playing under the cards. Find two the same.", .memory(["dolphin", "whale", "fish"]), "You found all the sea friends!"),
            Game("It's dark under the sea. Shine the light. Who is there?", .light(["dolphin", "octopus", "crab"]), "Hello, sea friends!"),
            Game("Splash along with the dolphin! Tap the drum that lights up.", .music(.rowYourBoat, drum: "🐬"), "What a splashy song!"),
            Game("How many dolphins are swimming? Touch each one.", .count("dolphin", 4), "Four dolphins!"),
        ],
        // Hippo
        "a23-d160": [
            Game("The hippo opens wide! Give the hippo three watermelons.", .feed(mouth: "hippo", food: "🍉", sound: nil), "Chomp! Yummy watermelon."),
            Game("The hippo is hot! Press and hold to fill the pool with water.", .hold(from: "🪣", to: "🌊", button: "🦛"), "Splash! A cool pool for the hippo."),
            Game("The hippo is having a bubble bath! Rub the bubbles away.", .wipe(picture: "hippo-water", .suds), "A clean, happy hippo!"),
            Game("Three hippos! Small, medium, big. Put them in order.", .order("hippo"), "A hippo family!"),
            Game("Which one is not a hippo? Look carefully.", .odd([("hippo", "elephant"), ("🦛", "🐘"), ("hippo", "pig")]), "Clever! You know the hippo."),
            Game("Stomp like a big hippo! Stomp, stomp!", .move("hippo", .stomp), "What big hippo stomps!"),
            Game("The hippo hides under the water. Tap the hippo when it pops up!", .peek("hippo", from: "🌊"), "Splash! Peekaboo, hippo!"),
            Game("The hippo wants to munch grass. Lead the hippo to each bunch!", .gather("hippo", "🌿"), "Munch! The hippo is full."),
        ],
        // Koala
        "a23-d161": [
            Game("The koala is sleepy. Press and hold to make it night time.", .hold(from: "☀️", to: "🌙", button: "🐨"), "Night night, koala. Sweet dreams!"),
            Game("The koala wants to go home to the tree. Follow the path!", .path(traveler: "koala", goal: "koala-tree", bends: 2, color: 0x8A8F99), "Up in the tree! Cozy koala."),
            Game("The sleepy koala picture fell apart! Can you fix it?", .puzzle(picture: "koala-sleeping"), "Shh! A sleeping koala."),
            Game("Let's dress up the koala. Put the stickers on!", .sticker(picture: "koala", ["🎀", "⭐", "🌸", "💛", "🌼"]), "What a fancy koala!"),
            Game("Tree friends! Match each one to its shadow.", .shadow(["koala", "bear", "monkey"]), "All the tree friends found their shadows!"),
            Game("How many koalas are in the tree? Touch each one.", .count("koala", 3), "Three koalas!"),
            Game("The koala loves leaves. Climb to each one!", .gather("koala", "🍃"), "Munch! A full, sleepy koala."),
            Game("Sing the koala to sleep! Tap the drum that lights up.", .music(.sleepingBrother, drum: "🐨"), "Shh... the koala is asleep."),
        ],
        // Snail
        "a23-d162": [
            Game("Follow the swirl on the snail's shell. Slide round and round!", .trace(.spiral, traveler: "snail", color: 0xC8783C), "Round and round! A swirly shell."),
            Game("The snail is hungry. Pull up the lettuce!", .pull("🥬", .soil), "Three crunchy lettuces for the snail!"),
            Game("Find all four snails in the garden!", .findAll("🐌", among: ["🐞", "🦋", "🐝", "🌸"]), "You found every snail!"),
            Game("The snail is hiding under a mushroom. Can you find it?", .hide("snail", behind: "🍄"), "There you are, little snail!"),
            Game("It's rainy and foggy. Rub the window. Who is there?", .wipe(picture: "snail-rain", .fog), "It's a snail in the rain!"),
            Game("Slide slowly like a snail. Sway side to side.", .move("snail", .sway), "Slowly, slowly! Good snail."),
            Game("The garden friends got mixed up! Tap to make a snail.", .mix(["snail", "ladybug", "butterfly"], target: "snail"), "That's the snail!"),
            Game("Three snails! Put them in order: small, medium, big.", .order("snail"), "Small, medium, big! A snail family."),
        ],
        // Crab
        "a23-d163": [
            Game("The crab wants to go home to the sandcastle. Follow the path!", .path(traveler: "crab", goal: "crab-sandcastle", bends: 1, color: 0xE5383B), "Home on the sandcastle!"),
            Game("Shells are hiding in the sand. Pull them up for the crab!", .pull("🐚", .sand), "Three pretty shells!"),
            Game("Shells are falling! Slide the crab to catch them.", .catch("🐚", with: "crab"), "Click, click! So many shells."),
            Game("The waves washed sand on the picture. Rub it away!", .wipe(picture: "crab-beach", .sand), "It's a little crab!"),
            Game("Beach treasures are under the cards. Find two the same.", .memory(["crab", "🐚", "⭐"]), "You found all the beach treasures!"),
            Game("How many crabs are on the beach? Touch each one.", .count("crab", 5), "Five crabs!"),
            Game("This crab lost its color. Paint it any way you like!", .paint("crab"), "What a bright crab!"),
            Game("Which one is not like the others? Look at the beach.", .odd([("crab", "octopus"), ("🦀", "🐙"), ("🐚", "🐟")]), "Clever! You spotted it."),
        ],
        // Squirrel
        "a23-d164": [
            Game("The squirrel is collecting nuts. Lead it to each one!", .gather("squirrel", "🌰"), "Crunch! A pile of nuts."),
            Game("The squirrel hid a nut under the leaves. Can you find it?", .hide("🌰", behind: "🍂"), "Found it! Clever you."),
            Game("The squirrel is hungry! Give it three nuts.", .feed(mouth: "squirrel", food: "🌰", sound: "squirrel-crunch"), "Crunch, crunch! Yummy nuts."),
            Game("The squirrel picture is in pieces! Can you fix it?", .puzzle(picture: "squirrel-tree"), "A climbing squirrel!"),
            Game("The squirrel is playing peekaboo in the trees. Tap it when it peeks out!", .peek("squirrel", from: "🌲"), "Peekaboo, squirrel!"),
            Game("Three squirrels! Line them up: small, medium, big.", .order("squirrel"), "Small, medium, big! Fluffy tails."),
            Game("Leap like a squirrel from branch to branch! Jump!", .move("squirrel", .jump), "What a jumpy squirrel!"),
            Game("Night in the forest. Move the light to find who is awake.", .light(["squirrel", "owl", "wolf"]), "Good night, forest friends!"),
        ],
        // Flamingo
        "a23-d165": [
            Game("Stand on one leg like a flamingo. Wobble side to side!", .move("flamingo", .sway), "Wobble, wobble! Great balancing."),
            Game("Find all four pink flamingos!", .findAll("🦩", among: ["🦆", "🐸", "🐟", "🌸"]), "Four pink flamingos!"),
            Game("This flamingo lost its pink. Color it in!", .paint("flamingo"), "A bright flamingo!"),
            Game("Help the flamingo hop across the lily pads!", .hop("flamingo", on: "🪷", to: "🌴"), "Splash! The flamingo made it!"),
            Game("Pond friends! Match each one to its shadow.", .shadow(["flamingo", "duck", "crocodile"]), "Every pond friend found its shadow!"),
            Game("Shrimp are falling! Slide the flamingo to catch them.", .catch("🦐", with: "flamingo"), "Flamingos love shrimp! Yum."),
            Game("How many flamingos are standing in the pond? Touch each one.", .count("flamingo", 4), "Four flamingos!"),
            Game("It's misty on the pond. Rub the mist away. Who is there?", .wipe(picture: "flamingo-flock", .fog), "A flock of flamingos!"),
        ],
        // Seal
        "a23-d166": [
            Game("Help the seal slide across the ice to the sea!", .hop("seal", on: "🧊", to: "🌊"), "Splash! Into the sea!"),
            Game("The seal is hungry! Give it three fish.", .feed(mouth: "seal", food: "🐟", sound: "seal-clap"), "Arf, arf! Thank you!"),
            Game("Balls are falling! Slide the seal to catch them on its nose.", .catch("⚽", with: "seal"), "What a clever seal!"),
            Game("The seal picture broke apart! Can you fix it?", .puzzle(picture: "seal-ball"), "A seal with a ball!"),
            Game("Snow is falling on the picture! Rub it away. Who is there?", .wipe(picture: "seal-ice", .snow), "A seal on the ice!"),
            Game("Clap along with the seal! Tap the drum that lights up.", .music(.littleLamb, drum: "🦭"), "Arf, arf! Great clapping."),
            Game("Let's dress up the seal. Put the stickers on!", .sticker(picture: "seal", ["🎀", "⭐", "🌸", "💛", "🎈"]), "What a fancy seal!"),
            Game("The ice friends got mixed up! Tap to make a seal.", .mix(["seal", "penguin", "whale"], target: "seal"), "That's the seal!"),
        ],
        // Orange
        "col-orange": [
            Game("Oranges are floating up! Pop six of them.", .pop(["🍊"], count: 6, bubbles: false), "Pop, pop! Juicy oranges!"),
            Game("Find all four orange carrots!", .findAll("🥕", among: ["🥦", "🍇", "🍓", "🫐"]), "Crunch! Four orange carrots!"),
            Game("Orange things go here, purple things go there. Can you sort them?", .sort(Bin(label: "Orange", color: 0xF5871F), Bin(label: "Purple", color: 0x8E5BC8), [
                .item("🍊", "orange", "orange", first: true), .item("🍇", "bunch of grapes", "purple", first: false), .item("🥕", "carrot", "orange", first: true),
                .item("🍆", "eggplant", "purple", first: false), .item("🎃", "pumpkin", "orange", first: true)]), "The pumpkin is orange. Great sorting!"),
            Game("Orange carrots are growing! Pull them up.", .pull("🥕", .soil), "Three orange carrots!"),
            Game("Oranges are falling! Slide the basket to catch them.", .catch("🍊", with: "🧺"), "A basket full of oranges!"),
            Game("Orange, purple, orange, purple. What comes next?", .pattern([(["🍊", "🍇", "🍊", "🍇"], "🍊"), (["🧡", "💜", "🧡", "💜"], "🧡"), (["🥕", "🥕", "🍆", "🥕", "🥕"], "🍆")]), "Orange patterns! Clever!"),
            Game("Knock on the orange pumpkin. Tap, tap, tap! Who is inside?", .hatch("🎃", inside: "cat"), "A kitten in the pumpkin! Meow!"),
            Game("Which one is not orange? Look closely.", .odd([("🍊", "🍏"), ("🧡", "💙"), ("🥕", "🥦")]), "Yes! You know orange."),
        ],
        // Purple
        "col-purple": [
            Game("Find all four bunches of purple grapes!", .findAll("🍇", among: ["🍓", "🍌", "🍊", "🥝"]), "Yum! Four bunches of grapes!"),
            Game("Purple things are under the cards. Find two the same.", .memory(["🍇", "🍆", "💜"]), "You found all the purple pairs!"),
            Game("Match each fruit to the heart of the same color. Look for purple!", .match([("🍇", "💜"), ("🍊", "🧡"), ("🍓", "❤️")]), "Every fruit found its heart!"),
            Game("Roll the purple ball around the circle!", .trace(.circle, traveler: "🟣", color: 0x8E5BC8), "Round and round! Purple fun."),
            Game("Purple bubbles! Pop six of them.", .pop(["💜"], count: 6, bubbles: true), "Pop! All the purple bubbles are gone."),
            Game("Press and hold to grow a purple flower!", .hold(from: "🌱", to: "🪻", button: "💧"), "A pretty purple flower!"),
            Game("Which one is not purple? Look closely.", .odd([("🍇", "🍌"), ("💜", "💛"), ("🍆", "🥕")]), "Yes! You know purple."),
            Game("Purple grape party! Tap the drum that lights up.", .music(.hotCrossBuns, drum: "🍇"), "What a purple party!"),
        ],
        // Pink
        "col-pink": [
            Game("Find all four pink flowers!", .findAll("🌸", among: ["🌻", "🍀", "🍁", "🌼"]), "Four pink flowers! Sniff!"),
            Game("Pink bubbles are floating by! Pop six of them.", .pop(["🩷"], count: 6, bubbles: true), "Pop! Pretty pink bubbles."),
            Game("The pink piglet is hiding behind a flower. Can you find it?", .hide("pig", behind: "🌸"), "Oink! There's the pink piglet!"),
            Game("Pink things go here, blue things go there. Can you sort them?", .sort(Bin(label: "Pink", color: 0xF47EB4), Bin(label: "Blue", color: 0x2F7FE0), [
                .item("🌸", "flower", "pink", first: true), .item("🐳", "whale", "blue", first: false), .item("🐷", "pig", "pink", first: true),
                .item("🫐", "blueberry", "blue", first: false), .item("🦩", "flamingo", "pink", first: true)]), "The flamingo is pink. Great sorting!"),
            Game("The flamingo walks around a big pink heart. Slide along!", .trace(.heart, traveler: "🦩", color: 0xF47EB4), "A big pink heart!"),
            Game("Pink petals are falling! Slide the basket to catch them.", .catch("🌸", with: "🧺"), "A basket full of pink petals!"),
            Game("Pink, yellow, pink, yellow. What comes next?", .pattern([(["🌸", "🌼", "🌸", "🌼"], "🌸"), (["🩷", "💛", "🩷", "💛"], "🩷"), (["🐷", "🐷", "🐸", "🐷", "🐷"], "🐸")]), "Pretty pink patterns!"),
            Game("Stretch up tall like a pink flamingo!", .move("flamingo", .stretch), "So tall and so pink!"),
        ],
        // Brown
        "col-brown": [
            Game("Find all four brown teddy bears!", .findAll("🧸", among: ["🐸", "🎈", "⚽", "🌸"]), "Hug! Four brown teddies!"),
            Game("Brown potatoes are hiding in the ground. Pull them up!", .pull("🥔", .soil), "Three brown potatoes!"),
            Game("The brown puppy is in a bubble bath! Rub the bubbles away.", .wipe(picture: "dog", .suds), "A clean brown puppy!"),
            Game("Brown things go here, green things go there. Can you sort them?", .sort(Bin(label: "Brown", color: 0x8B5A2B), Bin(label: "Green", color: 0x3FA34D), [
                .item("🧸", "teddy bear", "brown", first: true), .item("🐸", "frog", "green", first: false), .item("🌰", "nut", "brown", first: true),
                .item("🥦", "broccoli", "green", first: false), .item("🪵", "log", "brown", first: true)]), "The log is brown. Great sorting!"),
            Game("The brown bear wants honey. Lead it to each pot!", .gather("bear", "🍯"), "Yum! The bear found all the honey."),
            Game("Which one is not brown? Look closely.", .odd([("🧸", "🐸"), ("🤎", "💙"), ("🌰", "🍓")]), "Yes! You know brown."),
            Game("The brown squirrel is peeking out of the logs. Tap it!", .peek("squirrel", from: "🪵"), "Peekaboo, brown squirrel!"),
            Game("Join the dots to make a brown cookie!", .dots(.circle, reveals: "🍪"), "A yummy brown cookie!"),
        ],
        // Black
        "col-black": [
            Game("Find all four black balls!", .findAll("🎱", among: ["⚽", "🏀", "🎾", "🏐"]), "Four black balls!"),
            Game("It's dark! Move the light to find the black and white friends.", .light(["penguin", "panda", "zebra"]), "Black and white friends!"),
            Game("Black hearts are floating by! Pop six of them.", .pop(["🖤"], count: 6, bubbles: true), "Pop! All the black hearts are gone."),
            Game("Black things are under the cards. Find two the same.", .memory(["🐧", "🎩", "🖤"]), "You found all the black pairs!"),
            Game("Black, white, black, white. What comes next?", .pattern([(["🖤", "🤍", "🖤", "🤍"], "🖤"), (["🎱", "⚽", "🎱", "⚽"], "🎱"), (["🐧", "🐧", "⛄", "🐧", "🐧"], "⛄")]), "Black and white patterns!"),
            Game("This penguin lost its black and white. Color it in!", .paint("penguin"), "A colorful penguin!"),
            Game("Which one is not black? Look closely.", .odd([("🎱", "⚽"), ("🖤", "🤍"), ("🐧", "🐥")]), "Yes! You know black."),
            Game("Black hats are falling! Slide the basket to catch them.", .catch("🎩", with: "🧺"), "A basket full of black hats!"),
        ],
        // White
        "col-white": [
            Game("Fluffy white clouds! Tap six of them.", .pop(["☁️"], count: 6, bubbles: false), "Pop! White clouds, all gone."),
            Game("Find all four white snowmen!", .findAll("⛄", among: ["🌲", "🧤", "🦌", "🎿"]), "Brr! Four white snowmen!"),
            Game("Snow fell on the white lamb! Rub it away.", .wipe(picture: "sheep", .snow), "A fluffy white lamb!"),
            Game("White snowflakes are falling! Slide the basket to catch them.", .catch("❄️", with: "🧺"), "A basket full of snowflakes!"),
            Game("White things go here, black things go there. Can you sort them?", .sort(Bin(label: "White", color: 0x9AA5B1), Bin(label: "Black", color: 0x2B2B33), [
                .item("☁️", "cloud", "white", first: true), .item("🎱", "ball", "black", first: false), .item("🥛", "milk", "white", first: true),
                .item("🎩", "hat", "black", first: false), .item("⛄", "snowman", "white", first: true)]), "The snowman is white. Great sorting!"),
            Game("A white egg! Tap, tap, tap. What's inside?", .hatch("🥚", inside: "🐥"), "A little chick! Peep, peep!"),
            Game("Which one is not white? Look closely.", .odd([("☁️", "☀️"), ("🤍", "🖤"), ("🥛", "🧃")]), "Yes! You know white."),
            Game("Spin around like a fluffy white lamb!", .move("sheep", .spin), "Wheee! A dizzy little lamb."),
        ],
        // Five
        "num-5": [
            Game("Let's count the fish. Touch each one!", .count("🐟", 5), "Five fish!"),
            Game("Pop five balloons! One, two, three, four, five.", .pop(["🎈"], count: 5, bubbles: false), "Five balloons! Pop, pop!"),
            Game("Let's decorate the number five. Put the stickers on!", .sticker(picture: "five", ["⭐", "🎀", "🌸", "💛", "🌼"]), "What a fancy number five!"),
            Game("Join five dots to make a star!", .dots(.star, reveals: "🖐️"), "Five points! A high five!"),
            Game("Jump five times like a monkey! Jump, jump, jump, jump, jump!", .move("monkey", .jump), "Five big monkey jumps!"),
            Game("Five little ducks went swimming! Tap the drum that lights up.", .music(.rowYourBoat, drum: "🦆"), "Quack! What a ducky song!"),
            Game("Five, one, five, one. What comes next?", .pattern([(["5️⃣", "1️⃣", "5️⃣", "1️⃣"], "5️⃣"), (["⭐", "⭐", "🌙", "⭐", "⭐"], "🌙"), (["🐟", "🦀", "🐟", "🦀"], "🐟")]), "You're great at patterns!"),
            Game("Catch five falling stars in the basket!", .catch("⭐", with: "🧺"), "A basket of twinkly stars!"),
        ],
        // Six
        "num-6": [
            Game("How many eggs are in the box? Touch each one and count.", .count("🥚", 6), "Six eggs!"),
            Game("Pop six bubbles! Count with Pip.", .pop(["🫧"], count: 6, bubbles: true), "Six bubbles popped!"),
            Game("Let's decorate the number six. Put the stickers on!", .sticker(picture: "six", ["⭐", "🎀", "🌸", "💛", "🌼"]), "What a fancy number six!"),
            Game("Join six dots to make a honeycomb!", .dots(.hexagon, reveals: "🍯"), "Six sides! Sweet honey."),
            Game("The bee has six legs! Fly to each flower.", .gather("bee", "🌸"), "Buzz! Every flower!"),
            Game("Six cards are hiding things. Find two the same!", .memory(["6️⃣", "🐞", "🥚"]), "You matched them all!"),
            Game("Stomp six times like a dinosaur!", .move("dinosaur", .stomp), "Stomp, stomp! Six big stomps!"),
            Game("Six, two, six, two. What comes next?", .pattern([(["6️⃣", "2️⃣", "6️⃣", "2️⃣"], "6️⃣"), (["🥚", "🐣", "🥚", "🐣"], "🥚"), (["🐝", "🐝", "🌸", "🐝", "🐝"], "🌸")]), "Six patterns! Clever!"),
        ],
        // Seven
        "num-7": [
            Game("Seven ladybugs! Touch each one and count.", .count("🐞", 7), "Seven ladybugs!"),
            Game("Pop seven balloons! Count with Pip.", .pop(["🎈"], count: 7, bubbles: false), "Seven balloons popped!"),
            Game("Let's decorate the number seven. Put the stickers on!", .sticker(picture: "seven", ["⭐", "🎀", "🌸", "💛", "🌈"]), "What a fancy number seven!"),
            Game("The ladybug flies over the hills. Slide along!", .trace(.wave, traveler: "🐞", color: 0xE0559A), "Up and down! Clever ladybug."),
            Game("Find all four rainbows!", .findAll("🌈", among: ["☁️", "☀️", "🌧️", "⭐"]), "Four rainbows! Seven colors each!"),
            Game("Jump seven times like a frog!", .move("frog", .jump), "Seven froggy jumps!"),
            Game("Rainbow music! Tap the drum that lights up.", .music(.littleLamb, drum: "🌈"), "What a colorful song!"),
            Game("Which one is different? Look for the odd one out.", .odd([("7️⃣", "3️⃣"), ("🌈", "☁️"), ("🐞", "🐝")]), "Clever! You found it."),
        ],
        // Eight
        "num-8": [
            Game("How many octopuses are swimming? Touch each one.", .count("octopus", 8), "Eight octopuses!"),
            Game("The octopus blew eight bubbles! Pop them all.", .pop(["🫧"], count: 8, bubbles: true), "Eight bubbles popped!"),
            Game("Let's decorate the number eight. Put the stickers on!", .sticker(picture: "eight", ["⭐", "🎀", "🌸", "💛", "🐙"]), "What a fancy number eight!"),
            Game("Help the octopus hop across the coral!", .hop("octopus", on: "🪸", to: "🏝️"), "The octopus made it!"),
            Game("Eight shrimp are falling! Slide the octopus to catch them.", .catch("🦐", with: "octopus"), "Yum! Eight shrimp!"),
            Game("Wave eight arms like an octopus! Sway, sway!", .move("octopus", .sway), "Wiggly octopus arms!"),
            Game("Eight, four, eight, four. What comes next?", .pattern([(["8️⃣", "4️⃣", "8️⃣", "4️⃣"], "8️⃣"), (["🐙", "🐟", "🐙", "🐟"], "🐙"), (["🎈", "🎈", "⭐", "🎈", "🎈"], "⭐")]), "Eight great patterns!"),
            Game("Turn the cards over. Can you find the pairs?", .memory(["8️⃣", "🐙", "🎈"]), "You found every pair!"),
        ],
        // Nine
        "num-9": [
            Game("Nine blocks! Touch each one and count.", .count("🧱", 9), "Nine blocks!"),
            Game("Nine bubbles are floating up! Pop them all.", .pop(["🫧"], count: 9, bubbles: true), "Nine bubbles popped!"),
            Game("Let's decorate the number nine. Put the stickers on!", .sticker(picture: "nine", ["⭐", "🎀", "🌸", "💛", "🌼"]), "What a fancy number nine!"),
            Game("Press and hold to build a tall tower!", .hold(from: "🧱", to: "🏰", button: "🔨"), "A tall, tall tower!"),
            Game("Find all four balloons at the party!", .findAll("🎈", among: ["⭐", "🧸", "🚗", "⚽"]), "Four party balloons!"),
            Game("Hop nine times like a bunny! Can you count with Pip?", .move("rabbit", .jump), "Nine bunny hops!"),
            Game("Nine, one, nine, one. What comes next?", .pattern([(["9️⃣", "1️⃣", "9️⃣", "1️⃣"], "9️⃣"), (["🧱", "🧱", "🏠", "🧱", "🧱"], "🏠"), (["🫧", "🎈", "🫧", "🎈"], "🫧")]), "Nine out of nine!"),
            Game("Nine apples are falling! Catch them in the basket.", .catch("🍎", with: "🧺"), "A basket of apples!"),
        ],
        // Ten
        "num-10": [
            Game("Ten stars in the sky! Touch each one and count.", .count("⭐", 10), "Ten stars!"),
            Game("Ten balloons for a party! Pop them all.", .pop(["🎈"], count: 10, bubbles: false), "Ten balloons popped!"),
            Game("Let's decorate the number ten. Put the stickers on!", .sticker(picture: "ten", ["⭐", "🎀", "🌸", "💛", "🎉"]), "What a fancy number ten!"),
            Game("Join the dots to make a birthday cake!", .dots(.circle, reveals: "🎂"), "Happy birthday! Yum!"),
            Game("Spin around like a kitten and count to ten!", .move("cat", .spin), "Wheee! Dizzy kitten!"),
            Game("Ten little fingers! Tap the drum that lights up.", .music(.oldMacDonald, drum: "🥁"), "Great drumming, ten fingers!"),
            Game("Ten, five, ten, five. What comes next?", .pattern([(["🔟", "5️⃣", "🔟", "5️⃣"], "🔟"), (["🙌", "👏", "🙌", "👏"], "🙌"), (["⭐", "⭐", "🚀", "⭐", "⭐"], "🚀")]), "Ten out of ten!"),
            Game("Count down and blast off! Press and hold the button.", .hold(from: "🌍", to: "🌙", button: "🚀"), "Blast off! To the moon!"),
        ],
        // Heart
        "shp-heart": [
            Game("The bee buzzes around the heart. Slide along!", .trace(.heart, traveler: "🐝", color: 0xF2557F), "A buzzy heart!"),
            Game("Join the dots to make a heart!", .dots(.heart, reveals: "💝"), "A heart full of love!"),
            Game("Find all four hearts!", .findAll("❤️", among: ["⭐", "🔵", "🟩", "🌙"]), "Four hearts! I love you!"),
            Game("Heart bubbles! Pop six of them.", .pop(["💖"], count: 6, bubbles: true), "Pop! Lovely heart bubbles."),
            Game("Let's decorate the heart. Put the stickers on!", .sticker(picture: "heart", ["⭐", "🎀", "🌸", "💛", "✨"]), "What a pretty heart!"),
            Game("Which one is not a heart? Look closely.", .odd([("❤️", "⭐"), ("💜", "🟣"), ("💝", "🎁")]), "Yes! You know hearts."),
            Game("Hearts are hiding under the cards. Find two the same.", .memory(["❤️", "💙", "💛"]), "You matched all the hearts!"),
            Game("Heartbeat music! Tap the drum that lights up.", .music(.oldMacDonald, drum: "💗"), "Thump, thump! Lovely music."),
        ],
        // Oval
        "shp-oval": [
            Game("Slide the ladybug around the oval!", .trace(.oval, traveler: "🐞", color: 0x8E5BC8), "Around the oval! Clever ladybug."),
            Game("Join the dots to make an oval egg!", .dots(.oval, reveals: "🥚"), "An oval egg!"),
            Game("An oval egg! Tap, tap, tap. Who is inside?", .hatch("🥚", inside: "penguin"), "A baby penguin! Hello!"),
            Game("Find all four oval eggs!", .findAll("🥚", among: ["⚽", "🎁", "⭐", "🍕"]), "Four oval eggs!"),
            Game("Ovals go here, squares go there. Can you sort them?", .sort(Bin(label: "Oval", color: 0x8E5BC8), Bin(label: "Square", color: 0xE5383B), [
                .item("🥚", "egg", "an oval", first: true), .item("🎁", "present", "a square", first: false), .item("🏉", "ball", "an oval", first: true),
                .item("🧇", "waffle", "a square", first: false), .item("🫒", "olive", "an oval", first: true)]), "The olive is an oval. Great sorting!"),
            Game("Which one is not an oval? Look closely.", .odd([("🥚", "🎁"), ("🏉", "⭐"), ("🫒", "🍕")]), "Yes! You know ovals."),
            Game("Eggs are falling! Catch them gently in the basket.", .catch("🥚", with: "🧺"), "Not one egg broke!"),
            Game("Egg, circle, egg, circle. What comes next?", .pattern([(["🥚", "🔵", "🥚", "🔵"], "🥚"), (["🏉", "⚽", "🏉", "⚽"], "🏉"), (["🥚", "🥚", "🐣", "🥚", "🥚"], "🐣")]), "Oval patterns! Clever!"),
        ],
        // Rectangle
        "shp-rectangle": [
            Game("Drive the car around the rectangle!", .trace(.rectangle, traveler: "🚗", color: 0xF5871F), "Vroom! Two long sides, two short sides."),
            Game("Join the dots to make a door!", .dots(.rectangle, reveals: "🚪"), "A rectangle door! Knock, knock!"),
            Game("The kitten is hiding behind a door. Can you find it?", .hide("cat", behind: "🚪"), "Meow! There's the kitten!"),
            Game("Find all four rectangle books!", .findAll("📕", among: ["⚽", "🍩", "⭐", "🌙"]), "Four books! Time for a story."),
            Game("Rectangles are under the cards. Find two the same.", .memory(["🚪", "📕", "🧱"]), "You matched all the rectangles!"),
            Game("Which one is not a rectangle? Look closely.", .odd([("🚪", "⚽"), ("📕", "🍩"), ("🧱", "⭐")]), "Yes! You know rectangles."),
            Game("All aboard the rectangle train! Tap the drum that lights up.", .music(.rowYourBoat, drum: "🚂"), "Choo, choo! What a song!"),
            Game("Rectangles go here, circles go there. Can you sort them?", .sort(Bin(label: "Rectangle", color: 0xF5871F), Bin(label: "Circle", color: 0x2F7FE0), [
                .item("🚪", "door", "a rectangle", first: true), .item("⚽", "ball", "a circle", first: false), .item("📕", "book", "a rectangle", first: true),
                .item("🍪", "cookie", "a circle", first: false), .item("🧱", "brick", "a rectangle", first: true)]), "The brick is a rectangle. Great sorting!"),
        ],
        // Diamond
        "shp-diamond": [
            Game("Fly the kite around the diamond!", .trace(.diamond, traveler: "🪁", color: 0x2E8FA8), "Whoosh! A diamond kite."),
            Game("Join the dots to make a diamond kite!", .dots(.diamond, reveals: "🪁"), "A diamond kite! Fly high!"),
            Game("Find all four shiny diamonds!", .findAll("💎", among: ["⭐", "🔵", "❤️", "🟥"]), "Sparkle! Four diamonds!"),
            Game("Sparkly diamond bubbles! Pop six of them.", .pop(["💎"], count: 6, bubbles: true), "Pop! Sparkly diamonds."),
            Game("Which one is not a diamond? Look closely.", .odd([("🔷", "🔵"), ("💎", "⭐"), ("🪁", "🎈")]), "Yes! You know diamonds."),
            Game("Diamonds are falling! Catch them in the basket.", .catch("💎", with: "🧺"), "A basket of treasure!"),
            Game("Blue diamond, orange diamond. What comes next?", .pattern([(["🔷", "🔶", "🔷", "🔶"], "🔷"), (["💎", "⭐", "💎", "⭐"], "💎"), (["🪁", "🪁", "🎈", "🪁", "🪁"], "🎈")]), "Diamond patterns! Clever!"),
            Game("Spin like a kite in the wind!", .move("butterfly", .spin), "Whoosh! Spinning in the wind!"),
        ],
        // Moon
        "shp-moon": [
            Game("Slide the star around the moon!", .trace(.moon, traveler: "⭐", color: 0xF2C230), "Around the moon! Twinkle!"),
            Game("Join the dots to make a curvy moon!", .dots(.moon, reveals: "🌙"), "A curvy moon! Good night!"),
            Game("Under the moon it's dark. Move the light to find who is awake.", .light(["owl", "koala", "cat"]), "Good night, sleepy friends!"),
            Game("Find all four moons in the sky!", .findAll("🌙", among: ["☀️", "⭐", "☁️", "🪐"]), "Four moons!"),
            Game("Curvy bananas are falling! Slide the monkey to catch them.", .catch("🍌", with: "monkey"), "Yum! Curvy like the moon!"),
            Game("Which one is not a moon shape? Look closely.", .odd([("🌙", "☀️"), ("🍌", "🍎"), ("🌙", "⭐")]), "Yes! You know the moon."),
            Game("Sing a moon lullaby! Tap the drum that lights up.", .music(.sleepingBrother, drum: "🌙"), "Shh... good night, moon."),
            Game("Moon, sun, moon, sun. What comes next?", .pattern([(["🌙", "☀️", "🌙", "☀️"], "🌙"), (["🌙", "⭐", "🌙", "⭐"], "🌙"), (["⭐", "⭐", "🌙", "⭐", "⭐"], "🌙")]), "Moon patterns! Clever!"),
        ],
        // Hexagon
        "shp-hexagon": [
            Game("Help the bee buzz around the hexagon. Six sides!", .trace(.hexagon, traveler: "🐝", color: 0x3FA34D), "Six sides! Buzz, buzz!"),
            Game("Join six dots to make a hexagon!", .dots(.hexagon, reveals: "bee"), "A hexagon for the bee!"),
            Game("The bee is collecting honey. Fly to each honey pot!", .gather("bee", "🍯"), "Buzz! So much honey!"),
            Game("How many bees are buzzing? Touch each one.", .count("bee", 6), "Six bees!"),
            Game("Find all four busy bees!", .findAll("🐝", among: ["🦋", "🐞", "🌸", "🍃"]), "Buzz! Four busy bees!"),
            Game("The honeycomb picture is in pieces! Can you fix it?", .puzzle(picture: "bee-honeycomb"), "Sweet honeycomb!"),
            Game("Press and hold to help the bees make honey!", .hold(from: "🌸", to: "🍯", button: "🐝"), "Yum! Golden honey!"),
            Game("Buzzy bee music! Tap the drum that lights up.", .music(.hotCrossBuns, drum: "🐝"), "Buzz, buzz! What a song!"),
        ],
        // A
        "let-a": [
            Game("Help the ant walk along the letter A!", .trace(.letterA, traveler: "🐜", color: 0xE5383B), "You made a letter A! Good job, little ant."),
            Game("The letter A is hiding four times. Can you find them all?", .findAll("a", among: ["o", "m", "s", "t"]), "You found every letter A!"),
            Game("The horse wants something that starts with A. Give it three apples!", .feed(mouth: "horse", food: "🍎", sound: nil), "Crunch! Apple starts with A."),
            Game("Apples are falling from the tree! Slide the basket to catch them.", .catch("🍎", with: "🧺"), "A basket full of apples!"),
            Game("There's a letter under the sand. Rub it clean! Which one is it?", .wipe(picture: "a", .sand), "It's the letter A!"),
            Game("Letters are floating in the bubbles! Pop six of them.", .pop(["a"], count: 6, bubbles: true), "Pop! You popped every letter A!"),
            Game("Airplane starts with A! Put your arms out and fly side to side.", .move("✈️", .sway), "What a smooth landing!"),
            Game("The ant is hiding behind an apple. Can you find the ant?", .hide("🐜", behind: "🍎"), "There's the ant! Ant starts with A."),
        ],
        // B
        "let-b": [
            Game("Buzz along the letter B with the bee!", .trace(.letterB, traveler: "bee", color: 0x2F7FE0), "Buzz, buzz! You made a letter B!"),
            Game("Look for the letter B. There are four of them!", .findAll("b", among: ["a", "o", "t", "m"]), "You found every letter B!"),
            Game("The bear is playing peekaboo behind the tree. Tap the bear when it peeks out!", .peek("bear", from: "🌳"), "Peekaboo! Bear starts with B."),
            Game("Yummy bananas! Touch each one to count them.", .count("🍌", 4), "Banana starts with B."),
            Game("Bear, bee and butterfly are under the cards. Find two the same.", .memory(["bear", "bee", "butterfly"]), "Bear, bee, butterfly! They all start with B."),
            Game("Balloon starts with B! Pop six balloons.", .pop(["🎈"], count: 6, bubbles: false), "Bye bye, balloons!"),
            Game("Does it start with B or with A? Put each one with its letter.", .sort(Bin(label: "B", color: 0x2F7FE0), Bin(label: "A", color: 0xE5383B), [
                .starts("🏀", "ball", "B", first: true), .starts("🍎", "apple", "A", first: false), .starts("🚌", "bus", "B", first: true),
                .starts("🍌", "banana", "B", first: true), .starts("🐜", "ant", "A", first: false)]), "Ant starts with A. You know your letters!"),
            Game("The letter B is in pieces! Can you put it together?", .puzzle(picture: "b"), "You built a letter B!"),
        ],
        // C
        "let-c": [
            Game("Drive the car along the curvy letter C!", .trace(.letterC, traveler: "🚗", color: 0xF5871F), "Vroom! You made a letter C!"),
            Game("Can you spot all four of the letter C?", .findAll("c", among: ["b", "t", "m", "a"]), "You found every letter C!"),
            Game("Cat and cookie start with C! Help the cat find the cookies.", .gather("cat", "🍪"), "Crunch! The cat found all the cookies."),
            Game("Carrot starts with C! Give the cow three carrots.", .feed(mouth: "cow", food: "🥕", sound: nil), "Moo! Thank you for the carrots."),
            Game("The cat is hiding behind a car. Can you find the cat?", .hide("cat", behind: "🚗"), "Meow! Cat starts with C."),
            Game("Letters are standing in a row. What comes next?", .pattern([(["a", "b", "a", "b"], "a"), (["c", "c", "a", "c", "c"], "a"), (["b", "c", "b", "c"], "b")]), "You know your letter patterns!"),
            Game("Cookies are falling! Slide the bowl to catch them.", .catch("🍪", with: "🥣"), "So many cookies! Cookie starts with C."),
            Game("Three letters! Put them in order: small, medium, big.", .order("c"), "Small, medium, big! All letter C."),
        ],
        // D
        "let-d": [
            Game("Take the dog for a walk around the letter D!", .trace(.letterD, traveler: "dog", color: 0x3FA34D), "Woof! You made a letter D!"),
            Game("The letter D is playing hide and seek. Find all four!", .findAll("d", among: ["s", "a", "m", "t"]), "You found every letter D!"),
            Game("Drum starts with D! Tap the drum that lights up.", .music(.oldMacDonald, drum: "🥁"), "Dum, dum! You're a great drummer!"),
            Game("Something in this egg starts with D. Tap, tap, tap!", .hatch("🥚", inside: "dinosaur"), "A dinosaur! Dinosaur starts with D."),
            Game("It's dark! Move the light to find three friends who start with D.", .light(["dog", "duck", "dolphin"]), "They all start with D!"),
            Game("Letters are hiding under the cards. Find two the same.", .memory(["b", "c", "d"]), "You matched all the letters!"),
            Game("Color the letter D any way you like!", .paint("d"), "What a beautiful letter D!"),
            Game("Duck starts with D! Waddle, waddle like a duck.", .move("duck", .waddle), "Quack, quack! Good waddling."),
        ],
        // E
        "let-e": [
            Game("Help the elephant walk along the letter E!", .trace(.letterE, traveler: "elephant", color: 0x8E5BC8), "Stomp, stomp! You made a letter E!"),
            Game("Where are all the letter E friends? Find four of them.", .findAll("e", among: ["o", "s", "a", "d"]), "You found every letter E!"),
            Game("Egg starts with E! Tap the egg to see what's inside.", .hatch("🥚", inside: "e"), "Surprise! It's a letter E!"),
            Game("Ear starts with E! Use your ears. Who is making that sound?", .listen([
                .init(animal: "elephant", sound: "elephant-trumpet", others: ["lion", "duck"]), .init(animal: "duck", sound: "duck-quack", others: ["elephant", "cow"]),
                .init(animal: "lion", sound: "lion-roar", others: ["elephant", "frog"])]), "You have super ears!"),
            Game("So many eggs! Touch each one to count them.", .count("🥚", 5), "Egg starts with E."),
            Game("Every letter has a shadow. Can you match them?", .shadow(["e", "c", "d"]), "You matched every letter!"),
            Game("There's mud on the picture! Rub it off. Who starts with E?", .wipe(picture: "elephant", .mud), "It's the elephant! All clean."),
            Game("Stomp like a big elephant! Boom, boom, boom!", .move("elephant", .stomp), "Great stomping! Elephant starts with E."),
        ],
        // F
        "let-f": [
            Game("Help the fish swim along the letter F!", .trace(.letterF, traveler: "fish", color: 0x2E8FA8), "Splash! You made a letter F!"),
            Game("Four of these are the letter F. Can you find them?", .findAll("f", among: ["o", "c", "s", "b"]), "You found every letter F!"),
            Game("Fox starts with F! Tap the fox when it pops up.", .peek("🦊", from: "🌲"), "What a quick little fox!"),
            Game("Frog and fly start with F! Help the frog catch the flies.", .gather("frog", "🪰"), "Gulp! All the flies are gone."),
            Game("One of these doesn't match. Can you spot it?", .odd([("f", "o"), ("🌼", "🦊"), ("fish", "flamingo")]), "You have super eyes!"),
            Game("Flower starts with F! Put flowers on the letter F.", .sticker(picture: "f", ["🌸", "🌼", "🌻", "🌺", "🌷"]), "What a flowery letter F!"),
            Game("Small fish, medium fish, big fish! Put them in order.", .order("fish"), "Three fish in a row! Fish starts with F."),
            Game("Hop, frog! Jump from letter to letter.", .hop("frog", on: "f", to: "🪷"), "The frog hopped on every letter F!"),
        ],
        // G
        "let-g": [
            Game("Help the goat climb around the letter G!", .trace(.letterG, traveler: "goat", color: 0xE0559A), "Good climbing! You made a letter G!"),
            Game("Look closely! Find the letter G four times.", .findAll("g", among: ["a", "e", "t", "m"]), "You found every letter G!"),
            Game("Grapes start with G! Give the gorilla three bunches.", .feed(mouth: "gorilla", food: "🍇", sound: nil), "Yum! Gorilla starts with G too."),
            Game("Guitar starts with G! Tap the guitar that lights up.", .music(.littleLamb, drum: "🎸"), "What a lovely guitar song!"),
            Game("The goat picture is in pieces! Can you fix it?", .puzzle(picture: "goat-friends"), "Hello, goats! Goat starts with G."),
            Game("Three letters are hiding in the leaves. Pull them out!", .pull("g", .leaves), "They were all letter G!"),
            Game("Goat, gorilla and grapes are under the cards. Find two the same.", .memory(["goat", "gorilla", "🍇"]), "Goat, gorilla, grapes! They all start with G."),
            Game("A gift is hiding behind a goat. Can you find it?", .hide("🎁", behind: "goat"), "A gift! Gift starts with G."),
        ],
        // H
        "let-h": [
            Game("Help the horse trot along the letter H!", .trace(.letterH, traveler: "horse", color: 0xD98A00), "Giddy up! You made a letter H!"),
            Game("How many can you find? Tap every letter H.", .findAll("h", among: ["o", "c", "s", "b"]), "You found every letter H!"),
            Game("House starts with H! Press and hold the hammer to build one.", .hold(from: "🧱", to: "🏠", button: "🔨"), "A brand new house!"),
            Game("Hearts are floating up! Tap five hearts.", .pop(["❤️"], count: 5, bubbles: false), "Happy hearts! Heart starts with H."),
            Game("Does it start with H or with B? Put each one with its letter.", .sort(Bin(label: "H", color: 0xD98A00), Bin(label: "B", color: 0x2F7FE0), [
                .starts("🎩", "hat", "H", first: true), .starts("🚌", "bus", "B", first: false), .starts("horse", "horse", "H", first: true),
                .starts("bear", "bear", "B", first: false), .starts("hippo", "hippo", "H", first: true)]), "Hippo starts with H. You know your letters!"),
            Game("Hop starts with H! Hop, hop, hop like a bunny.", .move("rabbit", .jump), "Hooray! Happy hopping!"),
            Game("Someone rolled in the mud! Rub it off. Who starts with H?", .wipe(picture: "hippo", .mud), "It's a happy hippo!"),
            Game("Help the horse find the letter H. Follow the path!", .path(traveler: "horse", goal: "h", bends: 2, color: 0xD98A00), "The horse found the letter H!"),
        ],
        // I
        "let-i": [
            Game("Slide the ice cream along the letter I!", .trace(.letterI, traveler: "🍦", color: 0x5A6BD6), "Yum! You made a letter I!"),
            Game("The letter I is tall and straight. Can you find all four?", .findAll("i", among: ["o", "s", "g", "b"]), "You found every letter I!"),
            Game("It's raining ice cream! Slide the bowl to catch it.", .catch("🍦", with: "🥣"), "A big bowl of ice cream!"),
            Game("So much snow! Brush it away. What starts with I?", .wipe(picture: "igloo", .snow), "It's an igloo! What a cozy snow house."),
            Game("The iguana picture is in pieces! Can you fix it?", .puzzle(picture: "iguana"), "Hello, iguana! Iguana starts with I."),
            Game("Ice starts with I! Help the penguin hop across the ice.", .hop("penguin", on: "🧊", to: "🍦"), "Ice cream for the penguin!"),
            Game("Ice cream, ice, ice cream, ice. What comes next?", .pattern([(["🍦", "🧊", "🍦", "🧊"], "🍦"), (["i", "c", "i", "c"], "i"), (["🍦", "🍦", "🍪", "🍦", "🍦"], "🍪")]), "You're a pattern star!"),
            Game("Let's make the letter I yummy! Put the treats on.", .sticker(picture: "i", ["🍓", "🍒", "🍬", "🍫", "🌟"]), "What a yummy letter I!"),
        ],
        // J
        "let-j": [
            Game("Help the jellyfish swim along the letter J!", .trace(.letterJ, traveler: "🪼", color: 0xF2557F), "Wiggle, wiggle! You made a letter J!"),
            Game("The letter J has a curly tail. Find all four!", .findAll("j", among: ["o", "a", "m", "e"]), "You found every letter J!"),
            Game("Jump starts with J! Jump, jump, jump like a frog.", .move("frog", .jump), "Great jumping! Up so high!"),
            Game("The jellyfish is hungry. Help it find five little shrimp.", .gather("🪼", "🦐"), "Yum, yum! All full."),
            Game("The jellyfish is playing in the coral. Tap it when it pops up!", .peek("🪼", from: "🪸"), "Peekaboo, jellyfish!"),
            Game("Jar starts with J! Slide the jar to catch the falling letters.", .catch("j", with: "🫙"), "A jar full of the letter J!"),
            Game("A jigsaw puzzle! Can you put the jellyfish together?", .puzzle(picture: "jellyfish"), "Jellyfish and jigsaw start with J!"),
            Game("One of these is not the same. Can you find it?", .odd([("j", "o"), ("🧃", "🥛"), ("🪼", "fish")]), "Super looking! You found them all."),
        ],
        // K
        "let-k": [
            Game("Fly the kite along the letter K!", .trace(.letterK, traveler: "🪁", color: 0x1F9E8F), "Up, up! You made a letter K!"),
            Game("Four letters here are the letter K. Tap each one!", .findAll("k", among: ["o", "g", "s", "d"]), "You found every letter K!"),
            Game("The koala wants to climb home. Follow the path to the tree!", .path(traveler: "koala", goal: "koala-tree", bends: 3, color: 0x1F9E8F), "Home at last! Koala starts with K."),
            Game("Boing, boing! Help the kangaroo jump across the letters.", .hop("kangaroo", on: "k", to: "🌳"), "The kangaroo jumped on every letter K!"),
            Game("Key starts with K! Open door number two.", .doors(["kangaroo", "koala", "goat", "duck"], order: [2, 1]), "Kangaroo and koala start with K!"),
            Game("Kite, key and kiwi are under the cards. Find two the same.", .memory(["🪁", "🔑", "🥝"]), "Kite, key, kiwi! They all start with K."),
            Game("Look at the shadows! Two are animals and one is a letter.", .shadow(["kangaroo", "koala", "k"]), "Kangaroo, koala and the letter K!"),
            Game("Kites are flying high! Tap six kites.", .pop(["🪁"], count: 6, bubbles: false), "So many kites! Kite starts with K."),
        ],
        // L
        "let-l": [
            Game("Help the ladybug walk along the letter L!", .trace(.letterL, traveler: "ladybug", color: 0xC0392B), "Down and across! You made a letter L!"),
            Game("Let's look for the letter L. Find all four!", .findAll("l", among: ["o", "c", "s", "a"]), "You found every letter L!"),
            Game("The ladybug is hiding behind a leaf. Which leaf is it?", .hide("ladybug", behind: "🍃"), "Hello, ladybug! Ladybug starts with L."),
            Game("Listen starts with L! Who is making that sound?", .listen([
                .init(animal: "lion", sound: "lion-roar", others: ["pig", "duck"]), .init(animal: "pig", sound: "pig-oink", others: ["lion", "cow"]),
                .init(animal: "cow", sound: "cow-moo", others: ["lion", "frog"])]), "You are a great listener!"),
            Game("Does it start with L or with K? Put each one with its letter.", .sort(Bin(label: "L", color: 0xC0392B), Bin(label: "K", color: 0x1F9E8F), [
                .starts("🍋", "lemon", "L", first: true), .starts("🔑", "key", "K", first: false), .starts("lion", "lion", "L", first: true),
                .starts("🪁", "kite", "K", first: false), .starts("🍭", "lollipop", "L", first: true)]), "Lollipop starts with L. You know your letters!"),
            Game("Color the letter L any way you like!", .paint("l"), "What a lovely letter L!"),
            Game("Yellow lemons! Touch each one to count them.", .count("🍋", 5), "Lemon starts with L."),
            Game("Stand up tall like the letter L! Reach up high.", .move("lion", .stretch), "So tall! Lion starts with L."),
        ],
        // M
        "let-m": [
            Game("Help the monkey climb along the letter M!", .trace(.letterM, traveler: "monkey", color: 0x8B5A2B), "Ooh, ooh! You made a letter M!"),
            Game("The letter M looks like two mountains. Can you find all four?", .findAll("m", among: ["o", "s", "c", "e"]), "You found every letter M!"),
            Game("Mango starts with M! Give the monkey three mangoes.", .feed(mouth: "monkey", food: "🥭", sound: nil), "Yum! Monkey and mango start with M."),
            Game("The mouse is hungry. Help it find all the cheese.", .gather("mouse", "🧀"), "Squeak! Mouse starts with M."),
            Game("The monkey is hiding in the palm trees. Tap it when it pops up!", .peek("monkey", from: "🌴"), "Ooh, ooh! What a silly monkey!"),
            Game("Monkey, mouse and moon are under the cards. Find two the same.", .memory(["monkey", "mouse", "🌙"]), "Monkey, mouse, moon! They all start with M."),
            Game("Music starts with M! Shake the maraca that lights up.", .music(.littleLamb, drum: "🪇"), "Shake, shake! What lovely music!"),
            Game("The moon is hiding behind a cloud. Can you find it?", .hide("🌙", behind: "☁️"), "There's the moon! Moon starts with M."),
        ],
        // N
        "let-n": [
            Game("Fly the little bird along the letter N!", .trace(.letterN, traveler: "🐦", color: 0xE5383B), "Tweet, tweet! You made a letter N!"),
            Game("The letter N is hiding here. Can you find four?", .findAll("n", among: ["o", "s", "c", "t"]), "You found every letter N!"),
            Game("Nut starts with N! Help the squirrel find the nuts.", .gather("squirrel", "🥜"), "Crunch! The squirrel found every nut."),
            Game("Look at all the nests! Touch each one to count them.", .count("🪺", 4), "Nest starts with N."),
            Game("The narwhal picture is in pieces! Can you fix it?", .puzzle(picture: "narwhal"), "Hello, narwhal! Narwhal starts with N."),
            Game("There's dirt all over the picture! Rub it off. What starts with N?", .wipe(picture: "nest", .dirt), "It's a nest with little eggs!"),
            Game("Night starts with N! Move the light to find three friends in the dark.", .light(["owl", "mouse", "wolf"]), "Good night, friends! Night starts with N."),
            Game("Three letters are buried in the sand. Pull them out!", .pull("n", .sand), "They were all letter N!"),
        ],
        // O
        "let-o": [
            Game("Help the octopus swim around the letter O!", .trace(.letterO, traveler: "octopus", color: 0x2F7FE0), "Round and round! You made a letter O!"),
            Game("The letter O is round like a ball. Find all four!", .findAll("o", among: ["m", "t", "e", "k"]), "You found every letter O!"),
            Game("Does it start with O or with M? Put each one with its letter.", .sort(Bin(label: "O", color: 0x2F7FE0), Bin(label: "M", color: 0x8B5A2B), [
                .starts("octopus", "octopus", "O", first: true), .starts("monkey", "monkey", "M", first: false), .starts("🍊", "orange", "O", first: true),
                .starts("🥛", "milk", "M", first: false), .starts("owl", "owl", "O", first: true)]), "Owl starts with O. You know your letters!"),
            Game("Juicy oranges are falling! Can you catch them in the basket?", .catch("🍊", with: "🧺"), "So many oranges! Orange starts with O."),
            Game("The owl is hiding behind a tree. Which tree is it?", .hide("owl", behind: "🌳"), "Hoot, hoot! Owl starts with O."),
            Game("Hoot, hoot! Listen for the owl. Who is making that sound?", .listen([
                .init(animal: "owl", sound: "owl-hoot", others: ["pig", "cow"]), .init(animal: "cat", sound: "cat-meow", others: ["owl", "duck"]),
                .init(animal: "octopus", sound: "octopus-bloop", others: ["dog", "lion"])]), "Owl and octopus start with O!"),
            Game("One of these is different. Can you find the odd one out?", .odd([("o", "k"), ("🍊", "🍌"), ("octopus", "crab")]), "Odd starts with O! Great looking!"),
            Game("Wiggle your arms like an octopus! Side to side.", .move("octopus", .sway), "Wiggle, wiggle! So many arms!"),
        ],
        // P
        "let-p": [
            Game("Help the penguin slide along the letter P!", .trace(.letterP, traveler: "penguin", color: 0xF5871F), "Whee! You made a letter P!"),
            Game("Peek, peek! Where is the letter P? Find all four.", .findAll("p", among: ["m", "s", "e", "a"]), "You found every letter P!"),
            Game("Paint starts with P! Paint the letter any way you like.", .paint("p"), "What a pretty letter P!"),
            Game("Popcorn starts with P! Pop six pieces.", .pop(["🍿"], count: 6, bubbles: false), "Pop, pop, pop! Yummy popcorn!"),
            Game("It's dark! Move the light to find three friends who start with P.", .light(["penguin", "pig", "panda"]), "Penguin, pig, panda! They all start with P."),
            Game("Pear starts with P! Give the pig three pears.", .feed(mouth: "pig", food: "🍐", sound: nil), "Oink! Thank you for the pears."),
            Game("Small panda, medium panda, big panda! Put them in order.", .order("panda"), "Three pandas in a row! Panda starts with P."),
            Game("Who is behind the door? Open door number three!", .doors(["pig", "penguin", "parrot", "panda"], order: [3, 1]), "Parrot and pig start with P!"),
        ],
        // Q
        "let-q": [
            Game("Slide the golden crown around the letter Q!", .trace(.letterQ, traveler: "👑", color: 0x3FA34D), "So shiny! You made a letter Q!"),
            Game("The letter Q has a little tail. Find all four!", .findAll("q", among: ["t", "s", "m", "a"]), "You found every letter Q!"),
            Game("The queen lost her crown! Follow the path to bring it back.", .path(traveler: "👑", goal: "queen", bends: 2, color: 0x3FA34D), "Thank you! Queen starts with Q."),
            Game("The quail picture is in pieces! Can you put it together?", .puzzle(picture: "quail"), "Hello, quail! Quail starts with Q."),
            Game("It's so foggy! Rub the fog away. Who starts with Q?", .wipe(picture: "queen", .fog), "It's the queen! Hello!"),
            Game("Make the letter Q sparkle! Put the jewels on.", .sticker(picture: "q", ["💎", "👑", "💜", "🌟", "💍"]), "What a royal letter Q!"),
            Game("Quack starts with Q! Shh, listen. Who is making that sound?", .listen([
                .init(animal: "duck", sound: "duck-quack", others: ["lion", "pig"]), .init(animal: "frog", sound: "frog-croak", others: ["duck", "cow"]),
                .init(animal: "sheep", sound: "sheep-baa", others: ["duck", "cat"])]), "Quack, quack! Quiet ears hear everything!"),
            Game("There's a present for the queen! Tap, tap, tap to open it.", .hatch("🎁", inside: "👑"), "Look! The queen has a new crown!"),
        ],
        // R
        "let-r": [
            Game("Fly the rocket along the letter R!", .trace(.letterR, traveler: "🚀", color: 0x8E5BC8), "Zoom! You made a letter R!"),
            Game("Ready, set, look! Find the letter R four times.", .findAll("r", among: ["o", "t", "s", "c"]), "You found every letter R!"),
            Game("Hop, rabbit! Jump across the letters to the rainbow.", .hop("rabbit", on: "r", to: "🌈"), "Rabbit and rainbow start with R!"),
            Game("Rose starts with R! Press and hold the water to help it grow.", .hold(from: "🌱", to: "🌹", button: "💧"), "What a beautiful red rose!"),
            Game("Robot, rocket, robot, rocket. What comes next?", .pattern([(["🤖", "🚀", "🤖", "🚀"], "🤖"), (["r", "o", "r", "o"], "r"), (["🌹", "🌹", "🚀", "🌹", "🌹"], "🚀")]), "Robot, rocket, rose! They all start with R."),
            Game("Does it start with R or with S? Put each one with its letter.", .sort(Bin(label: "R", color: 0x8E5BC8), Bin(label: "S", color: 0x2E8FA8), [
                .starts("🤖", "robot", "R", first: true), .starts("☀️", "sun", "S", first: false), .starts("rabbit", "rabbit", "R", first: true),
                .starts("snail", "snail", "S", first: false), .starts("🌈", "rainbow", "R", first: true)]), "Rainbow starts with R. You know your letters!"),
            Game("Walk like a robot! Stomp, stomp, stomp.", .move("🤖", .stomp), "Beep, beep! Robot starts with R."),
            Game("Raccoon starts with R! Tap the raccoon when it peeks out.", .peek("🦝", from: "🌲"), "Hello, raccoon! What quick fingers!"),
        ],
        // S
        "let-s": [
            Game("Help the snail slide along the curvy letter S!", .trace(.letterS, traveler: "snail", color: 0x2E8FA8), "Slowly, slowly! You made a letter S!"),
            Game("The letter S curls like a snake. Can you find all four?", .findAll("s", among: ["m", "t", "a", "o"]), "You found every letter S!"),
            Game("Stars are falling from the sky! Slide the basket to catch them.", .catch("⭐", with: "🧺"), "So many shiny stars! Star starts with S."),
            Game("Seal, snail and sun are under the cards. Find two the same.", .memory(["seal", "snail", "☀️"]), "Seal, snail, sun! They all start with S."),
            Game("The seal is hungry. Help it find five fish.", .gather("seal", "🐟"), "Clap, clap! Seal starts with S."),
            Game("So many socks! Touch each one to count them.", .count("🧦", 5), "Sock starts with S."),
            Game("Somebody is under the snow! Brush it away. Who starts with S?", .wipe(picture: "seal", .snow), "It's a happy seal!"),
            Game("Join the dots in order. What shape starts with S?", .dots(.star, reveals: "⭐"), "It's a shiny star! Star starts with S."),
        ],
        // T
        "let-t": [
            Game("Drive the train along the letter T!", .trace(.letterT, traveler: "🚂", color: 0xE0559A), "Choo, choo! You made a letter T!"),
            Game("The letter T has a flat hat on top. Find all four!", .findAll("t", among: ["o", "s", "b", "e"]), "You found every letter T!"),
            Game("The turtle wants to swim. Follow the path to the sea!", .path(traveler: "turtle", goal: "🌊", bends: 2, color: 0xE0559A), "Splash! Turtle starts with T."),
            Game("Trumpet starts with T! Tap the trumpet that lights up.", .music(.hotCrossBuns, drum: "🎺"), "Toot, toot! What a great song!"),
            Game("The tiger picture is all mixed up! Can you fix it?", .puzzle(picture: "tiger-cubs"), "Hello, little tigers! Tiger starts with T."),
            Game("Turn starts with T! Turn around and around like the turtle.", .move("turtle", .spin), "Round and round! Good turning!"),
            Game("Tomatoes are bouncing by! Tap six tomatoes.", .pop(["🍅"], count: 6, bubbles: false), "So many tomatoes! Tomato starts with T."),
            Game("Can you join each letter to its friend?", .match([("t", "tiger"), ("p", "penguin"), ("s", "seal")]), "Tiger, penguin and seal found their letters!"),
        ],
        // U
        "let-u": [
            Game("Help the unicorn gallop down and up the letter U!", .trace(.letterU, traveler: "🦄", color: 0xD98A00), "Hooray! You made a letter U!"),
            Game("The letter U is like a big cup. Can you find all four?", .findAll("u", among: ["s", "t", "m", "e"]), "You found every letter U!"),
            Game("It's raining! Slide the umbrella to catch the raindrops.", .catch("💧", with: "☂️"), "Splish, splash! Umbrella starts with U."),
            Game("The unicorn is hiding behind a cloud. Which cloud is it?", .hide("🦄", behind: "☁️"), "There you are! Unicorn starts with U."),
            Game("Make the unicorn even prettier! Put the stickers on.", .sticker(picture: "unicorn", ["🌸", "⭐", "💜", "🌈", "🎀"]), "What a magical unicorn!"),
            Game("Up, up! Umbrellas are floating by. Tap six of them.", .pop(["☂️"], count: 6, bubbles: false), "Up and away! Up starts with U."),
            Game("Unicorn, umbrella and a letter are under the cards. Find two the same.", .memory(["🦄", "☂️", "u"]), "Unicorn and umbrella start with U!"),
            Game("Up starts with U! Jump up, up, up!", .move("🦄", .jump), "So high! Great jumping!"),
        ],
        // V
        "let-v": [
            Game("Drive the van down and up the letter V!", .trace(.letterV, traveler: "🚐", color: 0x5A6BD6), "Beep, beep! You made a letter V!"),
            Game("The letter V is pointy at the bottom. Find all four!", .findAll("v", among: ["o", "s", "t", "c"]), "You found every letter V!"),
            Game("Violin starts with V! Tap the violin that lights up.", .music(.rowYourBoat, drum: "🎻"), "What a beautiful violin song!"),
            Game("Vegetable starts with V! Give the rabbit three pieces of broccoli.", .feed(mouth: "rabbit", food: "🥦", sound: nil), "Munch, munch! Yummy vegetables!"),
            Game("Volcano starts with V! Tap, tap, tap. What will pop out?", .hatch("🌋", inside: "v"), "Boom! It's a letter V!"),
            Game("Small van, medium van, big van! Put them in order.", .order("🚐"), "Three vans in a row! Van starts with V."),
            Game("Does it start with V or with T? Put each one with its letter.", .sort(Bin(label: "V", color: 0x5A6BD6), Bin(label: "T", color: 0xE0559A), [
                .starts("🎻", "violin", "V", first: true), .starts("tiger", "tiger", "T", first: false), .starts("🚐", "van", "V", first: true),
                .starts("🚂", "train", "T", first: false), .starts("🌋", "volcano", "V", first: true)]), "Volcano starts with V. You know your letters!"),
            Game("There's a letter under all this mud! Rub it clean. Which one is it?", .wipe(picture: "v", .mud), "It's the letter V!"),
        ],
        // W
        "let-w": [
            Game("Help the whale swim down and up the letter W!", .trace(.letterW, traveler: "whale", color: 0xF2557F), "Splash! You made a letter W!"),
            Game("The letter W goes up and down like a wave. Find all four!", .findAll("w", among: ["o", "s", "c", "e"]), "You found every letter W!"),
            Game("Worm starts with W! The worm is hiding behind an apple. Can you find it?", .hide("🪱", behind: "🍎"), "Wiggle, wiggle! Hello, worm!"),
            Game("Who starts with W? Listen! Who is making that sound?", .listen([
                .init(animal: "wolf", sound: "wolf-howl", others: ["duck", "cat"]), .init(animal: "whale", sound: "whale-song", others: ["pig", "horse"]),
                .init(animal: "dog", sound: "dog-bark", others: ["whale", "cow"])]), "Wolf and whale start with W!"),
            Game("Watermelon starts with W! Touch each one to count them.", .count("🍉", 4), "Yum! Juicy watermelon!"),
            Game("Someone is waiting behind the doors! Open door number one.", .doors(["whale", "duck", "bear", "wolf"], order: [1, 4]), "Whale and wolf start with W!"),
            Game("The wolf picture is in pieces! Can you put it together?", .puzzle(picture: "wolf-pack"), "Ow, ow, owoo! Wolf starts with W."),
            Game("Waddle starts with W! Waddle like a penguin.", .move("penguin", .waddle), "Waddle, waddle! Good walking!"),
        ],
        // X
        "let-x": [
            Game("Help the fox run along the letter X!", .trace(.letterX, traveler: "🦊", color: 0x1F9E8F), "Criss, cross! You made a letter X!"),
            Game("The letter X is like two crossed sticks. Find all four!", .findAll("x", among: ["o", "s", "b", "e"]), "You found every letter X!"),
            Game("Box ends with X! Tap the box. Who is inside?", .hatch("📦", inside: "🦊"), "It's a fox! Fox and box end with X."),
            Game("Look at the foggy picture! Rub it clear. What starts with X?", .wipe(picture: "🩻", .fog), "It's an X-ray! You can see the bones."),
            Game("X marks the spot! Follow the path with the fox.", .path(traveler: "🦊", goal: "x", bends: 3, color: 0x1F9E8F), "You found the letter X!"),
            Game("Fox, box and X-ray are under the cards. Find two the same.", .memory(["🦊", "📦", "🩻"]), "Fox, box, X-ray! They all have an X."),
            Game("These letters lost their shadows. Can you match them?", .shadow(["x", "a", "t"]), "Every letter has its shadow!"),
            Game("Six ends with X! Pop six bubbles.", .pop(["x"], count: 6, bubbles: true), "Pop! You popped every letter X!"),
        ],
        // Y
        "let-y": [
            Game("Roll the yo-yo along the letter Y!", .trace(.letterY, traveler: "🪀", color: 0xC0392B), "Yippee! You made a letter Y!"),
            Game("The letter Y has two arms up high. Find all four!", .findAll("y", among: ["o", "s", "m", "c"]), "You found every letter Y!"),
            Game("Yarn starts with Y! Help the cat find the balls of yarn.", .gather("cat", "🧶"), "Meow! The cat found all the yarn."),
            Game("The yak picture is in pieces! Can you fix it?", .puzzle(picture: "yak"), "Hello, fluffy yak! Yak starts with Y."),
            Game("Yo-yo, yarn, yo-yo, yarn. What comes next?", .pattern([(["🪀", "🧶", "🪀", "🧶"], "🪀"), (["y", "m", "y", "m"], "y"), (["🧶", "🧶", "🪀", "🧶", "🧶"], "🪀")]), "Yes, yes, yes! Yes starts with Y."),
            Game("Yawn starts with Y! Stretch up high and yawn.", .move("cat", .stretch), "Yawn! What a big stretch!"),
            Game("Yellow starts with Y! Put yellow things on the letter Y.", .sticker(picture: "y", ["🌻", "🌟", "🍋", "🍌", "🐤"]), "What a sunny letter Y!"),
            Game("Small, medium, big! Put the balls of yarn in order.", .order("🧶"), "Three balls of yarn! Yarn starts with Y."),
        ],
        // Z
        "let-z": [
            Game("Help the zebra zigzag along the letter Z!", .trace(.letterZ, traveler: "zebra", color: 0x8B5A2B), "Zig, zag, zoom! You made a letter Z!"),
            Game("The letter Z goes zig and zag. Can you find all four?", .findAll("z", among: ["o", "c", "e", "a"]), "You found every letter Z!"),
            Game("Zoo starts with Z! It's night at the zoo. Find three animals with the light.", .light(["zebra", "lion", "elephant"]), "Good night, zoo! Zebra starts with Z."),
            Game("Jump, zebra! Zoom across the letters to the tree.", .hop("zebra", on: "z", to: "🌳"), "The zebra zoomed over every letter Z!"),
            Game("Color the zebra any way you like!", .paint("zebra"), "What a colorful zebra! Zebra starts with Z."),
            Game("The zebra family picture is in pieces! Can you fix it?", .puzzle(picture: "zebra-family"), "Hello, zebras! So many stripes!"),
            Game("Which letter goes with which animal? Join them up!", .match([("z", "zebra"), ("w", "whale"), ("d", "duck")]), "Zebra, whale and duck found their letters!"),
            Game("Zip, zip! Three letters are stuck in the soil. Pull them out!", .pull("z", .soil), "They were all letter Z! You know the whole alphabet!"),
        ],
        // Happy
        "feel-happy": [
            Game("Look, balloons! How does the puppy feel?", .feel([
                FeelRound(picture: "happy-balloons", who: "puppy", feeling: "happy", others: ["sad", "sleepy"]),
                FeelRound(picture: "sad-icecream", who: "bunny", feeling: "sad", others: ["happy", "surprised"], ask: "Oh no, the ice cream fell! How does the bunny feel?")]), "You know how friends feel!"),
            Game("Can you find all four happy faces?", .findAll("happy", among: ["sad", "angry", "sleepy", "scared"]), "So many happy faces!"),
            Game("Balloons make the puppy happy! Pop six of them.", .pop(["🎈"], count: 6, bubbles: false), "Pop, pop! What happy balloons!"),
            Game("Let's do a happy dance! Jump up and down with the bear.", .move("happy", .jump), "What a happy dance!"),
            Game("The bear's face is all mixed up! Tap to make a happy bear.", .mix(["happy", "sad", "angry"], target: "happy"), "There's that big happy smile!"),
            Game("The friends are dancing! Put stickers on their party.", .sticker(picture: "happy-dance", ["🎈", "⭐️", "💛", "🌈", "🎵"]), "What a happy party!"),
            Game("Flowers make the bear happy. Help the bear pick five!", .gather("happy", "🌻"), "A big bunch of flowers for a happy bear!"),
            Game("If you're happy, play the drum! Tap it each time it lights up.", .music(.oldMacDonald, drum: "🥁"), "What happy music!"),
        ],
        // Sad
        "feel-sad": [
            Game("Oh no! The ice cream fell down. How does the bunny feel?", .feel([
                FeelRound(picture: "sad-icecream", who: "bunny", feeling: "sad", others: ["happy", "proud"]),
                FeelRound(picture: "happy-balloons", who: "puppy", feeling: "happy", others: ["sad", "angry"], ask: "Now look at the balloons. How does the puppy feel?")]), "You are a good friend!"),
            Game("The bear is sad. Press and hold the heart to give a big, long hug!", .hold(from: "sad", to: "happy", button: "❤️"), "Your hug helped! The bear feels happy."),
            Game("The bear wants a teddy. Slide the teddy along the path to the sad bear.", .path(traveler: "🧸", goal: "sad", bends: 2, color: 0x2F7FE0), "Thank you! A teddy helps when we feel sad."),
            Game("The hug picture is in pieces! Can you fix it?", .puzzle(picture: "sad-hug"), "A big hug for the bunny!"),
            Game("Drip, drop! Let's wipe away the tears. Pop six teardrops.", .pop(["💧"], count: 6, bubbles: false), "All the tears are gone!"),
            Game("Sad bears go here, happy bears go there. Can you sort them?", .sort(Bin(label: "Sad", color: 0x2F7FE0), Bin(label: "Happy", color: 0xE8A800), [
                .feels("sad", first: true), .feels("happy", first: false), .feels("sad", first: true), .feels("happy", first: false)]), "You know sad and happy!"),
            Game("Three bears are sad. Which one is not sad? Look closely.", .odd([("sad", "happy"), ("sad", "surprised"), ("sad", "angry")]), "You looked so carefully at every face!"),
            Game("The bunny needs new ice cream. Slide the bowl to catch it!", .catch("🍨", with: "🥣"), "Ice cream to share! The bunny feels better."),
        ],
        // Angry
        "feel-angry": [
            Game("Crash! The blocks fell down. How does the kitten feel?", .feel([
                FeelRound(picture: "angry-blocks", who: "kitten", feeling: "angry", others: ["happy", "sleepy"]),
                FeelRound(picture: "sleepy-yawn", who: "panda", feeling: "sleepy", others: ["angry", "surprised"], ask: "Shh, the moon is up. How does the panda feel?")]), "You can tell just by looking!"),
            Game("The bear is angry. Press and hold to take a big, slow breath.", .hold(from: "angry", to: "happy", button: "🌬️"), "Breathe out. The bear feels much better!"),
            Game("Let's stomp the angry feeling out! Stomp, stomp, stomp!", .move("angry", .stomp), "Phew! All stomped out."),
            Game("Can you find all four angry faces?", .findAll("angry", among: ["happy", "shy", "sleepy", "sad"]), "You found every angry face!"),
            Game("Blowing bubbles helps us feel calm. Pop six bubbles!", .pop(["🫧"], count: 6, bubbles: true), "Nice and calm!"),
            Game("The window is foggy. Rub it clean to see the calm kitten.", .wipe(picture: "angry-breath", .fog), "The kitten is taking a big, slow breath."),
            Game("Turn over the cards. Can you find two faces that are the same?", .memory(["angry", "happy", "sad"]), "Every face has a match!"),
            Game("A walk outside helps too. Hop the kitten over the stones to the tree!", .hop("cat", on: "🪨", to: "🌳"), "What a good walk! The kitten feels better."),
        ],
        // Scared
        "feel-scared": [
            Game("Boom goes the thunder! How does the mouse feel?", .feel([
                FeelRound(picture: "scared-storm", who: "mouse", feeling: "scared", others: ["happy", "proud"]),
                FeelRound(picture: "surprised-box", who: "elephant", feeling: "surprised", others: ["sad", "sleepy"], ask: "Pop! A teddy jumped out. How does the elephant feel?")]), "You helped Pip understand!"),
            Game("It's dark! Move the light to see who is there. They are all friends.", .light(["mouse", "owl", "cat"]), "The dark is not so scary now!"),
            Game("The bear is scared. Press and hold the teddy to help the bear feel safe.", .hold(from: "scared", to: "happy", button: "🧸"), "The bear feels safe and happy now!"),
            Game("The mouse wants to go home. Slide the mouse along the path!", .path(traveler: "mouse", goal: "scared-hug", bends: 3, color: 0x8E5BC8), "Home at last! The mouse feels safe."),
            Game("Three bears are scared. Which one is not scared?", .odd([("scared", "happy"), ("scared", "sleepy"), ("scared", "proud")]), "You know the scared face!"),
            Game("The mouse picture is in pieces! Can you fix it?", .puzzle(picture: "scared-hug"), "The mouse is safe in a big hug!"),
            Game("A soft song helps when we feel scared. Tap the bell when it lights up.", .music(.sleepingBrother, drum: "🔔"), "What a soft, gentle song!"),
            Game("The mouse is hiding under the bed. Peek! Tap the mouse when it pops up.", .peek("mouse", from: "🛏️"), "Hello, brave little mouse!"),
        ],
        // Surprised
        "feel-surprised": [
            Game("Pop! A teddy jumped out of the box. How does the elephant feel?", .feel([
                FeelRound(picture: "surprised-box", who: "elephant", feeling: "surprised", others: ["angry", "sleepy"]),
                FeelRound(picture: "scared-storm", who: "mouse", feeling: "scared", others: ["happy", "proud"], ask: "The thunder is loud! How does the mouse feel?")]), "You really look at faces!"),
            Game("What's inside the present? Tap, tap, tap to open it!", .hatch("🎁", inside: "🧸"), "Surprise! It's a teddy bear!"),
            Game("Boo! The bear pops up behind the present. Tap the bear!", .peek("surprised", from: "🎁"), "What a lot of surprises!"),
            Game("Knock, knock! Who is behind door number two?", .doors(["rabbit", "frog", "duck", "cat"], order: [2, 4, 1]), "So many surprises!"),
            Game("Presents are falling from the sky! Slide the basket to catch them.", .catch("🎁", with: "🧺"), "A basket full of surprises!"),
            Game("Somebody is hiding for a surprise party! Which present is the penguin behind?", .hide("penguin", behind: "🎁"), "Surprise! There you are, penguin!"),
            Game("Tap the top and the bottom to make a surprised bear.", .mix(["surprised", "sad", "happy"], target: "surprised"), "Oh! What a surprised face!"),
            Game("Turn the cards over and find the faces that match. Who will it be?", .memory(["surprised", "sleepy", "proud"]), "Surprise! You matched them all!"),
        ],
        // Sleepy
        "feel-sleepy": [
            Game("Yawn! The moon is up. How does the panda feel?", .feel([
                FeelRound(picture: "sleepy-yawn", who: "panda", feeling: "sleepy", others: ["angry", "surprised"]),
                FeelRound(picture: "proud-tower", who: "lion", feeling: "proud", others: ["sad", "scared"], ask: "Look at that tall tower! How does the lion feel?")]), "Good looking! Now we can rest."),
            Game("Everybody is sleepy. Move the light and say good night.", .light(["panda", "koala", "owl"]), "Good night, sleepy friends!"),
            Game("Stars are falling at bedtime! Slide the basket to catch them.", .catch("⭐️", with: "🧺"), "Good night, little stars!"),
            Game("Play a sleepy song. Tap the moon each time it lights up.", .music(.littleLamb, drum: "🌙"), "Shh! That was a lovely sleepy song."),
            Game("Let's stretch before bed. Reach up high with the sleepy bear!", .move("sleepy", .stretch), "Ahh! What a good stretch."),
            Game("The bedtime picture is in pieces! Can you fix it?", .puzzle(picture: "sleepy-bed"), "Shh! The panda is fast asleep."),
            Game("It's bedtime! Moon, star, moon, star. What comes next?", .pattern([(["🌙", "⭐️", "🌙", "⭐️"], "🌙"), (["🛏️", "🧸", "🛏️", "🧸"], "🛏️"), (["🌙", "🌙", "⭐️", "🌙", "🌙"], "⭐️")]), "You made bedtime patterns!"),
            Game("Can't sleep? Let's count sheep! Touch each one.", .count("sheep", 4), "Four sleepy sheep!"),
        ],
        // Shy
        "feel-shy": [
            Game("Somebody new is here. How does the turtle feel?", .feel([
                FeelRound(picture: "shy-tree", who: "turtle", feeling: "shy", others: ["angry", "surprised"]),
                FeelRound(picture: "angry-blocks", who: "kitten", feeling: "angry", others: ["happy", "sleepy"], ask: "Oh no, the blocks fell down! How does the kitten feel?")]), "You are kind to your friends!"),
            Game("The shy turtle is hiding behind a tree. Which one?", .hide("turtle", behind: "🌳"), "There you are, turtle! Hello!"),
            Game("The bear feels shy. Press and hold to wave a long hello.", .hold(from: "shy", to: "happy", button: "👋"), "The bear made a new friend!"),
            Game("Help the shy turtle walk over to the frog. Slow is just fine.", .path(traveler: "turtle", goal: "frog", bends: 2, color: 0x3FA34D), "Hello, frog! Now they are friends."),
            Game("Can you find all four shy faces?", .findAll("shy", among: ["angry", "proud", "sad", "happy"]), "Peek! You found every shy face!"),
            Game("Who is waving? Rub the picture clean to see.", .wipe(picture: "shy-wave", .fog), "The turtle is waving to a new friend!"),
            Game("The shy bear peeks out of the flowers. Tap the bear when it pops up!", .peek("shy", from: "🌷"), "Peekaboo! The bear isn't so shy now."),
            Game("Put stickers on the two new friends!", .sticker(picture: "shy-wave", ["💛", "🌸", "⭐️", "🌈", "🦋"]), "What good friends!"),
        ],
        // Proud
        "feel-proud": [
            Game("Wow, what a tall tower! How does the lion feel?", .feel([
                FeelRound(picture: "proud-tower", who: "lion", feeling: "proud", others: ["sad", "scared"]),
                FeelRound(picture: "shy-tree", who: "turtle", feeling: "shy", others: ["angry", "surprised"], ask: "Peek! Somebody is behind the tree. How does the turtle feel?")]), "You know so many feelings!"),
            Game("Paint the lion any way you like. Then you can feel proud!", .paint("lion"), "You did it! What a lovely lion."),
            Game("Slide all the way around the gold star!", .trace(.star, traveler: "⭐️", color: 0xE8A800), "You did it! A star for you."),
            Game("Join the dots in order. What will you make?", .dots(.star, reveals: "🌟"), "You made a star, all by yourself!"),
            Game("Medals for everybody! Slide the basket to catch them.", .catch("🏅", with: "🧺"), "Five shiny medals! Well done."),
            Game("Little, middle, big! Put the proud bears in order.", .order("proud"), "Three proud bears in a row!"),
            Game("Which face goes with which thing? Join them up!", .match([("proud", "🏅"), ("sleepy", "🛏️"), ("happy", "🎈")]), "Every feeling found its place!"),
            Game("Put stars on the lion's painting!", .sticker(picture: "proud-drawing", ["⭐️", "🌟", "🏅", "💛", "🎉"]), "That painting makes the lion so proud!"),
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
            if Picture.letter(n) != nil { return }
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
            #if STORE
            if Library.extras[l.id]!.video?.youtubeID != nil { bad.append("\(l.animal) has a video") }
            #else
            if let v = Library.extras[l.id]!.video {
                if let a = v.start, let b = v.end, !(20...Video.longest).contains(b - a) { bad.append("\(l.animal) video clip is \(b - a) seconds") }
            } else { bad.append("\(l.animal) has no video") }
            #endif
            // Every animal makes a sound when she taps it on the play page.
            let tapSound = Library.extras[l.id]!.playSound ?? l.step("learn")?.soundEffect
            if Subject.of(l.id) == .animals { if let t = tapSound { sound(t) } else { bad.append("\(l.animal) has no tap sound") } }
        }
        for s in Story.all {
            for p in s.pages.indices where Picture.load(s.picture(p)) == nil { bad.append("no picture: \(s.picture(p))") }
            if !s.pages.indices.contains(s.cover) { bad.append("\(s.title) has no cover") }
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
            case .feel(let r): r.forEach { photo($0.picture); thing($0.feeling); $0.others.forEach(thing) }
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
        let every = Set(Library.lessons.flatMap(\.spokenLines) + Story.all.flatMap(\.spokenLines) + [Voice.hello]).sorted()
        // ios/voice/make.py reads these.
        try? JSONEncoder().encode(every).write(to: URL.documentsDirectory.appending(path: "lines.json"))
        let silent = every.filter { Voice.pip($0) == nil }
        if !silent.isEmpty { bad.append("\(silent.count) lines have no voice, like: \(silent[0])") }
        print("CHECK lessons \(Library.lessons.count), games \(all.count), stories \(Story.all.count), kinds \(Set(all.map(\.1.kind.name)).count), spoken lines \(lines)")
        print("CHECK after three visits each lesson has shown \(seen.values.map(\.count).sorted()) of 8; kinds repeated from the lesson before: \(repeats) of \(Library.order.count * 9)")
        print("CHECK problems: \(bad.isEmpty ? "none" : bad.joined(separator: "; "))")
    }
    #endif
}
