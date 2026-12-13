import type { Day } from './dates'

export type AgeBand = 'under-2' | '2-3' | '3-4' | '4-5' | '5-6' | '6-8' | 'over-8'

/** Completed years. A February 29 birthday counts from March 1 in other years. */
export function ageInYears(birthdate: Day, today: Day): number {
  const [by, bm, bd] = birthdate.split('-').map(Number)
  const [ty, tm, td] = today.split('-').map(Number)
  return ty - by - (tm < bm || (tm === bm && td < bd) ? 1 : 0)
}

/** Children move up on their birthday. The 6-8 band lasts until the ninth birthday. */
export function ageBand(birthdate: Day, today: Day): AgeBand {
  const age = ageInYears(birthdate, today)
  if (age < 2) return 'under-2'
  if (age === 2) return '2-3'
  if (age === 3) return '3-4'
  if (age === 4) return '4-5'
  if (age === 5) return '5-6'
  return age <= 8 ? '6-8' : 'over-8'
}
