# Summer's Safari for iPhone

The native version, in Swift and SwiftUI. It reads its lessons, photos and sounds straight from the web app's folders (`../curriculum`, `../public`), so there is one copy of each.

The lessons cover 44 animals, 10 colors, the numbers 1 to 10, 10 shapes, the letters A to Z and 8 feelings. The animals are Lion, Duck, Elephant, Penguin, Frog, Turtle, Pig, Cow, Shark, Whale, Gorilla, Parrot, Dinosaur, Wolf, Dog, Ladybug, Horse, Fish, Cat, Chicken, Owl, Rabbit, Sheep, Mouse, Giraffe, Monkey, Bee, Zebra, Octopus, Bear, Butterfly, Tiger, Goat, Panda, Kangaroo, Crocodile, Dolphin, Hippo, Koala, Snail, Crab, Squirrel, Flamingo and Seal. Wolf, Dog, Cat, Horse, Sheep, Owl and everything from Giraffe on are in `more-lessons.json` because `lessons.json` has to stay in day order. `Art/` holds the dinosaur drawings, made from `../src/art/drawings.tsx`. `Cute/` holds baby animals, used in place of the web app's photo with the same name. `Cutouts/` holds animals with the background removed, for the games.

## The games

The home screen is an adventure map: each place (Savanna, Pond, Farm, Ocean and so on) is a band of color with its animals on one winding trail, in the order she first meets them. Animals she has played have a star, the next one is big with a Play button and the map scrolls to it, and the rest are shadows she can still tap. A new lesson's place comes from its `scene` in `Lessons.swift`.

Along the bottom are six subjects: Animals, Colors, Numbers, Shapes, Letters and Feelings, and then Stories. On a phone the row slides, with half of the next button showing; on an iPad they all fit. Each has its own trail and its own next lesson. A lesson's subject comes from its id: `col-`, `num-`, `shp-`, `let-` and `feel-` lessons are colors, numbers, shapes, letters and feelings, and everything else is an animal. Those lessons use the `playroom` scene and draw their pictures in `Picture.swift` (colors, shapes and numbers by name, and any emoji, like `🦆🦆🦆` for three ducks), so they need no photos.

A picture called `a` is the capital letter A, in lessons and in games. A letter's tracing game follows its `Game.Shape`, whose `lines` are the strokes in writing order. Every word starts with its letter, except that X also uses words that end with it (fox, box). Pip says "Bear starts with B", not "B is for bear", because the voice can read a lone "A" at the start of a sentence as "uh".

Feelings use one little bear with eight faces (`Cartoon/happy.webp` and so on), so only the feeling changes. Then a friend feels the same way, and the last picture shows something that helps. A picture's name starts with its feeling (`sad-icecream`). The celebration shows that last picture, not a crying bear. The `feel` game shows what happened to a friend and asks which face goes with it.

There are eight games for each lesson, made from 33 kinds of play (hide and seek, matching shadows, hatching an egg, coloring and so on). Each visit to a lesson plays three. The app picks the ones she has played least there, and avoids kinds that came up in the last few lessons, so it takes three visits to see all eight.

## Use your own voice

Tap the lock at the top of the home screen (it asks a grown-up sum first). Pip looks for a voice in this order:

1. **Your recording of that line.** Read each line off the screen. Recordings are saved only on that phone, and deleting the app deletes them.
2. **Your Personal Voice.** The iPhone learns your voice (Settings > Accessibility > Personal Voice), and Pip uses it for every line, including lessons added later. Turn on "Allow Apps to Request to Use" there. Apple doesn't let an app do the learning itself. It needs an iPhone 12 or newer and doesn't work in the simulator.
3. **Pip's own voice.** A cheerful little-kid voice, recorded for every line and kept in `PipVoice/`. After changing or adding lines, run `voice/make.py`; it explains how.
4. **The phone's built-in voice**, for a line without a recording.

Changing a line's words means recording it again.

## Put it on an iPhone for free

You need this Mac, a cable, and any Apple Account. No paid membership.

**Once:**

