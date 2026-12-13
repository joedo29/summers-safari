# Summer's Safari

Short daily animal lessons for toddlers, made to be played together with a grown-up. It runs in the browser, installs to the home screen and works offline. There are no accounts, ads, links out or tracking. Everything is stored on the device.

- [RESEARCH.md](RESEARCH.md): the evidence behind the design rules
- [CURRICULUM.md](CURRICULUM.md): the teaching plan
- [ASSETS.md](ASSETS.md): the license of every picture and sound

## Setup

You need Node 22 or newer.

```bash
npm install
npm run dev
```

| Command | What it does |
|---|---|
| `npm run dev` | Runs the app locally while you edit |
| `npm test` | Tests the review schedule, age groups, daily flow and time limit, and checks every lesson has its pictures |
| `npm run check:lessons` | Checks the lesson files against the curriculum rules |
| `npm run build` | Checks types and builds the app into `dist/` |
| `npm run preview` | Serves the built app, including offline support |

## Deploy

Live at <https://summers-safari.vercel.app>. Every push to `main` deploys there.

The app is a folder of static files, so free hosting is enough. Installing and offline use need HTTPS, which both hosts below provide.

**Vercel:** import the repository and accept the detected Vite settings. Or run `npx vercel --prod` in this folder.

**Cloudflare Pages:** connect the repository with build command `npm run build` and output folder `dist`.

To install on a phone, open the site, then choose Share > Add to Home Screen (iPhone) or Install app (Android). Open it once with a connection so everything is saved for offline use. Progress belongs to one browser on one device. On an iPhone, the home screen app and Safari keep separate progress, so install first and then start.

## How to add a lesson

Lessons are data, so most need no code.

1. **Write the lesson.** Copy an existing lesson in `curriculum/age-2-3/lessons.json` and change it. The outline for each coming day is in `outlines.json`. The fields are described in `curriculum/lesson.schema.json`. Each line in `learn.narration` needs one entry in `learn.media`.
2. **Add its pictures.** Every picture id needs one of these:
   - a photo: save a square 560 px WebP in `public/photos/`, then add its id to `src/art/pictures.ts`
   - a drawing: add an SVG to `DRAWINGS` in `src/art/drawings.tsx`
3. **Add its sound, if it has one.** Save `public/sounds/<id>.mp3` and set `soundEffect` to that id.
4. **Log the license.** Add each new file to `ASSETS.md`. Use only CC0 or public-domain files, or original work.
5. **Check it.** Run `npm run check:lessons` and `npm test`.

The two files must always add up to 365 days in order. When you write day 61, add it to the lessons file with `"status": "full"` and delete its outline from the other file.

A `tap` question points at parts of a scene. To make a new part tappable, add its position to `CHILD_PARTS` in `drawings.tsx`.

## How it works

| Where | What |
|---|---|
| `src/lib/scheduler.ts` | Review after 1, 3, 7 and 21 days, and daily unlocking |
| `src/lib/ageBand.ts` | Age group from a birthday |
| `src/lib/progress.ts` | Saved progress, next lesson, reviews, time limit |
| `src/lib/speech.ts`, `recordings.ts` | Narration: a parent's recording first, then the device voice |
| `src/lib/audio.ts` | Generated music and animal sounds |
| `src/ui/Player.tsx` | The lesson itself |

The trail shows every written lesson. Playing one before its day is a try-out that saves nothing. Parents can hide future lessons, or preview any lesson, in the parent area.

Two rules to keep when changing things: music never plays during a lesson, and the app never tells a child she is wrong.
