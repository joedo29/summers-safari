/** Narration: a parent's recording if there is one, otherwise the device's own voice. */
import { getProgress } from './progress'
import { getLine } from './recordings'

const synth = typeof window !== 'undefined' ? window.speechSynthesis : undefined
// iOS only lets <audio> play later if the same element was first played from a touch.
const player = typeof Audio !== 'undefined' ? new Audio() : undefined
const SILENCE = 'data:audio/wav;base64,UklGRiQAAABXQVZFZm10IBAAAAABAAEAQB8AAEAfAAABAAgAZGF0YQAAAAA='

const PREFERRED = ['Samantha', 'Ava', 'Allison', 'Google US English', 'Microsoft Aria', 'Microsoft Jenny', 'Karen']
function voice() {
  const english = (synth?.getVoices() ?? []).filter(v => v.lang.replace('_', '-').startsWith('en'))
  for (const name of PREFERRED) {
    const v = english.find(x => x.name.includes(name))
    if (v) return v
  }
  return english.find(v => v.lang.includes('US')) ?? english[0] ?? null
}

let unlocked = false
/** Call from a touch. */
export function unlockSpeech() {
  if (unlocked) return
  unlocked = true
  if (synth) {
    const u = new SpeechSynthesisUtterance(' ')
    u.volume = 0
    synth.speak(u)
  }
  if (player) { player.src = SILENCE; player.play().catch(() => {}) }
}

function playBlob(blob: Blob, signal: AbortSignal) {
  return new Promise<void>(resolve => {
    if (!player) return resolve()
    const url = URL.createObjectURL(blob)
    const done = () => { player.pause(); player.onended = player.onerror = null; URL.revokeObjectURL(url); resolve() }
    player.onended = player.onerror = done
    signal.addEventListener('abort', done, { once: true })
    player.src = url
    player.volume = getProgress().settings.voiceVolume
    player.play().catch(done)
  })
}

// Chrome can lose an utterance, and its end event, if nothing holds on to it.
let speakingNow: SpeechSynthesisUtterance | null = null

function synthesize(text: string, signal: AbortSignal) {
  return new Promise<void>(resolve => {
    // Reading time at a toddler's pace, also used when the device has no voice.
    const words = text.split(/\s+/).length
    const pace = 900 + words * 480
    let limit: ReturnType<typeof setTimeout>, startCheck: ReturnType<typeof setTimeout>
    let finished = false
    const done = () => { finished = true; clearTimeout(limit); clearTimeout(startCheck); resolve() }
    signal.addEventListener('abort', () => { if (!finished) { synth?.cancel(); done() } }, { once: true })
    const v = voice()
    if (!synth || !v) { limit = setTimeout(done, pace); return }

    const attempt = (retry: boolean) => {
      const u = speakingNow = new SpeechSynthesisUtterance(text.replace(/\bROAR\b/g, 'roar'))
      u.voice = v
      u.lang = v.lang
      u.rate = 0.85
      u.pitch = 1.1
      u.volume = getProgress().settings.voiceVolume
      const mine = () => speakingNow === u && !finished
      u.onstart = () => { if (mine()) { clearTimeout(startCheck); clearTimeout(limit); limit = setTimeout(done, 2500 + words * 700) } }
      u.onend = u.onerror = () => { if (mine()) done() }
      // Device voices sometimes stall. Try once more, then let her move on with the picture and caption.
      startCheck = setTimeout(() => {
        synth.cancel()
        if (retry) startCheck = setTimeout(() => attempt(false), 120)
        else done()
      }, 2500)
      synth.speak(u)
    }
    // Speaking in the same moment as a cancel can swallow the new line, so leave a short gap.
    if (synth.speaking || synth.pending) { synth.cancel(); startCheck = setTimeout(() => attempt(true), 120) }
    else attempt(true)
  })
}

export async function say(text: string, lessonId: string, signal: AbortSignal) {
  const blob = await getLine(lessonId, text)
  if (signal.aborted) return
  await (blob ? playBlob(blob, signal) : synthesize(text, signal))
}

export const wait = (ms: number, signal: AbortSignal) => new Promise<void>(resolve => {
  const t = setTimeout(resolve, ms)
  signal.addEventListener('abort', () => { clearTimeout(t); resolve() }, { once: true })
})
