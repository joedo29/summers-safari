import { Picture } from '../art/Picture'
import { Pip } from '../art/Pip'
import { playMusic, refreshVolume } from '../lib/audio'
import type { Day } from '../lib/dates'
import { coverOf, LESSONS } from '../lib/lessons'
import { finishedToday, nextLesson, update } from '../lib/progress'
import type { Screen } from './App'
import { useProgress, useVoice } from './hooks'
import { CheckIcon, MusicIcon, ParentIcon, PawIcon, PlayIcon, TrailIcon } from './icons'

export function Home({ go, day }: { go: (s: Screen) => void; day: Day }) {
  const p = useProgress()
  const { speak } = useVoice()
  const next = nextLesson(p, LESSONS, day)
  // After today's lesson the big button rests, even if older lessons are waiting on the trail.
  const done = finishedToday(p, day) || !next
  const greet = async () => {
    const ok = await speak({ from: 'app', text: done ? 'We did it! See you next time.' : "Hello, friend! Let's go on safari." })
    if (ok) playMusic('menu')
  }
  return (
    <main className="home">
      <h1 className="sr-only">Summer's Safari</h1>
      <Scenery />
      <header className="bar">
        <button className="round quiet" aria-label={p.settings.musicOn ? 'Turn music off' : 'Turn music on'}
          onClick={() => { update(q => ({ ...q, settings: { ...q.settings, musicOn: !q.settings.musicOn } })); refreshVolume() }}>
          <MusicIcon off={!p.settings.musicOn} />
        </button>
        <button className="round quiet" aria-label="For parents" onClick={() => go({ name: 'gate' })}><ParentIcon /></button>
      </header>
      <button className="pip-button" aria-label="Pip says hello" onClick={greet}><Pip mood={done ? 'cheer' : 'happy'} /></button>
      {done
        ? <div className="today today-done" role="img" aria-label="Today's lesson is finished"><CheckIcon /></div>
        : <button className="today" aria-label="Start today's lesson" onClick={() => go({ name: 'lesson', id: next.id })}>
            <Picture id={coverOf(next)} /><span className="today-play"><PlayIcon /></span>
          </button>}
      <nav className="home-nav">
        <button className="tile trail-tile" aria-label="Safari trail" onClick={() => go({ name: 'trail' })}><TrailIcon /></button>
        <button className="tile album-tile" aria-label="Sticker book" onClick={() => go({ name: 'album' })}><PawIcon /></button>
      </nav>
    </main>
  )
}

const Scenery = () => (
  <svg className="scenery" viewBox="0 0 375 700" preserveAspectRatio="xMidYMax slice" aria-hidden="true">
    <circle cx="78" cy="150" r="40" fill="#ffd45e" />
    <path d="M0 300c70-50 130-46 190-10s120 20 185-24v434H0z" fill="#a9dca0" />
    <path d="M0 400c90-46 170-20 230 4s100 10 145-14v310H0z" fill="#6fc07a" />
    <path d="M0 520c60-20 120 8 190 6s120-30 185-8v182H0z" fill="#ffe3a0" />
    <g fill="#2c7f4c"><path d="M30 350c-4-40-2-66 4-90h6c-3 26-2 54 2 90z" /><ellipse cx="37" cy="256" rx="42" ry="13" /><ellipse cx="50" cy="240" rx="28" ry="10" /></g>
  </svg>
)
