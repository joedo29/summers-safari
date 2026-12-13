import { useState } from 'react'
import { Pip } from '../art/Pip'
import { today, update } from '../lib/progress'
import { ChildFields } from './ChildFields'

export function Welcome() {
  const [child, setChild] = useState({ name: '', birthdate: '' })
  return (
    <main className="page welcome">
      <Pip />
      <h1>Welcome to Summer's Safari</h1>
      <p>One animal adventure a day, about four minutes long, then a game to play off the screen. It works best with you sitting alongside.</p>
      <ul className="tips">
        <li>Sit together and follow the notes marked "With a grown-up".</li>
        <li>Any answer is a good answer. The app always shows the right one.</li>
        <li>Stop whenever your child has had enough. Missed days simply wait.</li>
      </ul>
      <form onSubmit={e => { e.preventDefault(); update(p => ({ ...p, startedOn: today(), child })) }}>
        <ChildFields child={child} onChange={setChild} />
        <p className="hint">Both are optional. They stay on this device.</p>
        <button className="primary" type="submit">Start the safari</button>
      </form>
    </main>
  )
}
