import raw from '../../curriculum/age-2-3/lessons.json'

export interface Choice { media: string; correct: boolean }
export interface Question {
  kind: 'tap' | 'drag' | 'choose'
  prompt: string
  choices: Choice[]
  dragTarget?: string
  dragResult?: string
  scene?: string
  correctFeedback: string
  gentleFeedback: string
}
export interface Lesson {
  id: string
  day: number
  theme: string
  animal: string
  strand: string
  newItem: { label: string; essential: boolean; fact?: string; keyword?: string } | null
  estimatedSeconds: number
  steps: [
    { type: 'hook'; narration: string[]; media: string[] },
    { type: 'learn'; narration: string[]; media: string[]; soundEffect?: string; parentPrompt: string },
    { type: 'interact'; rounds: Question[]; parentPrompt: string },
    { type: 'review' },
    { type: 'celebrate'; narration: string[]; sticker?: string },
  ]
  media: { id: string; type: string; alt: string }[]
  reviewPrompt?: { prompt: string; choices: Choice[]; answer: string }
  reviewOf: string[]
  parentActivity: { title: string; materials: string[]; instructions: string; say: string; safety?: string; minutes: number }
}

export const LESSONS = raw as unknown as Lesson[]
const byId = new Map(LESSONS.map(l => [l.id, l]))
export const getLesson = (id: string) => byId.get(id)
export const altFor = new Map(LESSONS.flatMap(l => l.media.map(m => [m.id, m.alt] as const)))

/** Picture that stands for a lesson on the trail: what she learned that day. */
export const coverOf = (l: Lesson) => l.steps[1].media[l.newItem ? 0 : 1]

/** Every line the app speaks in a lesson, so a parent can record each one. */
export function linesOf(l: Lesson): string[] {
  const [hook, learn, interact, , celebrate] = l.steps
  return [...new Set([
    ...hook.narration, ...learn.narration,
    ...interact.rounds.flatMap(r => [r.prompt, r.correctFeedback, r.gentleFeedback]),
    ...(l.reviewPrompt ? [l.reviewPrompt.prompt, l.reviewPrompt.answer] : []),
    ...celebrate.narration,
  ])]
}
