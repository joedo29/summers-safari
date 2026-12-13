import { Picture } from '../art/Picture'
import type { Day } from '../lib/dates'
import { coverOf, LESSONS } from '../lib/lessons'
import { nextLesson, unlocked } from '../lib/progress'
import type { Screen } from './App'
import { useProgress } from './hooks'
import { CheckIcon, HomeIcon, PlayIcon } from './icons'

export function Trail({ go, day }: { go: (s: Screen) => void; day: Day }) {
  const p = useProgress()
  const open = unlocked(p, LESSONS, day)
  const next = nextLesson(p, LESSONS, day)
  const hidden = LESSONS.slice(open.length, open.length + 2)
  return (
    <main className="page trail">
      <header className="bar"><button className="round" aria-label="Home" onClick={() => go({ name: 'home' })}><HomeIcon /></button></header>
      <h1 className="sr-only">Safari trail</h1>
      <ol className="trail-list">
        {open.map(l => {
          const done = !!p.completed[l.id]
          const name = l.newItem?.label ?? 'Safari Day'
          return (
            <li key={l.id}>
              <button className={`stop ${l === next ? 'stop-next' : ''}`} aria-label={`Day ${l.day}: ${name}${done ? ', finished' : ''}`} onClick={() => go({ name: 'lesson', id: l.id })}>
                <Picture id={coverOf(l)} />
                <span className={`badge ${done ? 'badge-done' : ''}`}>{done ? <CheckIcon /> : <PlayIcon />}</span>
              </button>
            </li>
          )
        })}
        {hidden.map(l => <li key={l.id}><div className="stop stop-hidden" role="img" aria-label={`Day ${l.day}, opens later`}><Picture id="green-leaf" /></div></li>)}
      </ol>
    </main>
  )
}
