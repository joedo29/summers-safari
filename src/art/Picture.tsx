import { DRAWINGS } from './drawings'
import { PHOTOS, photoUrl } from './pictures'
import { Pip } from './Pip'

const MOVES: Record<string, string> = { 'frog-jumping': 'hop', 'penguins-walking': 'waddle' }

export function Picture({ id, alt = '' }: { id: string; alt?: string }) {
  if (id === 'pip') return <span className="picture picture-pip"><Pip /></span>
  const photo = PHOTOS[id]
  const cls = `picture ${id === 'small-duck' ? 'picture-small' : ''} ${MOVES[id] ?? ''}`
  if (photo) return <span className={cls}><img src={photoUrl(id)} alt={alt} width="560" height="560" draggable={false} /></span>
  const draw = DRAWINGS[id]
  return <span className={cls} role={alt ? 'img' : undefined} aria-label={alt || undefined}>{draw?.()}</span>
}
