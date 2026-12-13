# Summer's Safari: Phase 2 Curriculum

*Built on [RESEARCH.md](RESEARCH.md). Covers age band 2-3 in full, plus a scope plan for the older bands.*

## What exists now

| Part | Status |
|---|---|
| Ages 2-3, days 1-30 | Written in full: [lessons-001-030.json](curriculum/age-2-3/lessons-001-030.json) |
| Ages 2-3, days 31-365 | Outlines: [outlines-031-365.json](curriculum/age-2-3/outlines-031-365.json) |
| Lesson format | [lesson.schema.json](curriculum/lesson.schema.json) |
| Rule checker | `node scripts/validate-curriculum.mjs` |
| Ages 3-8 | Scope only ([below](#older-age-bands)). Their daily outlines are not written yet |

## Essentials first

| Days | Block | What happens |
|---|---|---|
| 1-126 | **Essentials** | All 108 essential items are introduced, six a week |
| 127-150 | **Bridge** | New animals reuse the essentials in combinations ("big and red"). The last essential gets its 21-day review on day 146. Day 150 is a Safari Party |
| 151-365 | **Explorer** | New habitats, numbers to five, patterns, opposites and first letter sounds |

**Timing:** all 150 days take about five months if no days are missed, so start at least that long before a third birthday to finish before the child moves up an age band. Days that are missed simply push the finish later.

**What counts as essential** (guided by the CDC 30-month and 3-year milestones, with my judgment filling the gaps):

- **Animals:** 36, two a week
- **Body:** mouth, nose, feet, eyes, ears, teeth, hands, tail, legs, arms, neck, tummy, hair, wings, head
- **Numbers and amounts:** one, two, three, counting to three, more, all gone
- **Size and speed:** big, small, long, tall, fast, slow
- **Place:** in, out, on, under, up, down, where
- **Colors:** yellow, red, orange, green, blue, brown, purple, black
- **Shapes and sorting:** circle, triangle, square, same, different, match, soft, wet
- **Feelings:** happy, sad, mad, scared, calm breath
- **Actions:** walk, jump, eat, swim, hug, hide, sleep, run, fly, climb
- **Social and language:** gentle hands, my turn/your turn, help, my name, first/then, baby, night

## The week

| Day | Focus |
|---|---|
| 1 | Meet the lead animal |
| 2 | A word or body part |
| 3 | Early math |
| 4 | Meet a friend animal |
| 5 | Color, shape, sorting or sounds |
| 6 | Movement or feelings |
| 7 | **Safari Day:** nothing new, just old friends |

## The lesson

| Step | What happens | Music |
|---|---|---|
| Hook | Pip, a cartoon shark in a safari hat, notices something | Off |
| Learn | Three short lines with realistic pictures. Then it waits for the parent | Off, matched animal sounds only |
| Interact | Two questions, answered by choosing, tapping or dragging. Then it waits for the parent again | Off |
| Review | Up to four picture questions from earlier days | Off |
| Celebrate | Specific praise. A sticker appears on days she meets an animal | On, brief |
| Do it together | The parent card, away from the screen | None |

- **Length:** about **2-3 minutes on screen** by my estimate, plus a 5-minute activity. This is shorter than the 4-6 minutes we planned. I suggest keeping it and timing real sessions before adding anything.
- **Repetition:** in all 26 full lessons that teach something new, she hears the new word at least five times.
- **Choices:** the app shuffles picture positions. The right answer is always spoken, and nobody says "wrong".
- **Drag** can always be done by tapping instead.
- **Pip** is an original character. Pip is a shark who rides in a water tub on wheels, so Pip can visit every habitat. Pip greets and cheers, but facts come with real-looking animals, including the real shark in week 6.

## Review schedule

Each new item returns **1, 3, 7 and 21 days** later. Safari Days also revisit that week's items. Items introduced near day 365 carry their remaining reviews into the next band. `reviewOf` holds the default plan, and the Phase 3 scheduler will adjust it when days are missed.

## Sample: day 1, Lion

> **Pip:** "Hello! I'm Pip the shark. Shh... I hear a big sound. Who is it?"
>
> "It's a lion! This is a lion." · "The lion says ROAR!" · "The lion lives with a family. Hello, lion family!"
>
> **Parent card:** Say: "Can you roar like a lion?" Then roar together.
>
> **Question:** "Can you find the lion?" *(lion, ball)*
> If lion: "You found the lion!" If ball: "That's a ball. Here's the lion!"
>
> **Question:** "Where is the lion now?" *(resting lion, cup)*
>
> **Parent card:** Ask: "What does the lion say?" Wait for her answer, any sound counts.
>
> **Celebrate:** "You met the lion!" *(lion sticker)*
>
> **Do it together:** Crawl around the room like lions. Stop and roar, then roar very softly.

## Safety for parent activities

These apply to every card, and the app should show them once at setup:

- **Choking:** for children under 3, use items too big to fit through a toilet-paper tube. Cut food small, cook hard vegetables soft, and have her sit to eat.
- **Water:** stay within arm's reach, and empty bowls and tubs right after.
- **Scarves and tails:** tuck them loosely at the waist, never around the neck, and put them away afterward.
- **Climbing and jumping:** use low, non-slip surfaces and stay beside her.
- **Food and eggs:** skip anything she is allergic to, and wash hands after raw egg or soil.

## The 52 weeks, ages 2-3

Each lead and friend animal earns a sticker, so the album holds **104 animals**. Day 365 is an album celebration.

| Week | Days | Theme | Meet | Word | Math | Friend | Look and sort | Move and feel |
|---|---|---|---|---|---|---|---|---|
| 1 | 1-7 | Lions | Lion | mouth | one | Duck | yellow | happy |
| 2 | 8-14 | Elephants | Elephant | nose | big | Ladybug | red | gentle hands |
| 3 | 15-21 | Penguins | Penguin | feet | two | Fish | orange | walk |
| 4 | 22-28 | Frogs | Frog | eyes | small | Turtle | green | jump |
| 5 | 29-35 | Pigs | Pig | ears | more | Cow | circle | eat |
| 6 | 36-42 | Sharks | Shark | teeth | three | Whale | blue | swim |
| 7 | 43-49 | Gorillas | Gorilla | hands | same | Parrot | different | hug |
| 8 | 50-56 | Dinosaurs | Dinosaur | tail | long | Chicken | triangle | mad |
| 9 | 57-63 | Rabbits | Rabbit | legs | in | Mouse | brown | scared |
| 10 | 64-70 | Octopuses | Octopus | arms | under | Crab | purple | hide |
| 11 | 71-77 | Giraffes | Giraffe | neck | tall | Zebra | black | up |
| 12 | 78-84 | Bears | Bear | tummy | one, two, three | Bee | soft | sleep |
| 13 | 85-91 | Horses | Horse | hair | fast | Snail | slow | run |
| 14 | 92-98 | Owls | Owl | wings | on | Bat | night | fly |
| 15 | 99-105 | Kangaroos | Kangaroo | baby | out | Koala | climb | sad |
| 16 | 106-112 | Butterflies | Butterfly | head | down | Spider | match | calm breath |
| 17 | 113-119 | Dolphins | Dolphin | my name | all gone | Seal | wet | my turn, your turn |
| 18 | 120-126 | Sheep and Goats | Sheep | first, then | where? | Goat | square | help |
| 19 | 127-133 | Big Cats | Tiger | stripes | one big, two small | Cheetah | big and red | pretend |
| 20 | 134-140 | Rivers | Flamingo | beak | three blue things | Crocodile | pink | stop and go |
| 21 | 141-147 | Forest Families | Wolf | family | more or one | Deer | sort by color | who? |
| 22 | 148-154 | Safari Party | Peacock | dance | **Safari Party (day 150)** | Pelican | big circle, small circle | surprised |
| 23 | 155-161 | Deserts | Camel | bumpy | four | Lizard | rough | thirsty |
| 24 | 162-168 | Snow and Ice | Polar bear | paws | count to four | Walrus | white | cold |
| 25 | 169-175 | Woodlands | Moose | antlers | heavy | Squirrel | oval | carry |
| 26 | 176-182 | Pandas | Panda | crunchy | bigger | Red panda | pattern | roll |
| 27 | 183-189 | Night Explorers | Raccoon | face | five | Skunk | smelly | wash |
| 28 | 190-196 | Grasslands | Rhino | horn | count to five | Meerkat | near and far | brave |
| 29 | 197-203 | Gentle Dinosaurs | Stegosaurus | leaf | small, medium, big | Pteranodon | footprint | loud |
| 30 | 204-210 | Mighty Dinosaurs | T. rex | sharp | short | Triceratops | zigzag | quiet |
| 31 | 211-217 | Floating Friends | Jellyfish | wiggle | many | Seahorse | star | float |
| 32 | 218-224 | Open Ocean | Orca | fin | how many? | Sea otter | smooth | hold hands |
| 33 | 225-231 | Up High | Eagle | claws | high and low | Hummingbird | rainbow | excited |
| 34 | 232-238 | Tree Birds | Woodpecker | knock | tap, tap, stop | Toucan | rectangle | wait |
| 35 | 239-245 | Pond Birds | Goose | feather | last | Swan | light | follow |
| 36 | 246-252 | Tiny Helpers | Ant | tiny | one more | Grasshopper | curvy | together |
| 37 | 253-259 | Pond Bugs | Dragonfly | see-through | two and two | Firefly | dark | catch |
| 38 | 260-266 | Underground | Earthworm | dirt | longer | Mole | squishy | dig |
| 39 | 267-273 | Cats at Home | Cat | whiskers | behind | Hamster | meow, woof, meow | play with me |
| 40 | 274-280 | Dogs at Home | Dog | tongue | next to | Goldfish | sort by shape | proud |
| 41 | 281-287 | On the Farm | Donkey | hoof | full and empty | Llama | circle, square, circle | frustrated |
| 42 | 288-294 | Mud Lovers | Hippo | open and closed | none | Heron | mix colors | rest |
| 43 | 295-301 | Rainforest | Sloth | hang | five slow steps | Armadillo | round and flat | stretch |
| 44 | 302-308 | Color Changers | Chameleon | change | in front | Iguana | light green, dark green | look around |
| 45 | 309-315 | Slither and Climb | Snake | skin | how long? | Gecko | sss sound | crawl |
| 46 | 316-322 | Night Forest | Fox | home | one for each | Hedgehog | hhh sound | goodnight |
| 47 | 323-329 | Monkeys and Lemurs | Monkey | grab | two each | Lemur | mmm sound | silly |
| 48 | 330-336 | Builders | Beaver | build | taller | Porcupine | buh sound | try again |
| 49 | 337-343 | Surprising Animals | Platypus | bill | find four | Echidna | puh sound | why? |
| 50 | 344-350 | Big Birds | Ostrich | egg | five eggs | Emu | cat, hat | story |
| 51 | 351-357 | Mountains | Snow leopard | warm | put in order | Yak | my letter | thank you |
| 52 | 358-364 | Safari Parade | Bison | friends | parade of five | Prairie dog | favorite color | remember |

## Older age bands

The same weekly themes and lesson steps carry forward, with deeper skills. This is a scope plan, based on the milestones in RESEARCH.md.

| Band | Words and literacy | Math | Look, sort, science | Feelings and movement | Lesson length (my judgment) |
|---|---|---|---|---|---|
| 3-4 | Who/what/where/why, action words, rhyme play, letters in own name | Count objects to 5, then 10; ABAB patterns | Name colors and shapes, sort by one feature, predict with help | Name happy/sad/mad, pretend roles, catch, draw | 5-6 min |
| 4-5 | Retell a story, rhymes, letter names, first sounds | Count to 20, compare groups, add and take away within 5 | Sort by several features, habitats, what animals eat | Subtler feelings, taking turns, hop | 6-8 min |
| 5-6 | Letter sounds, blending short words | Count to 100, add and subtract within 10 | Simple experiments, life cycles | Coping strategies, balance, pencil control | 8-10 min |
| 6-8 (two years) | Read short animal texts, spelling patterns | Within 20, then 100; place value, time | Food chains, adaptation, recording observations | Friendship problems, teamwork | 10 min |

## Before this goes to other families

- Parent cards say "she" and "her" for now. Phase 4 should make that wording neutral or use the child's name.
- I wrote the animal facts from general knowledge, not from cited sources. Someone should check them before wider release.
- An early-childhood educator should review the lessons.
