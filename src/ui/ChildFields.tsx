import { today, type Progress } from '../lib/progress'

type Child = Progress['child']
export function ChildFields({ child, onChange }: { child: Child; onChange: (c: Child) => void }) {
  return (
    <div className="fields">
      <label>First name<input type="text" autoComplete="off" maxLength={40} value={child.name} onChange={e => onChange({ ...child, name: e.target.value })} /></label>
      <label>Birthday<input type="date" max={today()} value={child.birthdate} onChange={e => onChange({ ...child, birthdate: e.target.value })} /></label>
    </div>
  )
}
