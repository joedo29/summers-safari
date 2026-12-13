/** A parent's own voice, kept only on this device in IndexedDB. */
import { openDB } from 'idb'

const db = () => openDB('summers-safari-voices', 1, { upgrade: d => { d.createObjectStore('lines') } })
const key = (lessonId: string, line: string) => `${lessonId}|${line}`

// Buffers rather than Blobs: older Safari versions lose Blobs stored in IndexedDB.
interface Saved { data: ArrayBuffer; type: string }

export async function saveLine(lessonId: string, line: string, blob: Blob) {
  await (await db()).put('lines', { data: await blob.arrayBuffer(), type: blob.type } satisfies Saved, key(lessonId, line))
}
export async function getLine(lessonId: string, line: string): Promise<Blob | null> {
  try {
    const s: Saved | undefined = await (await db()).get('lines', key(lessonId, line))
    return s ? new Blob([s.data], { type: s.type }) : null
  } catch { return null }
}
export const deleteLine = async (lessonId: string, line: string) => (await db()).delete('lines', key(lessonId, line))
export async function recordedLines(lessonId: string): Promise<Set<string>> {
  try {
    const all = await (await db()).getAllKeys('lines')
    return new Set(all.map(String).filter(k => k.startsWith(`${lessonId}|`)).map(k => k.slice(lessonId.length + 1)))
  } catch { return new Set() }
}
export const deleteAllLines = async () => (await db()).clear('lines')
