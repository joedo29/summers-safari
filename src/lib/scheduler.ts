import { addDays, daysBetween, type Day } from './dates'

/** Days after learning at which an item comes back. */
export const GAPS = [1, 3, 7, 21] as const
export const MAX_REVIEWS = 4

export interface ReviewState {
  /** How many of the four reviews are done. */
  done: number
  /** Next review day, or null once all four are done. */
  due: Day | null
}
export type Reviews = Record<string, ReviewState>

export const learned = (today: Day): ReviewState => ({ done: 0, due: addDays(today, GAPS[0]) })

/**
 * A late review is not a problem: the next one keeps its usual distance from this one,
 * so a missed week never piles up.
 */
export function reviewed(state: ReviewState, today: Day): ReviewState {
  const done = state.done + 1
  if (done >= GAPS.length) return { done: GAPS.length, due: null }
  return { done, due: addDays(today, GAPS[done] - GAPS[done - 1]) }
}

/** Items due today, longest overdue first. Extra items wait for the next lesson. */
export function dueItems(reviews: Reviews, today: Day, max = MAX_REVIEWS): string[] {
  return Object.entries(reviews)
    .filter(([, s]) => s.due !== null && s.due <= today)
    .sort(([a, x], [b, y]) => x.due!.localeCompare(y.due!) || a.localeCompare(b))
    .slice(0, max)
    .map(([id]) => id)
}

/** Lessons open so far: one more each calendar day, whether or not earlier ones were played. */
export const unlockedCount = (startedOn: Day, today: Day, total: number) =>
  Math.min(total, Math.max(1, daysBetween(startedOn, today) + 1))
