# Summer's Safari for iPhone

The native version, in Swift and SwiftUI. It reads its lessons, photos and sounds straight from the web app's folders (`../curriculum`, `../public`), so there is one copy of each.

Fourteen lessons: Lion, Duck, Elephant, Penguin, Frog, Turtle, Pig, Cow, Shark, Whale, Gorilla, Parrot, Dinosaur and Wolf. The Wolf lesson is in `more-lessons.json` because `lessons.json` has to stay in day order. `Art/` holds the dinosaur drawings, made from `../src/art/drawings.tsx`. `Cute/` holds baby animals, used in place of the web app's photo with the same name. `Cutouts/` holds animals with the background removed, for the games.

## The games

There are 112 games, eight for each lesson, made from 32 kinds of play (hide and seek, matching shadows, hatching an egg, coloring and so on). Each visit to a lesson plays three. The app picks the ones she has played least there, and avoids kinds that came up in the last few lessons, so it takes three visits to see all eight.

## Use your own voice

Tap **Grown-ups** on the home screen. Pip looks for a voice in this order:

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

1. In `SummersSafari/Lessons.swift`, add the lesson's id to `order` and describe it in `extras`: scene, color, tap line, harder picture choices and video.
2. In `GameList.swift`, give it eight games of different kinds. The kinds are listed in `Games.swift`. Launch with `-check YES` to look for missing pictures and repeats.
3. Any picture that is not a file in `../public/photos` or `Art` needs a drawing in `Picture.swift`.

Use only videos from a show's official channel that allow embedding.

## Test

Debug builds can open any page directly with the launch arguments `-lesson 0 -page 3`, or one game with `-lesson 0 -game 5`.

`PlayTests` plays one game of every kind to the end with real taps and drags, and goes through one whole lesson. The positions are measured for an iPhone 17e simulator. In Xcode, choose that simulator and press Command-U. It takes about 15 minutes.

## Before the App Store

- Get written permission for the Sesame Street and Ms. Rachel videos, or replace them. The app streams them from YouTube and holds no copies, which is fine at home but not a license.
- Check YouTube's embedding terms and Apple's Kids Category rules on third-party content.
