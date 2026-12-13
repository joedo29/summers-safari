export type PipMood = 'happy' | 'cheer' | 'asleep' | 'mad'

/** Pip: an original cartoon shark in a safari hat, riding in a water tub on wheels. */
export function Pip({ mood = 'happy', className = '' }: { mood?: PipMood; className?: string }) {
  const asleep = mood === 'asleep'
  const fin = mood === 'cheer' ? 'rotate(-48 62 158)' : ''
  const fin2 = mood === 'cheer' ? 'rotate(48 178 158)' : ''
  return (
    <svg viewBox="0 0 240 280" className={`pip pip-${mood} ${className}`} role="img" aria-label="Pip the shark">
      <g className="pip-body">
        <path d="M176 96c26-16 42-12 46-8-12 10-16 28-18 48z" fill="#2f6f93" />
        <path d="M120 44c-48 0-72 40-72 92v84h144v-84c0-52-24-92-72-92z" fill="#4b93b8" />
        <path d="M120 112c-34 0-50 22-50 54v54h100v-54c0-32-16-54-50-54z" fill="#f4fbff" />
        <g stroke="#2f6f93" strokeWidth="5" strokeLinecap="round" fill="none">
          <path d="M56 150c5 5 5 13 0 18M66 148c5 6 5 16 0 22M184 150c-5 5-5 13 0 18M174 148c-5 6-5 16 0 22" />
        </g>
        <path d="M58 172c-26 2-38 16-42 30 18 4 36 0 46-10z" fill="#3b82a7" transform={fin} />
        <path d="M182 172c26 2 38 16 42 30-18 4-36 0-46-10z" fill="#3b82a7" transform={fin2} />
        {asleep ? (
          <g stroke="#10304a" strokeWidth="6" strokeLinecap="round" fill="none">
            <path d="M74 112c6 7 18 7 24 0M142 112c6 7 18 7 24 0" />
          </g>
        ) : (
          <g className="pip-eyes">
            <circle cx="86" cy="108" r="15" fill="#fff" /><circle cx="154" cy="108" r="15" fill="#fff" />
            <circle cx="88" cy="110" r="9" fill="#10304a" /><circle cx="152" cy="110" r="9" fill="#10304a" />
            <circle cx="91" cy="106" r="3" fill="#fff" /><circle cx="155" cy="106" r="3" fill="#fff" />
          </g>
        )}
        <circle cx="72" cy="134" r="9" fill="#ff9d85" opacity=".75" /><circle cx="168" cy="134" r="9" fill="#ff9d85" opacity=".75" />
        {mood === 'mad' && <path d="M66 84l34 13M174 84l-34 13" stroke="#10304a" strokeWidth="9" strokeLinecap="round" />}
        {mood === 'mad' ? (
          <path d="M96 158c10-16 38-16 48 0" stroke="#a52f3c" strokeWidth="8" strokeLinecap="round" fill="none" />
        ) : asleep ? (
          <path d="M108 148c6 5 18 5 24 0" stroke="#10304a" strokeWidth="5" strokeLinecap="round" fill="none" />
        ) : (
          <g>
            <path d="M90 138c14 8 46 8 60 0 0 24-14 36-30 36s-30-12-30-36z" fill="#a52f3c" />
            <path d="M96 141l7 9 7-7 10 9 10-9 7 7 7-9c-14 5-34 5-48 0z" fill="#fff" />
            <path d="M104 166c8-8 24-8 32 0-9 10-23 10-32 0z" fill="#ff8c8c" />
          </g>
        )}
        <path d="M44 72c30-16 122-16 152 0 8 5 4 14-6 14H50c-10 0-14-9-6-14z" fill="#c98b3c" />
        <path d="M76 66c2-34 22-46 44-46s42 12 44 46c-26-7-62-7-88 0z" fill="#e0a552" />
        <path d="M76 66c26-8 62-8 88 0l-1-12c-26-7-60-7-86 0z" fill="#8a3d1f" />
      </g>
      <path d="M22 204h196l-16 52c-2 6-6 8-12 8H50c-6 0-10-2-12-8z" fill="#e2483a" />
      <path d="M28 224h184l-5 14H33z" fill="#ffd45e" />
      <path d="M18 202c14-12 26 4 40-4s24 6 40-1 26 7 42 0 26 6 40 0 28-5 42 5v10H18z" fill="#8fdcf2" />
      <g fill="#10304a"><circle cx="66" cy="262" r="16" /><circle cx="174" cy="262" r="16" /></g>
      <g fill="#ffd45e"><circle cx="66" cy="262" r="6" /><circle cx="174" cy="262" r="6" /></g>
    </svg>
  )
}
