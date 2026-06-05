const PALETTES = [
  'bg-primary text-primary-foreground',
  'bg-accent text-accent-foreground',
  'bg-secondary text-accent',
  'bg-muted text-foreground',
];

export default function UserAvatar({ index = 0, className = '', name }) {
  const palette = PALETTES[index % PALETTES.length];
  const initial = (name?.trim()?.[0] ?? 'U').toUpperCase();

  return (
    <div
      className={`flex items-center justify-center font-headings font-bold text-xs ${palette} ${className}`}
    >
      {initial}
    </div>
  );
}
