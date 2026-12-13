/**
 * Music and animal sounds. The tunes are original and generated here, so there is no
 * recording to license. Music only plays on the menu, the celebration and nap time.
 */
import { getProgress } from './progress'

type Tune = 'menu' | 'celebrate' | 'nap'
const TUNES: Record<Tune, { beat: number; level: number; notes: (number | null)[]; bass: number[] }> = {
  menu: { beat: 0.34, level: 0.5, notes: [0, null, 4, 7, 9, null, 7, null, 4, null, 2, 4, 0, null, null, null, 2, null, 4, 7, 12, null, 9, null, 7, 4, 2, null, 0, null, null, null], bass: [0, -3, 5, 7] },
  celebrate: { beat: 0.18, level: 0.7, notes: [0, 4, 7, 12, null, 7, 12, 16, null, 12, 14, 16, 19, null, null, null], bass: [0, 0, 5, 0] },
  nap: { beat: 0.62, level: 0.35, notes: [7, null, 4, null, 2, null, 0, null, 4, null, 2, null, -3, null, 0, null], bass: [0, 5, -3, 0] },
}

let ctx: AudioContext | null = null
let musicGain: GainNode | null = null
let timer: ReturnType<typeof setTimeout> | undefined
let wanted: Tune | null = null

function context() {
  if (!ctx) {
    ctx = new AudioContext()
    musicGain = ctx.createGain()
    musicGain.connect(ctx.destination)
  }
  return ctx
}
const level = () => { const s = getProgress().settings; return s.musicOn ? s.musicVolume * 0.5 : 0 }

function pluck(freq: number, at: number, length: number, gain: number) {
  const c = context()
  const osc = c.createOscillator(), env = c.createGain()
  osc.type = 'triangle'
  osc.frequency.value = freq
  env.gain.setValueAtTime(0, at)
  env.gain.linearRampToValueAtTime(gain, at + 0.015)
  env.gain.exponentialRampToValueAtTime(0.001, at + length)
  osc.connect(env).connect(musicGain!)
  osc.start(at)
  osc.stop(at + length)
}
const hz = (semitones: number, octave = 0) => 261.63 * 2 ** (semitones / 12 + octave)

function loop(tune: Tune, repeats: number) {
  if (wanted !== tune || !ctx || repeats <= 0) return
  const { beat, level: loud, notes, bass } = TUNES[tune]
  const t = ctx.currentTime + 0.06
  notes.forEach((n, i) => n !== null && pluck(hz(n), t + i * beat, beat * 3, 0.32 * loud))
  bass.forEach((n, i) => pluck(hz(n, -1), t + i * beat * (notes.length / bass.length), beat * 6, 0.3 * loud))
  timer = setTimeout(() => loop(tune, repeats - 1), notes.length * beat * 1000)
}

export function playMusic(tune: Tune) {
  if (wanted === tune) return
  stopMusic()
  wanted = tune
  if (ctx?.state === 'running') start()
}
function start() {
  if (!wanted || !ctx || !musicGain) return
  musicGain.gain.cancelScheduledValues(ctx.currentTime)
  musicGain.gain.setValueAtTime(level(), ctx.currentTime)
  // A few rounds, then quiet: music never loops forever.
  loop(wanted, { menu: 6, celebrate: 2, nap: 3 }[wanted])
}

/** Silence right away, including notes already scheduled. */
export function stopMusic() {
  wanted = null
  clearTimeout(timer)
  if (!ctx || !musicGain) return
  const old = musicGain
  old.gain.setTargetAtTime(0, ctx.currentTime, 0.04)
  setTimeout(() => old.disconnect(), 300)
  musicGain = ctx.createGain()
  musicGain.connect(ctx.destination)
}
export const refreshVolume = () => { if (ctx && musicGain) musicGain.gain.setTargetAtTime(level(), ctx.currentTime, 0.05) }

/** Browsers allow sound only after a touch, so call this from one. */
export async function unlockAudio() {
  const c = context()
  if (c.state !== 'running') {
    await c.resume().catch(() => {})
    if (wanted) start()
  }
}

export function pauseAudio() { void ctx?.suspend() }
export function resumeAudio() { void ctx?.resume() }

const clips = new Map<string, Promise<AudioBuffer>>()
/** Plays an animal sound and resolves when it ends. */
export async function playSound(id: string, signal: AbortSignal) {
  const c = context()
  try {
    if (!clips.has(id)) clips.set(id, fetch(`/sounds/${id}.mp3`).then(r => r.arrayBuffer()).then(b => c.decodeAudioData(b)))
    const buffer = await clips.get(id)!
    if (signal.aborted || c.state !== 'running') return
    const src = c.createBufferSource(), gain = c.createGain()
    src.buffer = buffer
    gain.gain.value = 0.6 * getProgress().settings.voiceVolume
    src.connect(gain).connect(c.destination)
    await new Promise<void>(done => {
      src.onended = () => done()
      signal.addEventListener('abort', () => { src.stop(); done() }, { once: true })
      src.start()
    })
  } catch { clips.delete(id) }
}
