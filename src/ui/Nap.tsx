import { useEffect } from 'react'
import { Pip } from '../art/Pip'
import { playMusic } from '../lib/audio'
import type { Screen } from './App'
import { useVoice } from './hooks'
import { ParentIcon } from './icons'

export function Nap({ go }: { go: (s: Screen) => void }) {
  const { speak } = useVoice()
  useEffect(() => {
    void speak({ from: 'app', text: 'Pip is sleepy. Night night, Pip! See you tomorrow.' }).then(ok => ok && playMusic('nap'))
  }, [speak])
  return (
    <main className="nap">
      <svg className="scenery" viewBox="0 0 375 700" preserveAspectRatio="xMidYMax slice" aria-hidden="true">
        <path d="M300 70a44 44 0 1 0 40 66 36 36 0 0 1-40-66z" fill="#ffe9a8" />
        <g fill="#fff"><circle cx="60" cy="90" r="3" /><circle cx="130" cy="50" r="2" /><circle cx="200" cy="120" r="3" /><circle cx="90" cy="190" r="2" /><circle cx="250" cy="220" r="2" /></g>
        <path d="M0 470c90-46 170-20 230 4s100 10 145-14v240H0z" fill="#1d4b6b" />
      </svg>
      <header className="bar"><span /><button className="round quiet" aria-label="For parents" onClick={() => go({ name: 'gate' })}><ParentIcon /></button></header>
      <h1>Nap time for Pip</h1>
      <Pip mood="asleep" />
      <p>That's all for today. What shall we play together now?</p>
    </main>
  )
}
