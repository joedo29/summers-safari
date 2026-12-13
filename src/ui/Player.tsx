import { useCallback, useEffect, useMemo, useRef, useState } from 'react'
import { CHILD_PARTS, DRAWINGS } from '../art/drawings'
import { Picture } from '../art/Picture'
import { Pip } from '../art/Pip'
import { playMusic, stopMusic } from '../lib/audio'
import { altFor, getLesson, LESSONS, type Choice, type Lesson, type Question } from '../lib/lessons'
import { finishLesson, getProgress, isAhead, reviewsFor, today, update } from '../lib/progress'
import { useProgress, useVoice } from './hooks'
import { ArrowIcon, CheckIcon, HomeIcon } from './icons'

type Card =
  | { kind: 'say'; text: string; media: string; sound?: string }
  | { kind: 'parent'; text: string }
  | { kind: 'ask'; q: Question; from: string }
  | { kind: 'celebrate'; text: string; sticker?: string }
  | { kind: 'together' }

/** The line an animal sound belongs after: the one that mentions it, or else the first. */
function soundLine(lines: string[], sound?: string) {
  if (!sound) return -1
  const word = sound.split('-')[1]
  return Math.max(0, lines.findIndex(t => t.toLowerCase().includes(word)))
}

function buildCards(lesson: Lesson, reviews: string[]): Card[] {
  const [hook, learn, interact, , celebrate] = lesson.steps
  const at = soundLine(learn.narration, learn.soundEffect)
  return [
    ...hook.narration.map((text, i): Card => ({ kind: 'say', text, media: hook.media[i] ?? hook.media[0] })),
    ...learn.narration.map((text, i): Card => ({ kind: 'say', text, media: learn.media[i], sound: i === at ? learn.soundEffect : undefined })),
    { kind: 'parent', text: learn.parentPrompt },
    ...interact.rounds.map((q): Card => ({ kind: 'ask', q, from: lesson.id })),
    { kind: 'parent', text: interact.parentPrompt },
    ...reviews.flatMap((id): Card[] => {
      const r = getLesson(id)?.reviewPrompt
      return r ? [{ kind: 'ask', from: id, q: { kind: 'choose', prompt: r.prompt, choices: r.choices, correctFeedback: r.answer, gentleFeedback: r.answer } }] : []
    }),
    { kind: 'celebrate', text: celebrate.narration.join(' '), sticker: celebrate.sticker },
    { kind: 'together' },
  ]
}

export function Player({ lesson, preview = false, onExit }: { lesson: Lesson; preview?: boolean; onExit: () => void }) {
  // Decided once, so a lesson that runs past midnight doesn't change halfway through.
  const [tryOut] = useState(() => preview || isAhead(getProgress(), lesson, LESSONS, today()))
  const [reviews] = useState(() => tryOut ? lesson.reviewOf : reviewsFor(getProgress(), lesson, today()))
  const cards = useMemo(() => buildCards(lesson, reviews), [lesson, reviews])
  const party = cards.length - 2
  const [i, setI] = useState(() => {
    const r = getProgress().resume
    return !tryOut && r?.lessonId === lesson.id && r.step < party ? r.step : 0
  })
  const card = cards[i]
  const next = useCallback(() => setI(n => Math.min(n + 1, cards.length - 1)), [cards])

  useEffect(() => {
    if (tryOut) return
    update(p => i < party ? { ...p, resume: { lessonId: lesson.id, step: i } } : i === party ? finishLesson(p, lesson, reviews, today()) : p)
  }, [i, party, lesson, reviews, tryOut])

  return (
    <main className={`player player-${card.kind}`}>
      <h1 className="sr-only">{lesson.newItem?.label ?? 'Safari Day'}</h1>
      <header className="bar">
        <button className="round quiet" aria-label="Home" onClick={onExit}><HomeIcon /></button>
        <div className="dots" role="progressbar" aria-label="Lesson progress" aria-valuemin={1} aria-valuemax={cards.length} aria-valuenow={i + 1}>
          <span style={{ width: `${((i + 1) / cards.length) * 100}%` }} />
        </div>
      </header>
      {card.kind === 'say' && <SayCard key={i} card={card} from={lesson.id} onNext={next} />}
      {card.kind === 'parent' && <ParentCard key={i} text={card.text} onNext={next} />}
      {card.kind === 'ask' && <AskCard key={i} q={card.q} from={card.from} onNext={next} />}
      {card.kind === 'celebrate' && <CelebrateCard key={i} card={card} from={lesson.id} onNext={next} />}
      {card.kind === 'together' && <TogetherCard key={i} lesson={lesson} onExit={onExit} />}
    </main>
  )
}

