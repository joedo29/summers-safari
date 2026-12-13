/** Calendar days as local 'YYYY-MM-DD' strings, so a lesson unlocks at local midnight. */
export type Day = string

export const toDay = (d: Date): Day =>
  `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`

// Counting in UTC keeps daylight-saving changes from adding or losing a day.
const utc = (day: Day) => {
  const [y, m, d] = day.split('-').map(Number)
  return Date.UTC(y, m - 1, d)
}
export const daysBetween = (from: Day, to: Day) => Math.round((utc(to) - utc(from)) / 86_400_000)
export const addDays = (day: Day, n: number): Day => new Date(utc(day) + n * 86_400_000).toISOString().slice(0, 10)