1. Open Xcode > Settings > Accounts, press +, and sign in with your Apple Account.
2. Run `xcodegen generate` in this folder, then `open SummersSafari.xcodeproj`.
3. Click the blue SummersSafari project > the SummersSafari target > Signing & Capabilities. Choose your name (Personal Team) as the Team.
4. So that choice survives the next `xcodegen generate`, make a file here called `Signing.local.xcconfig` containing `DEVELOPMENT_TEAM = YOURTEAMID`. Git ignores it.

**Each phone, once:**

1. Plug it in, unlock it, and tap Trust.
2. On the phone, turn on Settings > Privacy & Security > Developer Mode. It restarts. The switch appears only after the phone has been connected to Xcode.
3. Pick the phone at the top of the Xcode window and press Run (the triangle).
4. If the phone says "Untrusted Developer", go to Settings > General > VPN & Device Management, tap your account, and tap Trust. Then press Run again.

**Every 7 days:** apps installed with a free account stop opening after a week. Connect the phone and press Run again. Progress is kept as long as the app isn't deleted first.

## Add a lesson

1. Lesson words go in `../curriculum/age-2-3/lessons.json` (shared with the web app) or `more-lessons.json` (this app only).
2. In `SummersSafari/Lessons.swift`, add the lesson's id to `order` and describe it in `extras`: scene, color, tap line, harder picture choices and video.
3. In `GameList.swift`, give it eight games of different kinds. The kinds are listed in `Games.swift`.
4. Any picture that is not a file in `../public/photos` or `Art` needs a drawing in `Picture.swift`. Animals that games move around need a cutout in `Cutouts`.
5. Run `./test.sh check`. It lists missing pictures and sounds, repeated games, and lines with no recording in Pip's voice, then record those with `voice/make.py`.
6. Run `./test.sh pictures 45 45` (the new lesson's number, counting from 0) and look at the screenshots in `build/pictures`.

## Every lesson works the same

Animals, colors, numbers, shapes, letters and feelings share one lesson screen and one map. A new feature goes in those shared screens, never in one subject, and gets a check in the `EverySubject` tests.

## The map

Every lesson is in full color, because a toddler takes grey to mean "off" and only taps the colorful ones. The next lesson is the biggest. New ones are bigger than finished ones, and every few seconds one of them on screen hops. Finished ones keep still and have a star.

## Coming home

Finishing a lesson goes back to that lesson on the map, near the top, with the one after it below. The big Play button follows the trail: it's on the next lesson she hasn't done after the one she finished last.

## Going back

The white arrow at the bottom left goes back one step, and that step starts over. Steps she has already done show the green arrow right away, so she can go forward again without repeating them.

## Hearing it again

Tapping Pip's words, or the orange speaker beside them, says them again. In a game it says what to do now, not Pip's last word: the game's instructions, or the current question in games that move on (`kit.ask` in the game's code). The speaker hops every few seconds when it's quiet. At the start of a lesson Pip also says "Tap here to hear me again!" with a hand pointing at it, until someone has tried it or three lessons have shown it.

## The videos

Every lesson ends with a video about its own subject: 43 from Ms. Rachel's channel (@msrachel), 54 from Sesame Street, and 11 from other children's channels where neither has a close match (Pinkfong, Super Simple Songs, Wild Kratts, StoryBots on Netflix Jr., Little Baby Bum, Happy Go English). `./test.sh check` fails if a lesson has none.

Matching the subject comes first. Look at the pictures, not only the title: the animal, color, number, shape or letter should be on screen or sung about for most of the clip. Then prefer Ms. Rachel and Sesame Street. Leave out logos and "subscribe" screens with `start` and `end`.

Ms. Rachel's videos run from 45 minutes to 3 hours, so a lesson plays only the part about its topic: `start` and `end` in `Lessons.swift` are seconds into the video. To find them, open the video on YouTube and use "Show transcript" under its description. No video plays longer than three minutes (`Video.longest`), and YouTube's own controls are hidden because they show the whole video's length and let her slide past the end.

Each lesson's video plays only once (`Watched` in `VideoPage.swift`). It counts as soon as it starts moving, even if she stops it early; one that fails to load doesn't count. After that the lesson leaves the video out. The grown-ups area has a button to bring them all back.