const Next = ({ onClick, show = true }: { onClick: () => void; show?: boolean }) => (
  <button className="next" aria-label="Next" onClick={onClick} style={{ visibility: show ? 'visible' : 'hidden' }}><ArrowIcon /></button>
)
function Caption({ children }: { children: string }) {
  const { captions } = useProgress().settings
  return <p className={captions ? 'caption' : 'sr-only'}>{children}</p>
}

function SayCard({ card, from, onNext }: { card: Extract<Card, { kind: 'say' }>; from: string; onNext: () => void }) {
  const { speak, stop } = useVoice()
  const [heard, setHeard] = useState(false)
  const tell = useCallback(() => { void speak({ text: card.text, from, sound: card.sound }).then(ok => ok && setHeard(true)) }, [speak, card, from])
  useEffect(() => {
    tell()
    // A phone call or a locked screen cuts the line off, so say it again on return.
    const back = () => { if (document.hidden) { stop(); setHeard(true) } else tell() }
    document.addEventListener('visibilitychange', back)
    return () => document.removeEventListener('visibilitychange', back)
  }, [tell, stop])
  return (
    <section className="card">
      <button className="stage" aria-label={`${altFor.get(card.media) ?? 'Pip the shark'}. Hear it again`} onClick={tell}><Picture id={card.media} /></button>
      <Caption>{card.text}</Caption>
      <Next onClick={onNext} show={heard} />
    </section>
  )
}

function ParentCard({ text, onNext }: { text: string; onNext: () => void }) {
  return (
    <section className="card parent-card">
      <span className="stage"><Picture id="happy-child-hug" /></span>
      <div className="note"><h2>With a grown-up</h2><p>{text}</p></div>
      <Next onClick={onNext} />
    </section>
  )
}

type Phase = 'asking' | 'helping' | 'found'

function AskCard({ q, from, onNext }: { q: Question; from: string; onNext: () => void }) {
  const { speak, stop } = useVoice()
  const [phase, setPhase] = useState<Phase>('asking')
  const [choices] = useState(() => Math.random() < 0.5 ? q.choices : [...q.choices].reverse())
  const target = useRef<HTMLDivElement>(null)
  const right = q.choices.find(c => c.correct)!

  const ask = useCallback(() => speak({ text: q.prompt, from }), [speak, q, from])
  useEffect(() => {
    let idle: ReturnType<typeof setTimeout>
    let off = false
    void ask().then(ok => { if (ok && !off) idle = setTimeout(ask, 12_000) })
    const cancel = () => clearTimeout(idle)
    addEventListener('pointerdown', cancel)
    return () => { off = true; cancel(); removeEventListener('pointerdown', cancel) }
  }, [ask])

  // Moving on is tied to finding it, not to the voice, so a cut-off line can never strand her here.
  const advance = useRef(onNext)
  advance.current = onNext
  useEffect(() => {
    if (phase !== 'found') return
    let off = false
    let t: ReturnType<typeof setTimeout>
    void speak({ text: q.correctFeedback, from }).then(() => { if (!off) t = setTimeout(() => advance.current(), 900) })
    return () => { off = true; clearTimeout(t); stop() }
  }, [phase, speak, stop, q, from])

  const choose = (c: Choice) => {
    if (phase === 'found') return
    if (c.correct) setPhase('found')
    else { setPhase('helping'); void speak({ text: q.gentleFeedback, from }) }
  }
  const look = (c: Choice) => c.correct ? (phase === 'found' ? 'is-found' : phase === 'helping' ? 'is-hint' : '') : (phase === 'asking' ? '' : 'is-resting')
  const caption = phase === 'asking' ? q.prompt : phase === 'helping' ? q.gentleFeedback : q.correctFeedback

  return (
    <section className={`card ask ask-${q.kind}`}>
      {q.kind === 'tap' && q.scene === 'child-scene'
        ? <div className="scene">
            <span className="picture">{DRAWINGS['child-scene']()}</span>
            {choices.map(c => {
              const r = CHILD_PARTS[c.media]
              return <button key={c.media} className={`spot ${look(c)}`} aria-label={altFor.get(c.media) ?? c.media} onClick={() => choose(c)}
                style={{ left: `${r.x}%`, top: `${r.y}%`, width: `${r.w}%`, height: `${r.h}%` }} />
            })}
          </div>
        : <>
            {q.kind === 'drag' && <div ref={target} className={`target ${phase === 'found' ? 'target-fed' : ''}`}><Picture id={phase === 'found' && q.dragResult ? q.dragResult : q.dragTarget!} />{phase === 'found' && !q.dragResult && <span className="gift"><Picture id={right.media} /></span>}</div>}
            <div className="choices">
              {choices.map(c => q.kind === 'drag'
                ? <DragChoice key={c.media} c={c} look={look(c)} target={target} onPick={choose} />
                : <button key={c.media} className={`choice ${look(c)}`} aria-label={altFor.get(c.media) ?? c.media} onClick={() => choose(c)}><Picture id={c.media} /></button>)}
            </div>
          </>}
      <div className="ask-foot">
        <button className="pip-small" aria-label="Hear the question again" onClick={() => { if (phase !== 'found') void ask() }}><Pip mood={phase === 'found' ? 'cheer' : 'happy'} /></button>
        <Caption>{caption}</Caption>
      </div>
    </section>
  )
}

