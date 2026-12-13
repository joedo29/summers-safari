import type { ReactNode } from 'react'

const INK = '#10304a'
const Svg = ({ children, box = '0 0 200 200', bg = '#dff3fb' }: { children: ReactNode; box?: string; bg?: string }) => (
  <svg viewBox={box} aria-hidden="true" preserveAspectRatio="xMidYMid slice"><rect x="-200" y="-200" width="900" height="900" fill={bg} />{children}</svg>
)
const Ball = ({ x, y, r, c = '#2b7fd6' }: { x: number; y: number; r: number; c?: string }) => (
  <g transform={`translate(${x} ${y}) scale(${r / 50})`}>
    <circle r="50" fill={c} />
    <path d="M-48-14C-20-30 20-30 48-14M-48 14C-20 30 20 30 48 14" stroke="#fff" strokeWidth="9" fill="none" />
    <circle cx="-17" cy="-29" r="7" fill="#fff" opacity=".8" />
  </g>
)

type Mood = 'happy' | 'sleepy' | 'crying'
const SKIN = '#b9754a', HAIR = '#3a2018'

/** A head centred on 0,0, about 150 wide. */
function Head({ mood = 'happy', baby = false, skin = SKIN, hair = HAIR }: { mood?: Mood; baby?: boolean; skin?: string; hair?: string }) {
  return (
    <g>
      {!baby && <path d="M-68-8c-8-60 30-78 68-78s76 18 68 78c8 22 2 40-8 48H-60c-10-8-16-26-8-48z" fill={hair} />}
      <circle cx="-66" cy="8" r="15" fill={skin} /><circle cx="66" cy="8" r="15" fill={skin} />
      <path d="M-70 4q6 4 4 12M70 4q-6 4-4 12" stroke="#7c4629" strokeWidth="4" fill="none" strokeLinecap="round" />
      <ellipse rx="64" ry="66" fill={skin} />
      {baby ? <path d="M-6-64c0-18 20-18 16-4" stroke={hair} strokeWidth="7" fill="none" strokeLinecap="round" />
        : <path d="M-62-20c4-40 34-48 62-48s58 8 62 48c-30-6-44-16-52-28-14 18-40 28-72 28z" fill={hair} />}
      {mood === 'happy' && <g><g fill="#fff"><ellipse cx="-25" cy="-4" rx="12" ry="13" /><ellipse cx="25" cy="-4" rx="12" ry="13" /></g>
        <g fill={INK}><circle cx="-24" cy="-3" r="8" /><circle cx="24" cy="-3" r="8" /></g><g fill="#fff"><circle cx="-21" cy="-6" r="3" /><circle cx="27" cy="-6" r="3" /></g></g>}
      {mood === 'sleepy' && <path d="M-37-2c6 8 18 8 24 0M13-2c6 8 18 8 24 0" stroke={INK} strokeWidth="6" fill="none" strokeLinecap="round" />}
      {mood === 'crying' && <g><path d="M-38-4l24-9M38-4l-24-9" stroke={INK} strokeWidth="6" strokeLinecap="round" /><path d="M-28 6c-12 18-8 28 0 28s12-10 0-28zM28 6c-12 18-8 28 0 28s12-10 0-28z" fill="#4fb7ea" /></g>}
      <path d="M-7 14c0 10 14 10 14 0" stroke="#7c4629" strokeWidth="5" fill="none" strokeLinecap="round" />
      {mood === 'happy' && <path d="M-25 29h50c-2 18-12 25-25 25s-23-7-25-25z" fill="#8d2531" />}
      {mood === 'happy' && <path d="M-22 29h44l-2 7h-40z" fill="#fff" />}
      {mood === 'sleepy' && <ellipse cy="39" rx="8" ry="6" fill="#8d2531" />}
      {mood === 'crying' && <path d="M-20 50c4-22 36-22 40 0z" fill="#8d2531" />}
    </g>
  )
}

