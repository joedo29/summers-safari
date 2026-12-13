import { useState } from 'react'
import { Picture } from '../art/Picture'
import { Pip } from '../art/Pip'
import { playMusic } from '../lib/audio'
import { LESSONS } from '../lib/lessons'
import type { Screen } from './App'
import { useProgress, useVoice } from './hooks'
import { HomeIcon } from './icons'

export function Album({ go }: { go: (s: Screen) => void }) {
  const p = useProgress()
  const { speak } = useVoice()
  const [active, setActive] = useState('')
  const met = LESSONS.filter(l => l.steps[4].sticker && p.completed[l.id])
  return (
    <main className="page album">
      <header className="bar"><button className="round" aria-label="Home" onClick={() => go({ name: 'home' })}><HomeIcon /></button></header>
      <h1 className="sr-only">Sticker book</h1>
      {met.length === 0 && <div className="empty"><Pip /><p>Animals you meet will live here.</p></div>}
      <ul className="stickers">
        {met.map((l, i) => {
          const id = l.steps[4].sticker!
          return (
            <li key={id}>
              <button className={`sticker ${active === id ? 'sticker-on' : ''}`} style={{ rotate: `${[-3, 2, 3, -2][i % 4]}deg` }} aria-label={l.animal}
                onClick={async () => {
                  setActive(id)
                  if (await speak({ from: 'app', text: `${l.animal}!`, sound: l.steps[1].soundEffect })) { setActive(''); playMusic('menu') }
                }}>
                <Picture id={id} />
              </button>
            </li>
          )
        })}
      </ul>
    </main>
  )
}
