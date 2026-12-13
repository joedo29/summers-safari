const P = { fill: 'none', stroke: 'currentColor', strokeWidth: 3.2, strokeLinecap: 'round', strokeLinejoin: 'round' } as const
const I = ({ d }: { d: string }) => <svg viewBox="0 0 32 32" aria-hidden="true" className="icon"><path d={d} {...P} /></svg>

export const ArrowIcon = () => <I d="M5 16h21M17 7l9 9-9 9" />
export const HomeIcon = () => <I d="M5 15L16 5l11 10M8 13v13h16V13M13 26v-7h6v7" />
export const CheckIcon = () => <I d="M6 17l7 7L26 9" />
export const MusicIcon = ({ off }: { off?: boolean }) => <I d={`M12 24V8l13-3v16M12 24a3.5 3.5 0 1 1-7 0 3.5 3.5 0 0 1 7 0zM25 21a3.5 3.5 0 1 1-7 0 3.5 3.5 0 0 1 7 0z${off ? 'M4 4l24 24' : ''}`} />
export const ParentIcon = () => <I d="M16 14a5 5 0 1 0 0-10 5 5 0 0 0 0 10zM6 28c0-7 4-10 10-10s10 3 10 10" />
export const CloseIcon = () => <I d="M8 8l16 16M24 8L8 24" />
export const PlayIcon = () => <svg viewBox="0 0 32 32" aria-hidden="true" className="icon"><path d="M10 6.5v19a1.5 1.5 0 0 0 2.3 1.3l15-9.5a1.5 1.5 0 0 0 0-2.6l-15-9.5A1.5 1.5 0 0 0 10 6.5z" fill="currentColor" /></svg>
export const PawIcon = () => <svg viewBox="0 0 32 32" aria-hidden="true" className="icon"><g fill="currentColor"><ellipse cx="7" cy="14" rx="3" ry="4" /><ellipse cx="13" cy="8" rx="3" ry="4" /><ellipse cx="20" cy="8" rx="3" ry="4" /><ellipse cx="26" cy="14" rx="3" ry="4" /><path d="M16.5 15c-5 0-9 5-8 9 .8 3 4.500 2 8 2s7.200 1 8-2c1-4-3-9-8-9z" /></g></svg>
export const TrailIcon = () => <I d="M3 8l9-3 8 3 9-3v19l-9 3-8-3-9 3zM12 5v19M20 8v19" />
