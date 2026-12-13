import { useState } from 'react'
import { CloseIcon } from './icons'

const pick = (lo: number, hi: number) => lo + Math.floor(Math.random() * (hi - lo + 1))
const newSum = () => ({ a: pick(3, 9), b: pick(4, 9) })

export function Gate({ onPass, onCancel }: { onPass: () => void; onCancel: () => void }) {
  const [sum, setSum] = useState(newSum)
  const [typed, setTyped] = useState('')
  const [missed, setMissed] = useState(false)
  const press = (d: string) => {
    const now = typed + d, want = String(sum.a * sum.b)
    setMissed(false)
    if (now === want) onPass()
    else if (now.length >= want.length) { setSum(newSum()); setTyped(''); setMissed(true) }
    else setTyped(now)
  }
  return (
    <main className="page gate">
      <header className="bar"><button className="round" aria-label="Go back" onClick={onCancel}><CloseIcon /></button></header>
      <h1>Parents only</h1>
      <p className="sum">{sum.a} × {sum.b} = <output aria-label="Your answer">{typed || '?'}</output></p>
      <p className="hint" role="status">{missed ? 'Not quite. Try this one.' : 'Answer to continue.'}</p>
      <div className="keys">
        {'1234567890'.split('').map(d => <button key={d} onClick={() => press(d)}>{d}</button>)}
      </div>
    </main>
  )
}
