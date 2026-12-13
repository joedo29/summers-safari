import { describe, expect, it } from 'vitest'
import { DRAWINGS } from '../art/drawings'
import { PHOTOS } from '../art/pictures'
import { addDays } from './dates'
import { getLesson, LESSONS } from './lessons'
import { capReached, finishLesson, isAhead, newProgress, nextLesson, reviewsFor, type Progress } from './progress'

const start = '2027-01-04'
const begun = (): Progress => ({ ...newProgress(), startedOn: start })

describe('daily flow', () => {
  it('follows the curriculum review plan when no day is missed', () => {
    let p = begun()
    LESSONS.forEach((l, i) => {
      const day = addDays(start, i)
      expect(nextLesson(p, LESSONS, day)?.id).toBe(l.id)
      const asked = reviewsFor(p, l, day)
      expect([...asked].sort()).toEqual([...l.reviewOf].sort())
      p = finishLesson(p, l, asked, day)
    })
    expect(Object.keys(p.completed)).toHaveLength(LESSONS.length)
  })
  it('offers missed lessons in order, then waits for tomorrow', () => {
    let p = begun()
    const day3 = addDays(start, 2)
    for (const id of ['a23-d001', 'a23-d002', 'a23-d003']) {
      const l = nextLesson(p, LESSONS, day3)!
      expect(l.id).toBe(id)
      p = finishLesson(p, l, reviewsFor(p, l, day3), day3)
    }
    expect(nextLesson(p, LESSONS, day3)).toBeNull()
  })
  it('replaying a lesson changes neither its date nor its reviews', () => {
    const l = LESSONS[0]
    const p = finishLesson(begun(), l, [], start)
    const again = finishLesson(p, l, [], addDays(start, 1))
    expect(again.completed).toEqual(p.completed)
    expect(again.reviews).toEqual(p.reviews)
  })
})

describe('looking ahead', () => {
  it('treats only lessons before their day as try-outs', () => {
    const p = begun()
    const day2 = addDays(start, 1)
    expect(LESSONS.filter(l => !isAhead(p, l, LESSONS, day2)).map(l => l.day)).toEqual([1, 2])
    const done = finishLesson(p, LESSONS[4], [], start)
    expect(isAhead(done, LESSONS[4], LESSONS, day2)).toBe(false)
  })
})

describe('daily time limit', () => {
  it('resets each day and respects extra time from a parent', () => {
    const p = { ...begun(), usage: { day: start, seconds: 15 * 60, bonusMinutes: 0 } }
    expect(capReached(p, start)).toBe(true)
    expect(capReached(p, addDays(start, 1))).toBe(false)
    expect(capReached({ ...p, usage: { ...p.usage, bonusMinutes: 5 } }, start)).toBe(false)
  })
})

describe('content', () => {
  it('has a picture for every picture id', () => {
    const missing = LESSONS.flatMap(l => l.media).filter(m => m.type !== 'sound' && !m.id.startsWith('pip') && !PHOTOS[m.id] && !DRAWINGS[m.id])
    expect(missing.map(m => m.id)).toEqual([])
  })
  it('can ask about every reviewed lesson', () => {
    for (const id of LESSONS.flatMap(l => l.reviewOf)) expect(getLesson(id)?.reviewPrompt).toBeTruthy()
  })
})
