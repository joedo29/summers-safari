import { lazy, Suspense, useEffect, useState } from 'react'
import { pauseAudio, playMusic, resumeAudio, stopMusic, unlockAudio } from '../lib/audio'
import { getLesson } from '../lib/lessons'
import { capReached, today, update, usageToday } from '../lib/progress'
import { unlockSpeech } from '../lib/speech'
import { Album } from './Album'
import { Gate } from './Gate'
import { Home } from './Home'
import { useProgress } from './hooks'
import { Nap } from './Nap'
import { Player } from './Player'
import { Trail } from './Trail'
import { Welcome } from './Welcome'

const Parent = lazy(() => import('./Parent').then(m => ({ default: m.Parent })))

export type Screen = { name: 'home' | 'trail' | 'album' | 'gate' | 'parent' } | { name: 'lesson'; id: string; preview?: boolean }
const TICK = 1

export function App() {
  const p = useProgress()
  const [screen, go] = useState<Screen>({ name: 'home' })
  const [day, setDay] = useState(today)
  const started = p.startedOn !== null
  const childScreen = started && screen.name !== 'gate' && screen.name !== 'parent' && !(screen.name === 'lesson' && screen.preview)
  // A lesson already under way always finishes. The limit applies once she is back outside it.
  const napping = childScreen && screen.name !== 'lesson' && capReached(p, day)

  useEffect(() => {
    const touched = () => { unlockSpeech(); void unlockAudio() }
    const seen = () => {
      if (document.hidden) pauseAudio()
      else { resumeAudio(); setDay(today()) }
    }
    addEventListener('click', touched, true)
    document.addEventListener('visibilitychange', seen)
    const midnight = setInterval(() => setDay(today()), 60_000)
    return () => { removeEventListener('click', touched, true); document.removeEventListener('visibilitychange', seen); clearInterval(midnight) }
  }, [])

  useEffect(() => {
    if (!childScreen || napping) return
    const t = setInterval(() => {
      if (document.hidden) return
      update(q => { const u = usageToday(q, today()); return { ...q, usage: { ...u, seconds: u.seconds + TICK } } })
    }, TICK * 1000)
    return () => clearInterval(t)
  }, [childScreen, napping])

  useEffect(() => {
    // The nap screen starts its own lullaby once Pip has finished speaking.
    if (childScreen && !napping && screen.name !== 'lesson') playMusic('menu')
    else stopMusic()
  }, [childScreen, napping, screen.name])

  useEffect(() => { scrollTo(0, 0) }, [screen])

  if (!started) return <Welcome />
  if (napping) return <Nap go={go} />
  switch (screen.name) {
    case 'lesson': {
      const lesson = getLesson(screen.id)
      return lesson ? <Player key={lesson.id} lesson={lesson} preview={screen.preview} onExit={() => go({ name: screen.preview ? 'parent' : 'home' })} /> : <Home go={go} day={day} />
    }
    case 'trail': return <Trail go={go} day={day} />
    case 'album': return <Album go={go} />
    case 'gate': return <Gate onPass={() => go({ name: 'parent' })} onCancel={() => go({ name: 'home' })} />
    case 'parent': return <Suspense fallback={<main className="page" />}><Parent day={day} onPreview={id => go({ name: 'lesson', id, preview: true })} onExit={() => go({ name: 'home' })} /></Suspense>
    default: return <Home go={go} day={day} />
  }
}
