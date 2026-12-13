import { useEffect, useState } from 'react'
import { ageBand } from '../lib/ageBand'
import { daysBetween, type Day } from '../lib/dates'
import { LESSONS } from '../lib/lessons'
import { capReached, newProgress, unlocked, update, usageToday, type Settings } from '../lib/progress'
import { deleteAllLines } from '../lib/recordings'
import { ChildFields } from './ChildFields'
import { useProgress } from './hooks'
import { CloseIcon } from './icons'
import { VoiceRecorder } from './VoiceRecorder'

const CAPS = [5, 10, 15, 20, 30]
const BANDS: Record<string, string> = {
  'under-2': 'under 2', '2-3': '2 to 3', '3-4': '3 to 4', '4-5': '4 to 5', '5-6': '5 to 6', '6-8': '6 to 8', 'over-8': 'over 8',
}

export function Parent({ day, onPreview, onExit }: { day: Day; onPreview: (id: string) => void; onExit: () => void }) {
  const [pick, setPick] = useState(LESSONS[0].id)
  const p = useProgress()
  const set = (s: Partial<Settings>) => update(q => ({ ...q, settings: { ...q.settings, ...s } }))
  const done = LESSONS.filter(l => p.completed[l.id])
  const words = done.filter(l => l.newItem)
  const u = usageToday(p, day)
  const waiting = unlocked(p, LESSONS, day).length - done.length
  const band = p.child.birthdate ? ageBand(p.child.birthdate, day) : null
  const ready = words.filter(l => { const r = p.reviews[l.id]; return r?.due && daysBetween(r.due, day) >= 0 }).length

  return (
    <main className="page parent">
      <header className="bar"><h1>Parent area</h1><button className="round" aria-label="Back to the safari" onClick={onExit}><CloseIcon /></button></header>

      <section>
        <h2>Progress</h2>
        <dl className="facts">
          <div><dt>Lessons finished</dt><dd>{done.length} of {LESSONS.length}</dd></div>
          <div><dt>Screen time today</dt><dd>{Math.round(u.seconds / 60)} min</dd></div>
          <div><dt>Ready to review</dt><dd>{ready}</dd></div>
        </dl>
        {waiting > 0 && <p>{waiting === 1 ? '1 lesson is' : `${waiting} lessons are`} open on the trail. There is no need to catch up quickly.</p>}
        {done.length === LESSONS.length && <p><strong>All {LESSONS.length} written lessons are finished.</strong> She can replay any of them from the trail. Each replay also brings back older ideas that are due for review.</p>}
        {words.length > 0 && <><h3>Ideas met so far</h3><ul className="words">{words.map(l => <li key={l.id}>{l.newItem!.label}</li>)}</ul></>}
      </section>

      <section>
        <h2>Lessons</h2>
        <label className="check"><input type="checkbox" checked={p.settings.showAll} onChange={e => set({ showAll: e.target.checked })} />Show future lessons on the trail</label>
        <p className="hint">Playing a future lesson is a try-out. It saves nothing and still arrives on its own day.</p>
        <label>Preview any lesson
          <select value={pick} onChange={e => setPick(e.target.value)}>
            {LESSONS.map(l => <option key={l.id} value={l.id}>Day {l.day}: {l.newItem?.label ?? 'Safari Day'}</option>)}
          </select>
        </label>
        <button className="secondary" onClick={() => onPreview(pick)}>Play preview</button>
        <p className="hint">A preview from here saves nothing and doesn't use up the daily time limit.</p>
      </section>

      <section>
        <h2>Daily time limit</h2>
        <div className="options" role="radiogroup" aria-label="Daily time limit in minutes">
          {CAPS.map(m => <button key={m} role="radio" aria-checked={p.settings.capMinutes === m} onClick={() => set({ capMinutes: m })}>{m} min</button>)}
        </div>
        <p className="hint">A lesson that has started always finishes. Then Pip takes a nap until tomorrow.</p>
        {capReached(p, day) && <button className="secondary" onClick={() => update(q => {
          // Enough for five more minutes from now, however far past the limit the last lesson ran.
          const now = usageToday(q, day)
          return { ...q, usage: { ...now, bonusMinutes: Math.ceil(now.seconds / 60) - q.settings.capMinutes + 5 } }
        })}>Allow 5 more minutes today</button>}
      </section>

      <section>
        <h2>Sound</h2>
        <label className="check"><input type="checkbox" checked={p.settings.musicOn} onChange={e => set({ musicOn: e.target.checked })} />Music on the menu and at the end of a lesson</label>
        <label>Music volume<input type="range" min="0" max="1" step="0.05" value={p.settings.musicVolume} onChange={e => set({ musicVolume: +e.target.value })} /></label>
        <label>Voice and animal volume<input type="range" min="0" max="1" step="0.05" value={p.settings.voiceVolume} onChange={e => set({ voiceVolume: +e.target.value })} /></label>
        <label className="check"><input type="checkbox" checked={p.settings.captions} onChange={e => set({ captions: e.target.checked })} />Show the spoken words on screen</label>
        <p className="hint">Music never plays while the app is teaching.</p>
      </section>

      <VoiceRecorder />

      <section>
        <h2>About your child</h2>
        <ChildFields child={p.child} onChange={child => update(q => ({ ...q, child }))} />
        {band && <p>Age group: <strong>{BANDS[band]}</strong>.{band !== '2-3' && ' Only lessons for ages 2 to 3 are written so far, so those are the ones shown.'}</p>}
        <p className="hint">Stored only on this device. Nothing is sent anywhere.</p>
      </section>

      <section>
        <h2>Good to know</h2>
        <ul className="tips">
          <li>Sit together when you can. Talking about the pictures is where most of the learning happens.</li>
          <li>Keep screens away from meals and the hour before bed.</li>
          <li>Keep the volume low enough to talk over easily.</li>
          <li>Anything that fits in her mouth is a choking risk. Use big objects for the games.</li>
        </ul>
      </section>

      <Reset />
    </main>
  )
}

function Reset() {
  const [sure, setSure] = useState(false)
  const [gone, setGone] = useState(false)
  useEffect(() => { if (gone) { void deleteAllLines().catch(() => {}).finally(() => update(() => newProgress())) } }, [gone])
  return (
    <section>
      <h2>Start over</h2>
      {!sure
        ? <button className="secondary" onClick={() => setSure(true)}>Erase everything on this device</button>
        : <><p><strong>This erases all progress, stickers and voice recordings. It cannot be undone.</strong></p>
            <div className="row"><button className="danger" onClick={() => setGone(true)}>Erase it all</button><button className="secondary" onClick={() => setSure(false)}>Keep it</button></div></>}
    </section>
  )
}