/** Full child, head to feet, in a 300 x 400 space. */
function Child({ pose = 'stand', shirt = '#ffb71b' }: { pose?: 'stand' | 'run' | 'walk' | 'jump'; shirt?: string }) {
  const legs = { stand: ['M128 268L128 350', 'M172 268L172 350'], walk: ['M132 268L108 348', 'M168 268L192 346'], run: ['M132 268L86 320L60 300', 'M168 268L206 310L196 356'], jump: ['M132 268L98 308L116 342', 'M168 268L202 308L184 342'] }[pose]
  const arms = { stand: ['M112 200L70 260', 'M188 200L230 260'], walk: ['M112 200L80 250', 'M188 200L222 246'], run: ['M112 200L66 226L86 188', 'M188 200L230 224L246 184'], jump: ['M112 200L62 140', 'M188 200L238 140'] }[pose]
  const end = (p: string) => p.split('L').pop()!.split(' ').map(Number)
  return (
    <g strokeLinecap="round" strokeLinejoin="round" fill="none">
      {legs.map(d => <path key={d} d={d} stroke="#1d5fa8" strokeWidth="32" />)}
      {legs.map((d, i) => { const [x, y] = end(d); return <g key={d} fill={SKIN}><ellipse cx={x + (i ? 8 : -8)} cy={y + 14} rx="27" ry="15" />{[0, 1, 2, 3].map(t => <circle key={t} cx={x + (i ? 1 : -1) * (12 + t * 7)} cy={y + 20 - t * 1.5} r="5" stroke="#7c4629" strokeWidth="1.5" />)}</g> })}
      {arms.map(d => <path key={d} d={d} stroke={SKIN} strokeWidth="24" />)}
      {arms.map((d, i) => { const [x, y] = end(d); return <g key={d} stroke={SKIN} strokeWidth="10"><circle cx={x} cy={y} r="15" fill={SKIN} stroke="none" />{[-26, 0, 26].map(a => <path key={a} d={`M${x} ${y}l0 24`} transform={`rotate(${(i ? -20 : 20) + a + (pose === 'jump' ? 180 : 0)} ${x} ${y})`} />)}</g> })}
      <path d="M112 186h76l10 94H102z" fill={shirt} stroke={shirt} strokeWidth="14" />
      <g transform="translate(150 104)"><Head /></g>
    </g>
  )
}

/** Where each part sits in the child drawing, as a percentage of its 300 x 400 box. */
export const CHILD_PARTS: Record<string, { x: number; y: number; w: number; h: number }> = {
  'baby-eyes': { x: 50, y: 24.5, w: 34, h: 13 },
  'baby-nose': { x: 50, y: 30.5, w: 22, h: 14 },
  'baby-mouth': { x: 50, y: 36.5, w: 28, h: 14 },
  'baby-ears': { x: 72, y: 28, w: 22, h: 16 },
  'baby-hand': { x: 76.5, y: 67, w: 24, h: 17 },
  'baby-foot': { x: 59, y: 91, w: 30, h: 16 },
}

const Fruit = { apple: '#e02f2f', leaf: '#2f9b46' }
const leaf = (s = 1) => <g transform={`translate(100 100) rotate(-35) scale(${s})`}><path d="M-80 0C-40-52 40-52 80 0 40 52-40 52-80 0z" fill={Fruit.leaf} /><path d="M-104 0H66M-40 0l26-26M-40 0l26 26M0 0l24-24M0 0l24 24" stroke="#d6f5c8" strokeWidth="6" fill="none" strokeLinecap="round" /></g>

