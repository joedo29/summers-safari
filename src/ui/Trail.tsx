import { useEffect, useRef } from 'react'
import { Picture } from '../art/Picture'
import type { Day } from '../lib/dates'
import { coverOf, LESSONS, type Lesson } from '../lib/lessons'
import { nextLesson, unlocked } from '../lib/progress'
import type { Screen } from './App'
import { useProgress } from './hooks'
import { CheckIcon, HomeIcon, PlayIcon } from './icons'

const weekOf = (l: Lesson) => Math.ceil(l.day / 7)

export function Trail({ go, day }: { go: (s: Screen) => void; day: Day }) {
  const p = useProgress()
  const open = unlocked(p, LESSONS, day).length
  const next = nextLesson(p, LESSONS, day)
  const shown = p.settings.showAll ? LESSONS : LESSONS.slice(0, open)
  const weeks = [...new Set(shown.map(weekOf))].map(w => [w, shown.filter(l => weekOf(l) === w)] as const)

  // Start at today's lesson, so a long trail never needs searching.
  const here = useRef<HTMLButtonElement>(null)
  useEffect(() => {
    const frame = requestAnimationFrame(() => here.current?.scrollIntoView({ block: 'center' }))
    return () => cancelAnimationFrame(frame)
  }, [])
  const current = next ?? LESSONS[open - 1]

  return (
    <main className="page trail">
      <header className="bar trail-bar"><button className="round" aria-label="Home" onClick={() => go({ name: 'home' })}><HomeIcon /></button></header>
      <h1 className="sr-only">Safari trail</h1>
      {weeks.map(([week, lessons]) => (
        <section key={week} className="week">
          <h2>Week {week}: {lessons[0].theme}</h2>
          <ol className="trail-list">
            {lessons.map(l => {
              const done = !!p.completed[l.id]
              const ahead = l.day > open
              const name = l.newItem?.label ?? 'Safari Day'
              return (
                <li key={l.id}>
                  <button ref={l === current ? here : undefined} className={`stop ${l === next ? 'stop-next' : ''} ${ahead ? 'stop-ahead' : ''}`}
                    aria-label={`Day ${l.day}: ${name}${done ? ', finished' : ahead ? ', coming later, try it now' : ''}`} onClick={() => go({ name: 'lesson', id: l.id })}>
                    <Picture id={coverOf(l)} />
                    {ahead ? <span className="badge badge-ahead">{l.day}</span> : <span className={`badge ${done ? 'badge-done' : ''}`}>{done ? <CheckIcon /> : <PlayIcon />}</span>}
                  </button>
                  <p className="stop-name" aria-hidden="true">{l.day}. {name}</p>
                </li>
              )
            })}
          </ol>
        </section>
      ))}
    </main>
  )
}
