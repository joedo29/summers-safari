import { useCallback, useEffect, useRef, useState, useSyncExternalStore } from 'react'
import { playSound, stopMusic } from '../lib/audio'
import { getProgress, subscribe } from '../lib/progress'
import { say } from '../lib/speech'

export const useProgress = () => useSyncExternalStore(subscribe, getProgress)

export interface Line { text: string; from: string; sound?: string }

/**
 * Speaks one line at a time. A new line cuts off the last one, and music is always
 * stopped first, so nothing ever plays under the teaching voice.
 */
export function useVoice() {
  const current = useRef<AbortController | null>(null)
  const [speaking, setSpeaking] = useState(false)

  const stop = useCallback(() => { current.current?.abort(); current.current = null; setSpeaking(false) }, [])
  /** Resolves true if the line finished, false if something cut it off. */
  const speak = useCallback(async (line: Line) => {
    current.current?.abort()
    const mine = current.current = new AbortController()
    stopMusic()
    setSpeaking(true)
    await say(line.text, line.from, mine.signal)
    if (line.sound && !mine.signal.aborted) await playSound(line.sound, mine.signal)
    if (mine.signal.aborted) return false
    setSpeaking(false)
    return true
  }, [])
  useEffect(() => stop, [stop])
  return { speak, stop, speaking }
}
