import { toDay, type Day } from './dates'
import { dueItems, learned, MAX_REVIEWS, reviewed, unlockedCount, type Reviews } from './scheduler'
import type { Lesson } from './lessons'

export interface Settings {
  capMinutes: number
  musicOn: boolean
  musicVolume: number
  voiceVolume: number
  captions: boolean
  /** Show lessons on the trail before their day arrives. */
  showAll: boolean
}
export interface Progress {
  version: 1
  startedOn: Day | null
  child: { name: string; birthdate: Day | '' }
  /** Lesson id to the day it was first finished. */
  completed: Record<string, Day>
  reviews: Reviews
  usage: { day: Day; seconds: number; bonusMinutes: number }
  resume: { lessonId: string; step: number } | null
  settings: Settings
}

export const newProgress = (): Progress => ({
  version: 1, startedOn: null, child: { name: '', birthdate: '' }, completed: {}, reviews: {},
  usage: { day: '', seconds: 0, bonusMinutes: 0 }, resume: null,
  settings: { capMinutes: 15, musicOn: true, musicVolume: 0.5, voiceVolume: 1, captions: true, showAll: true },
})

export const usageToday = (p: Progress, today: Day) => p.usage.day === today ? p.usage : { day: today, seconds: 0, bonusMinutes: 0 }
export const capReached = (p: Progress, today: Day) => {
  const u = usageToday(p, today)
  return u.seconds >= (p.settings.capMinutes + u.bonusMinutes) * 60
}

export const unlocked = (p: Progress, lessons: Lesson[], today: Day) =>
  lessons.slice(0, p.startedOn ? unlockedCount(p.startedOn, today, lessons.length) : 1)

/** A lesson played before its day is a try-out: nothing is saved, and it still arrives on its day. */
export const isAhead = (p: Progress, lesson: Lesson, lessons: Lesson[], today: Day) => !p.completed[lesson.id] && !unlocked(p, lessons, today).includes(lesson)

export const finishedToday = (p: Progress, today: Day) => Object.values(p.completed).includes(today)

/** The next lesson to offer: the earliest open one not finished yet. */
export const nextLesson = (p: Progress, lessons: Lesson[], today: Day) =>
  unlocked(p, lessons, today).find(l => !p.completed[l.id]) ?? null

/**
 * Review questions for this lesson. What is really due comes first. Safari Days, which teach
 * nothing new, are topped up with friends from that week.
 */
export function reviewsFor(p: Progress, lesson: Lesson, today: Day): string[] {
  const due = dueItems(p.reviews, today).filter(id => id !== lesson.id)
  if (lesson.newItem) return due
  const extra = lesson.reviewOf.filter(id => p.completed[id] && !due.includes(id))
  return [...due, ...extra].slice(0, MAX_REVIEWS)
}

export function finishLesson(p: Progress, lesson: Lesson, asked: string[], today: Day): Progress {
  const reviews = { ...p.reviews }
  for (const id of asked) {
    const s = reviews[id]
    if (s?.due && s.due <= today) reviews[id] = reviewed(s, today)
  }
  const first = !p.completed[lesson.id]
  if (first && lesson.newItem) reviews[lesson.id] = learned(today)
  return { ...p, reviews, resume: null, completed: first ? { ...p.completed, [lesson.id]: today } : p.completed }
}

// ---- storage ----
const KEY = 'summers-safari'
const listeners = new Set<() => void>()

function load(): Progress {
  const base = newProgress()
  try {
    const saved = JSON.parse(localStorage.getItem(KEY) ?? 'null')
    if (saved?.version === 1) return { ...base, ...saved, settings: { ...base.settings, ...saved.settings }, child: { ...base.child, ...saved.child } }
  } catch { /* unreadable or blocked storage: start fresh */ }
  return base
}
let state = typeof localStorage === 'undefined' ? newProgress() : load()

export const getProgress = () => state
export function update(change: (p: Progress) => Progress) {
  state = change(state)
  try { localStorage.setItem(KEY, JSON.stringify(state)) } catch { /* storage full or blocked: keep playing */ }
  listeners.forEach(f => f())
}
export const subscribe = (f: () => void) => { listeners.add(f); return () => { listeners.delete(f) } }
export const today = () => toDay(new Date())