Use only videos from a show's official channel that allow embedding. Many copies of Ms. Rachel's videos are on other channels, and some of her own don't allow embedding. If she edits a video on YouTube, its clips will need new times.

## The stories

The sixth button opens a bookshelf of picture books (`Stories.swift`). On the cover, "Read to me" has Pip read each page, lighting up the sentence; "I'll read it" stays quiet until a sentence or the speaker is tapped. Turn the pages with the arrows. A finished story gets a star, and stories can be read as often as she likes.

To add one: add it to `Story.all`, describe one picture per page in `STORY` in `art-tools/prompts.py`, save the pictures as `Cartoon/story-<id>-<page>.webp`, and record its lines with `voice/make.py`. `./test.sh check` finds a missing picture or line.

The drawing program often adds an arm or a leg. Look at every new picture at full size, one animal at a time, and count: two arms and two legs if it stands up, four legs if it does not. Close-ups and side views come out right most often.

## Test

Debug builds can open any page directly with the launch arguments `-lesson 0 -page 3`, or one game with `-lesson 0 -game 5`.

`test.sh` runs the checks from Terminal, fastest first:

| Command | What it does | Time |
|---|---|---|
| `./test.sh check` | Every lesson's pictures, sounds, Pip's voice, games and shuffling, in both apps | About two minutes |
| `./test.sh pictures 14 23` | A screenshot of every game in lessons 14 to 23, on four simulators at once | About 6 minutes for 10 lessons |
| `./test.sh games` | `PlayTests`: plays one game of every kind with real taps and drags, a whole lesson and the newest lesson, on six simulators at once | About 7 minutes |
| `./test.sh games Tapping/testHatch` | One group (`Drawing`, `Dragging`, `Tapping`, `Choosing`, `Replaying`, `GoingBack`, `ComingHome`, `EverySubject`, `WholeLesson`, `NewestLesson`) or one game | A minute or more |

`SCHEME=HelloPip ./test.sh games Home WholeLesson` plays Hello Pip instead. New lessons only add words and pictures, so `check`, `pictures` for the new lessons and `games NewestLesson` are enough. Run all of `games` after changing how a kind of game works. The test positions are measured for an iPhone 17e simulator. In Xcode, Command-U runs the same tests one at a time, which takes about 15 minutes.

## iPad and Mac

The same app runs on iPhone, iPad and Macs with Apple silicon (as "Designed for iPad"). Screens are designed for a page 844 points tall; `FitScreen.swift` scales that page up on a bigger screen. Use the `page` environment value where a wide or tall page needs a different layout, and never read the real screen size. To play the games on an iPad: `MODEL="iPad Air 11-inch (M4)" WORKERS=4 ./test.sh games`.

## The App Store version

The project makes two apps from the same code:

- **SummersSafari** is the family version, with the YouTube videos. Never submit it: we don't have the channels' permission.
- **HelloPip** ("Hello Pip") is the App Store version. It has no videos, no web view and makes no network requests. Code that differs is inside `#if STORE`.

Both apps take their pictures, sounds and lessons from one list, the `App` template in `project.yml`. Add new files there and they reach both.

### Release an update

Commit and push, then run `./release.sh`. It raises the version of both apps, builds them, and stops if their files don't match, if Hello Pip has a video or a private detail, or if a test fails. Then it uploads both to TestFlight. `./release.sh practice` does everything except the upload, and `./release.sh 2.0` chooses the version. It doesn't play the games on an iPad, so do that yourself after changing a layout.

Family phones get Summer's Safari from TestFlight, where a build lasts 90 days. For Hello Pip, add the new version in App Store Connect, choose the build and submit it.

### The listing

The listing text, screenshots and web pages are in `store/`. To remake the screenshots, put raw 1320 x 2868 screens in `build/shots` (or 2064 x 2752 in `build/shots-ipad`) and run `node store/screenshots.mjs`. Keep the store version free of ads, trackers and links outside the grown-ups area, because Apple's rules for the Kids Category apply to every update.