/** Can be dragged onto the target, or simply tapped. */
function DragChoice({ c, look, target, onPick }: { c: Choice; look: string; target: React.RefObject<HTMLDivElement | null>; onPick: (c: Choice) => void }) {
  const [move, setMove] = useState<{ x: number; y: number } | null>(null)
  const from = useRef<{ x: number; y: number } | null>(null)
  const dragged = useRef(false)
  const end = () => { from.current = null; setMove(null) }
  return (
    <button className={`choice draggable ${look} ${move ? 'is-dragging' : ''}`} aria-label={altFor.get(c.media) ?? c.media}
      style={move ? { transform: `translate(${move.x}px, ${move.y}px) scale(1.05)` } : undefined}
      onPointerDown={e => { e.currentTarget.setPointerCapture(e.pointerId); from.current = { x: e.clientX, y: e.clientY }; dragged.current = false }}
      onPointerMove={e => {
        if (!from.current) return
        const x = e.clientX - from.current.x, y = e.clientY - from.current.y
        if (dragged.current || Math.hypot(x, y) > 12) { dragged.current = true; setMove({ x, y }) }
      }}
      onPointerUp={e => {
        const t = target.current?.getBoundingClientRect()
        // Little hands get a generous landing area.
        if (dragged.current && t && e.clientX > t.left - 40 && e.clientX < t.right + 40 && e.clientY > t.top - 40 && e.clientY < t.bottom + 30) onPick(c)
        end()
      }}
      onPointerCancel={end}
      onClick={() => { if (!dragged.current) onPick(c); dragged.current = false }}>
      <Picture id={c.media} />
    </button>
  )
}

function CelebrateCard({ card, from, onNext }: { card: Extract<Card, { kind: 'celebrate' }>; from: string; onNext: () => void }) {
  const { speak } = useVoice()
  const [heard, setHeard] = useState(false)
  useEffect(() => {
    void speak({ text: card.text, from }).then(ok => { if (ok) { setHeard(true); playMusic('celebrate') } })
    return stopMusic
  }, [speak, card, from])
  return (
    <section className="card celebrate">
      <div className="leaves" aria-hidden="true">{Array.from({ length: 9 }, (_, n) => <i key={n} style={{ left: `${6 + n * 11}%`, animationDelay: `${(n * 7) % 5 * 0.35}s` }} />)}</div>
      {card.sticker ? <span className="sticker sticker-new"><Picture id={card.sticker} /></span> : <Pip mood="cheer" />}
      <Caption>{card.text}</Caption>
      <Next onClick={onNext} show={heard} />
    </section>
  )
}

function TogetherCard({ lesson, onExit }: { lesson: Lesson; onExit: () => void }) {
  const a = lesson.parentActivity
  const { speak } = useVoice()
  useEffect(() => { void speak({ text: "Now let's play together! Bye bye, screen.", from: 'app' }) }, [speak])
  return (
    <section className="card together">
      <Pip mood="cheer" />
      <div className="note">
        <h2>Play together: {a.title}</h2>
        {a.materials.length > 0 && <p><strong>You need:</strong> {a.materials.join(', ')}</p>}
        <p>{a.instructions}</p>
        <p><strong>Say:</strong> {a.say}</p>
        {a.safety && <p className="safety"><strong>Stay safe:</strong> {a.safety}</p>}
        <p className="hint">About {a.minutes} minutes</p>
      </div>
      <button className="next" aria-label="All done" onClick={onExit}><CheckIcon /></button>
    </section>
  )
}