export const DRAWINGS: Record<string, () => ReactNode> = {
  ball: () => <Svg><Ball x={100} y={104} r={66} /></Svg>,
  'one-ball': () => <Svg><Ball x={100} y={104} r={44} /></Svg>,
  'two-balls': () => <Svg><Ball x={54} y={104} r={38} /><Ball x={146} y={104} r={38} /></Svg>,
  'many-balls': () => <Svg>{[[40, 44], [100, 38], [160, 46], [34, 102], [94, 98], [156, 106], [52, 160], [114, 158], [170, 164]].map(([x, y]) => <Ball key={x} x={x} y={y} r={25} />)}</Svg>,
  'big-ball': () => <Svg><Ball x={100} y={100} r={88} /></Svg>,
  'small-ball': () => <Svg><Ball x={100} y={104} r={21} /></Svg>,
  'red-ball': () => <Svg><Ball x={100} y={104} r={64} c="#e02f2f" /></Svg>,
  cup: () => <Svg bg="#fff1c9"><path d="M140 76h14c34 0 34 56 0 56h-18" stroke="#178a6d" strokeWidth="15" fill="none" /><path d="M44 52h102l-11 102c-1 8-6 12-14 12H69c-8 0-13-4-14-12z" fill="#1fa884" /><ellipse cx="95" cy="54" rx="51" ry="12" fill="#0f6e56" /></Svg>,
  shoe: () => <Svg bg="#fff1c9"><path d="M30 70c20 10 42 8 56-6 14 30 38 40 66 44 22 4 30 16 28 36H30z" fill="#7a4fd0" /><path d="M24 142h158c2 14-4 20-14 20H38c-10 0-16-6-14-20z" fill="#fff" stroke="#c9c2dd" strokeWidth="3" /><path d="M84 88l24-14M98 104l22-16M114 116l20-17" stroke="#fff" strokeWidth="8" strokeLinecap="round" /></Svg>,
  'red-apple': () => <Svg><path d="M100 62c-20-16-66-10-66 42 0 44 30 72 50 72 8 0 10-4 16-4s8 4 16 4c20 0 50-28 50-72 0-52-46-58-66-42z" fill={Fruit.apple} /><path d="M100 64c0-18 4-28 12-36" stroke="#6b3f1d" strokeWidth="9" fill="none" strokeLinecap="round" /><path d="M112 46c10-20 32-20 42-16-6 18-24 24-42 16z" fill={Fruit.leaf} /><path d="M56 88c4-12 12-16 20-16" stroke="#fff" strokeWidth="8" fill="none" strokeLinecap="round" opacity=".7" /></Svg>,
  'yellow-banana': () => <Svg><path d="M46 40c-6 70 30 124 108 120 14-2 16-14 4-18C108 130 84 96 70 38c-4-10-22-8-24 2z" fill="#ffd21f" /><path d="M62 44c10 56 36 92 88 106" stroke="#d99a00" strokeWidth="5" fill="none" /><path d="M46 42l-2-16h18l6 14z" fill="#7b5a14" /><path d="M156 142c12 4 10 16-2 18z" fill="#7b5a14" /></Svg>,
  'orange-carrot': () => <Svg><g transform="rotate(38 100 100)"><path d="M100 56c-12-34-34-34-42-26M100 56c0-38 4-48 8-52M100 56c14-30 34-32 42-20" stroke={Fruit.leaf} strokeWidth="13" fill="none" strokeLinecap="round" /><path d="M66 70c8-20 60-20 68 0 4 40-18 112-34 122-16-10-38-82-34-122z" fill="#f57c14" /><path d="M72 94h22M108 112h18M82 134h18" stroke="#b94f00" strokeWidth="6" strokeLinecap="round" /></g></Svg>,
  'green-leaf': () => <Svg bg="#fff1c9">{leaf()}</Svg>,
  'green-grass': () => <Svg>{[10, 34, 58, 82, 106, 130, 154, 178].map((x, i) => <path key={x} d={`M${x - 12} 205C${x - 6} 150 ${x} ${90 + (i % 3) * 18} ${x + 12} ${64 + (i % 3) * 22}c2 50 4 90 10 141z`} fill={i % 2 ? '#2f9b46' : '#47b85a'} />)}</Svg>,
  'one-tree': () => <Svg><rect x="-10" y="168" width="220" height="50" fill="#8fd07a" /><path d="M88 178l5-66h14l5 66z" fill="#7a4a24" /><circle cx="100" cy="72" r="46" fill="#2f9b46" /><circle cx="66" cy="94" r="30" fill="#38a850" /><circle cx="134" cy="94" r="30" fill="#38a850" /></Svg>,
  'one-sun': () => <Svg bg="#9fdcf5">{Array.from({ length: 12 }, (_, i) => <path key={i} d="M100 18v22" stroke="#ffb71b" strokeWidth="12" strokeLinecap="round" transform={`rotate(${i * 30} 100 100)`} />)}<circle cx="100" cy="100" r="48" fill="#ffd21f" /></Svg>,
  'big-truck': () => <Svg><rect x="-10" y="160" width="220" height="50" fill="#8a97a5" /><path d="M8 58h112v92H8z" fill="#e2483a" /><path d="M124 82h38l28 34v34h-66z" fill="#ffb71b" /><path d="M134 92h24l18 24h-42z" fill="#c9efff" />{[42, 88, 158].map(x => <g key={x}><circle cx={x} cy="154" r="20" fill={INK} /><circle cx={x} cy="154" r="8" fill="#fff" /></g>)}</Svg>,
  'happy-child': () => <Svg bg="#ffe9a8"><g transform="translate(100 112)"><Head /></g></Svg>,
  'sleepy-child': () => <Svg bg="#cbd5f5"><g transform="translate(100 112)"><Head mood="sleepy" /></g></Svg>,
  'happy-baby': () => <Svg bg="#ffe9a8"><g transform="translate(100 108)"><Head baby skin="#e8b48c" hair="#8a5a2b" /></g></Svg>,
  'crying-baby': () => <Svg><g transform="translate(100 108)"><Head baby mood="crying" skin="#e8b48c" hair="#8a5a2b" /></g></Svg>,
  'happy-child-hug': () => <Svg bg="#ffe9a8"><path d="M30 210c0-60 30-80 62-80s60 20 60 80z" fill="#1f8f6b" /><path d="M96 210c0-40 18-56 44-56s44 16 44 56z" fill="#ffb71b" /><g transform="translate(74 78) scale(.8)"><Head skin="#8f5532" hair="#1d1310" /></g><g transform="translate(136 118) scale(.62)"><Head skin="#8f5532" hair="#1d1310" /></g><path d="M40 168c30 26 80 30 122 8" stroke="#1f8f6b" strokeWidth="24" fill="none" strokeLinecap="round" /></Svg>,
  'child-scene': () => <Svg box="0 0 300 400" bg="#fff1c9"><Child /></Svg>,
  'child-running': () => <Svg box="-30 0 360 400"><Child pose="run" shirt="#e2483a" /></Svg>,
  'child-jumping': () => <Svg box="-40 -20 380 440" bg="#d8f5d0"><ellipse cx="150" cy="404" rx="70" ry="10" fill="#7fbf74" /><g className="hop"><Child pose="jump" /></g></Svg>,
  'child-walking': () => <Svg box="0 0 420 400" bg="#d8f5d0"><g transform="translate(150 0)"><Child pose="walk" shirt="#1f8f6b" /></g><g transform="translate(-12 150) scale(.62)"><Child pose="walk" /></g></Svg>,
  'baby-eyes': () => <Svg box="108 48 84 84" bg="#fff1c9"><Child /></Svg>,
  'baby-nose': () => <Svg box="126 86 48 47" bg="#fff1c9"><Child /></Svg>,
  'baby-mouth': () => <Svg box="104 108 92 70" bg="#fff1c9"><Child /></Svg>,
  'baby-ears': () => <Svg box="176 72 84 78" bg="#fff1c9"><Child /></Svg>,
  'baby-hand': () => <Svg box="184 222 90 84" bg="#fff1c9"><Child /></Svg>,
  'baby-foot': () => <Svg box="78 268 144 144" bg="#fff1c9"><Child /></Svg>,
  'baby-foot-pair': () => <Svg box="78 268 144 144" bg="#fff1c9"><Child /></Svg>,
}
