import { describe, expect, it } from 'vitest'
import { ageBand, ageInYears } from './ageBand'

describe('age band', () => {
  it.each([
    ['2026-03-09', 'under-2'], ['2026-03-10', '2-3'], ['2026-12-12', '2-3'], ['2027-03-09', '2-3'],
    ['2027-03-10', '3-4'], ['2028-03-10', '4-5'], ['2029-03-10', '5-6'], ['2030-03-10', '6-8'],
    ['2033-03-09', '6-8'], ['2033-03-10', 'over-8'],
  ])('on %s a child born 2024-03-10 is in %s', (today, band) => {
    expect(ageBand('2024-03-10', today)).toBe(band)
  })
  it('handles a leap-day birthday', () => {
    expect(ageInYears('2024-02-29', '2027-02-28')).toBe(2)
    expect(ageInYears('2024-02-29', '2027-03-01')).toBe(3)
    expect(ageInYears('2024-02-29', '2028-02-29')).toBe(4)
  })
})
