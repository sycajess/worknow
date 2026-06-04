import bundled from '../../assets/data/hospitality_skills.json';

export type HospitalitySkill = {
  label: string;
  emoji: string;
};

export function displaySkillLabel(skill: HospitalitySkill): string {
  return `${skill.emoji} ${skill.label}`;
}

export function emojiForSkillLabel(label: string): string {
  const lower = label.toLowerCase();
  if (lower.includes('barista') || lower.includes('latte') || lower.includes('espresso')) return '☕';
  if (lower.includes('bartender') || lower.includes('cocktail') || lower.includes('mixology')) return '🍸';
  if (lower.includes('sommelier') || lower.includes('wine')) return '🍷';
  if (lower.includes('chef') || lower.includes('cook') || lower.includes('kitchen')) return '👨‍🍳';
  if (lower.includes('pastry')) return '🥐';
  if (lower.includes('waiter') || lower.includes('server') || lower.includes('dining')) return '🍽️';
  if (lower.includes('host')) return '👋';
  if (lower.includes('hotel') || lower.includes('reception') || lower.includes('concierge')) return '🏨';
  if (lower.includes('housekeep')) return '🛏️';
  if (lower.includes('event') || lower.includes('banquet') || lower.includes('catering')) return '🎉';
  if (lower.includes('pos') || lower.includes('cash')) return '💻';
  if (lower.includes('safety') || lower.includes('haccp')) return '🛡️';
  if (lower.includes('customer') || lower.includes('guest')) return '🤝';
  if (lower.includes('inventory') || lower.includes('stock')) return '📦';
  if (lower.includes('manager') || lower.includes('supervisor')) return '👔';
  if (lower.includes('reservation')) return '📅';
  if (lower.includes('spa') || lower.includes('wellness')) return '💆';
  return '✨';
}

export function parseSkillEntry(raw: unknown): HospitalitySkill | null {
  if (typeof raw === 'string') {
    const label = raw.trim();
    if (!label) return null;
    return { label, emoji: emojiForSkillLabel(label) };
  }
  if (raw && typeof raw === 'object' && 'label' in raw) {
    const label = String((raw as { label: string }).label).trim();
    if (!label) return null;
    const emoji = String((raw as { emoji?: string }).emoji ?? '').trim();
    return { label, emoji: emoji || emojiForSkillLabel(label) };
  }
  return null;
}

export const BUNDLED_HOSPITALITY_SKILLS: HospitalitySkill[] = (
  (bundled as { skills: unknown[] }).skills ?? []
)
  .map(parseSkillEntry)
  .filter((s): s is HospitalitySkill => s != null);

export function mergeSkillLists(remote: HospitalitySkill[]): HospitalitySkill[] {
  const seen = new Set<string>();
  const out: HospitalitySkill[] = [];
  for (const skill of [...remote, ...BUNDLED_HOSPITALITY_SKILLS]) {
    const key = skill.label.toLowerCase();
    if (seen.has(key)) continue;
    seen.add(key);
    out.push(skill);
  }
  out.sort((a, b) => a.label.localeCompare(b.label));
  return out;
}
