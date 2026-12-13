// Checks curriculum rules that a JSON schema can't express. Run: node scripts/validate-curriculum.mjs
import { readFileSync } from 'node:fs'
const dir = new URL('../curriculum/age-2-3/', import.meta.url)
const read = f => JSON.parse(readFileSync(new URL(f, dir), 'utf8'))
const lessons = [...read('lessons.json'), ...read('outlines.json')]
const errors = []
const check = (ok, l, msg) => { if (!ok) errors.push(`day ${l.day}: ${msg}`) }
const GAPS = [1, 3, 7, 21]
const byId = new Map(lessons.map(l => [l.id, l]))

if (lessons.length !== 365 || byId.size !== 365) errors.push('expected 365 unique lessons')
const labels = new Set()
lessons.forEach((l, i) => {
  check(l.day === i + 1 && l.id === `a23-d${String(i + 1).padStart(3, '0')}`, l, 'id or day out of order')
  check(l.week === Math.ceil(l.day / 7), l, 'wrong week')
  for (const id of l.reviewOf) {
    const past = byId.get(id)
    check(past?.newItem && past.day < l.day, l, `${id} is not an earlier lesson with a new item`)
  }
  if (l.newItem) {
    const name = l.newItem.label.toLowerCase()
    check(!labels.has(name), l, `"${name}" is taught twice`)
    labels.add(name)
    for (const g of GAPS) {
      const later = lessons[l.day - 1 + g]
      if (later) check(later.reviewOf.includes(l.id), l, `not reviewed ${g} days later`)
    }
    if (l.newItem.essential) check(l.day + 21 <= 150, l, 'essential not fully reviewed by day 150')
  }
  if (l.status !== 'full') return
  check(l.estimatedSeconds <= 360, l, 'longer than 6 minutes')
  const media = new Set(l.media.map(m => m.id))
  const used = []
  const [hook, learn, interact, , celebrate] = l.steps
  check(learn.media.length === learn.narration.length, l, 'each learn line needs one picture')
  used.push(...hook.media, ...learn.media, ...(learn.soundEffect ? [learn.soundEffect] : []))
  for (const q of [...interact.rounds, ...(l.reviewPrompt ? [l.reviewPrompt] : [])]) {
    check(q.choices.filter(c => c.correct).length === 1, l, `"${q.prompt}" needs exactly one right answer`)
    check(new Set(q.choices.map(c => c.media)).size === q.choices.length, l, `"${q.prompt}" repeats a picture`)
    used.push(...q.choices.map(c => c.media), ...(q.dragTarget ? [q.dragTarget] : []), ...(q.dragResult ? [q.dragResult] : []), ...(q.scene ? [q.scene] : []))
  }
  used.forEach(id => check(media.has(id), l, `media "${id}" is not listed`))
  media.forEach(id => check(used.includes(id), l, `media "${id}" is never used`))
  check(Boolean(l.newItem) === Boolean(l.reviewPrompt), l, 'a new item needs a reviewPrompt')
  if (l.newItem) {
    const heard = [...hook.narration, ...learn.narration, ...celebrate.narration,
      ...interact.rounds.flatMap(r => [r.prompt, r.correctFeedback])].join(' ').toLowerCase()
    const n = (heard.match(new RegExp(`\\b${l.newItem.keyword}`, 'g')) ?? []).length
    check(n >= 5, l, `"${l.newItem.keyword}" is heard only ${n} times`)
  }
})
if (errors.length) { console.error(errors.join('\n')); process.exit(1) }
console.log(`OK: ${lessons.length} lessons, ${labels.size} new items, ${lessons.filter(l => l.status === 'full').length} written in full`)
