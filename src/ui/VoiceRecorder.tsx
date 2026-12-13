import { useEffect, useRef, useState } from 'react'
import { LESSONS, linesOf } from '../lib/lessons'
import { deleteLine, recordedLines, saveLine } from '../lib/recordings'
import { useVoice } from './hooks'

export function VoiceRecorder() {
  const [id, setId] = useState(LESSONS[0].id)
  const [saved, setSaved] = useState<Set<string>>(new Set())
  const [recording, setRecording] = useState<string | null>(null)
  const [problem, setProblem] = useState('')
  const recorder = useRef<MediaRecorder | null>(null)
  const { speak, stop } = useVoice()
  const lesson = LESSONS.find(l => l.id === id)!
  const lines = linesOf(lesson)
  const supported = typeof MediaRecorder !== 'undefined' && !!navigator.mediaDevices

  const refresh = (which = id) => recordedLines(which).then(setSaved)
  useEffect(() => {
    let off = false
    void recordedLines(id).then(s => { if (!off) setSaved(s) })
    return () => { off = true }
  }, [id])
  useEffect(() => () => { if (recorder.current?.state === 'recording') recorder.current.stop() }, [])

  async function record(line: string) {
    stop()
    setProblem('')
    try {
      const mic = await navigator.mediaDevices.getUserMedia({ audio: { echoCancellation: true, noiseSuppression: true } })
      const r = new MediaRecorder(mic), parts: Blob[] = []
      recorder.current = r
      r.ondataavailable = e => parts.push(e.data)
      r.onstop = async () => {
        mic.getTracks().forEach(t => t.stop())
        setRecording(null)
        try { await saveLine(id, line, new Blob(parts, { type: r.mimeType })); await refresh() }
        catch { setProblem('That recording could not be saved. The device may be out of space.') }
      }
      r.start()
      setRecording(line)
    } catch {
      setProblem('The microphone is not available. Allow it in your browser settings, then try again.')
    }
  }

  return (
    <section>
      <h2>Your own voice</h2>
      <p>Record any line and your child will hear you instead of the device voice. Lines you skip keep the device voice.</p>
      {!supported ? <p>This browser cannot record sound.</p> : <>
        <label>Lesson
          <select value={id} disabled={recording !== null} onChange={e => setId(e.target.value)}>
            {LESSONS.map(l => <option key={l.id} value={l.id}>Day {l.day}: {l.newItem?.label ?? 'Safari Day'}</option>)}
          </select>
        </label>
        <p className="hint">{lines.filter(l => saved.has(l)).length} of {lines.length} lines recorded</p>
        {problem && <p role="alert" className="safety">{problem}</p>}
        <ul className="lines">
          {lines.map(line => (
            <li key={line}>
              <p>{line}</p>
              <div className="row">
                {recording === line
                  ? <button className="danger" onClick={() => recorder.current?.stop()}>Stop</button>
                  : <button className="secondary" disabled={recording !== null} onClick={() => record(line)}>{saved.has(line) ? 'Record again' : 'Record'}</button>}
                <button className="secondary" disabled={recording !== null} onClick={() => speak({ text: line, from: id })}>Listen</button>
                {saved.has(line) && <button className="secondary" disabled={recording !== null} onClick={() => deleteLine(id, line).then(() => refresh())}>Delete</button>}
              </div>
            </li>
          ))}
        </ul>
      </>}
    </section>
  )
}
