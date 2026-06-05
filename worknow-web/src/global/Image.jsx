import { resolvePromptImage } from '@/config/screenImages';

const GRADIENTS = [
  'from-primary/40 via-card to-accent/30',
  'from-accent/30 via-card to-primary/40',
  'from-pink-light/30 via-muted to-cyan-glow/20',
  'from-muted via-card to-primary/25',
];

export default function Image({ src, prompt, className = '', ar = '16:9', alt = '' }) {
  const [w, h] = ar.split(':').map(Number);
  const resolved = src ? { src, objectPosition: 'center' } : resolvePromptImage(prompt);
  const gradient = GRADIENTS[(prompt?.length ?? 0) % GRADIENTS.length];

  if (resolved?.src) {
    return (
      <img
        src={resolved.src}
        alt={alt || prompt || 'WorkNow app screenshot'}
        className={`block w-full h-full object-cover ${className}`}
        style={{
          aspectRatio: `${w} / ${h}`,
          objectPosition: resolved.objectPosition,
        }}
        loading="lazy"
      />
    );
  }

  return (
    <div
      className={`relative overflow-hidden bg-muted ${className}`}
      style={{ aspectRatio: `${w} / ${h}` }}
      title={prompt}
      aria-hidden
    >
      <div className={`absolute inset-0 bg-gradient-to-br ${gradient}`} />
      <div className="absolute inset-0 opacity-20 bg-[radial-gradient(circle_at_30%_20%,white,transparent_55%)]" />
    </div>
  );
}
