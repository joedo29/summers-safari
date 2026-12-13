import { describe, expect, it } from 'vitest'
import { addDays, daysBetween, toDay } from './dates'
import { dueItems, learned, reviewed, unlockedCount, type Reviews } from './scheduler'

describe('spaced review', () => {
  it('brings an item back 1, 3, 7 and 21 days after learning', () => {
    const start = '2026-12-20'
    let s = learned(start)
    const seen: number[] = []
    while (s.due) {
      seen.push(daysBetween(start, s.due))
      s = reviewed(s, s.due)
    }
    expect(seen).toEqual([1, 3, 7, 21])
    expect(s).toEqual({ done: 4, due: null })
  })
  it('keeps the usual distance after a late review', () => {
    const late = reviewed(learned('2026-12-01'), '2026-12-10')
    expect(late).toEqual({ done: 1, due: '2026-12-12' })
  })
  it('lists the longest overdue first, four at most, and leaves the rest waiting', () => {
    const reviews: Reviews = {
      a: { done: 0, due: '2026-12-05' }, b: { done: 1, due: '2026-12-02' }, c: { done: 0, due: '2026-12-04' },
      d: { done: 0, due: '2026-12-03' }, e: { done: 0, due: '2026-12-06' }, future: { done: 0, due: '2026-12-09' },
      finished: { done: 4, due: null },
    }
    expect(dueItems(reviews, '2026-12-08')).toEqual(['b', 'd', 'c', 'a'])
  })
  it('has nothing due on the day an item is learned', () => {
    expect(dueItems({ a: learned('2026-12-01') }, '2026-12-01')).toEqual([])
  })
})

describe('unlocking', () => {
  it('opens one lesson a day, including missed days', () => {
    expect(unlockedCount('2026-12-01', '2026-12-01', 30)).toBe(1)
    expect(unlockedCount('2026-12-01', '2026-12-05', 30)).toBe(5)
    expect(unlockedCount('2026-12-01', '2027-06-01', 30)).toBe(30)
  })
  it('still offers lesson one if the clock goes backward', () => {
    expect(unlockedCount('2026-12-05', '2026-12-01', 30)).toBe(1)
  })
})

describe('calendar days', () => {
  it('counts across daylight-saving changes, month ends and leap days', () => {
    expect(daysBetween('2027-03-13', '2027-03-15')).toBe(2)
    expect(daysBetween('2027-11-06', '2027-11-08')).toBe(2)
    expect(addDays('2026-12-31', 1)).toBe('2027-01-01')
    expect(addDays('2028-02-28', 1)).toBe('2028-02-29')
  })
  it('uses the local date, even late at night', () => {
    expect(toDay(new Date(2026, 11, 12, 23, 59))).toBe('2026-12-12')
  })
})
