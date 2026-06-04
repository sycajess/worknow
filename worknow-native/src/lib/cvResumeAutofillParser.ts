/** Heuristic parsing of CV plain text into onboarding fields (Flutter parity). */

export type CvResumeAutofillResult = {
  firstName?: string;
  middleName?: string;
  lastName?: string;
  location?: string;
  availability?: string;
  matchedSuggestedSkills: string[];
  extraSkillPhrases: string[];
};

const emailRe = /[\w.+-]+@[\w-]+\.[\w.-]+/i;
const ukPostcodeRe = /\b([A-Z]{1,2}\d[A-Z\d]?\s*\d[A-Z]{2})\b/i;

export function parseCvResumeAutofill(
  rawText: string,
  suggestedSkills: string[],
): CvResumeAutofillResult {
  const text = rawText.replace(/\r\n/g, '\n').replace(/\r/g, '\n').trim();
  if (!text) {
    return { matchedSuggestedSkills: [], extraSkillPhrases: [] };
  }

  const lines = text
    .split('\n')
    .map((l) => l.trim())
    .filter((l) => l.length > 0);

  let firstName: string | undefined;
  let middleName: string | undefined;
  let lastName: string | undefined;

  const labeled = parseLabeledName(lines);
  if (labeled) {
    firstName = labeled.firstName;
    middleName = labeled.middleName;
    lastName = labeled.lastName;
  } else {
    const candidate = guessNameFromHeader(lines);
    if (candidate) {
      firstName = candidate.firstName;
      middleName = candidate.middleName;
      lastName = candidate.lastName;
    }
  }

  const location = parseLocation(lines, text);
  const availability = parseAvailability(lines, text);
  const lower = text.toLowerCase();
  const matched: string[] = [];
  for (const s of suggestedSkills) {
    if (!s.trim()) continue;
    if (lower.includes(s.toLowerCase())) matched.push(s);
  }
  const extras = extractSkillPhrases(lines, suggestedSkills);

  return {
    firstName: capWords(firstName),
    middleName: capWords(middleName),
    lastName: capWords(lastName),
    location: location ?? undefined,
    availability: availability ?? undefined,
    matchedSuggestedSkills: matched,
    extraSkillPhrases: extras,
  };
}

function parseLabeledName(lines: string[]): {
  firstName: string;
  middleName?: string;
  lastName: string;
} | null {
  const patterns = [/^(?:full\s*name|name|applicant)\s*[:#\-]\s*(.+)$/i];
  for (const line of lines.slice(0, 40)) {
    for (const p of patterns) {
      const m = p.exec(line);
      if (!m) continue;
      const rest = m[1]?.trim();
      if (!rest) continue;
      const parts = rest.split(/\s+/).filter(Boolean);
      if (parts.length < 2) continue;
      return splitNameParts(parts);
    }
  }
  return null;
}

function guessNameFromHeader(lines: string[]): {
  firstName: string;
  middleName?: string;
  lastName: string;
} | null {
  for (const line of lines.slice(0, 12)) {
    if (emailRe.test(line)) continue;
    if (line.includes('@')) continue;
    if (/\d{3}[-.\s]?\d{3}[-.\s]?\d{4}/.test(line)) continue;
    const parts = line.split(/\s+/).filter(Boolean);
    if (parts.length < 2 || parts.length > 5) continue;
    if (!parts.every(looksLikeNameToken)) continue;
    return splitNameParts(parts);
  }
  const firstLine = lines[0] ?? '';
  if (firstLine.length > 60) return null;
  if (!looksLikeNameLine(firstLine)) return null;
  const parts = firstLine.split(/\s+/).filter(Boolean);
  if (parts.length < 2) return null;
  return splitNameParts(parts);
}

function looksLikeNameToken(w: string): boolean {
  const t = w.replace(/[-']/g, '');
  if (t.length < 2 || t.length > 24) return false;
  return /^[A-Za-z]+$/.test(t);
}

function looksLikeNameLine(line: string): boolean {
  const parts = line.split(/\s+/).filter((p) => p.length > 0);
  if (parts.length < 2 || parts.length > 5) return false;
  return parts.every(looksLikeNameToken);
}

function splitNameParts(parts: string[]): {
  firstName: string;
  middleName?: string;
  lastName: string;
} {
  if (parts.length === 2) {
    return { firstName: parts[0]!, lastName: parts[1]! };
  }
  if (parts.length === 3) {
    return { firstName: parts[0]!, middleName: parts[1], lastName: parts[2]! };
  }
  const last = parts[parts.length - 1]!;
  const first = parts[0]!;
  const middle = parts.slice(1, parts.length - 1).join(' ');
  return { firstName: first, middleName: middle || undefined, lastName: last };
}

function parseLocation(lines: string[], fullText: string): string | null {
  const header = /^(?:location|address|based\s*in|city|town)\s*[:#\-]\s*(.+)$/i;
  for (const line of lines.slice(0, 50)) {
    const m = header.exec(line);
    if (m) {
      const v = m[1]?.trim();
      if (v && v.length >= 2 && v.length < 120) return v;
    }
  }
  const pc = ukPostcodeRe.exec(fullText);
  if (pc) {
    const idx = pc.index;
    const start = Math.max(0, idx - 40);
    const slice = fullText.substring(start, idx).trim();
    const tail = slice.split(/[\n,;]/).pop()?.trim() ?? '';
    if (tail.length >= 2 && tail.length < 80) return tail;
    return pc[1] ?? null;
  }
  return null;
}

function parseAvailability(lines: string[], fullText: string): string | null {
  const header = /^(?:availability|hours|schedule|notice\s*period)\s*[:#\-]\s*(.+)$/i;
  for (const line of lines.slice(0, 60)) {
    const m = header.exec(line);
    if (m) {
      const v = m[1]?.trim();
      if (v && v.length >= 2 && v.length < 200) return v;
    }
  }
  const keywords = [
    'full-time',
    'full time',
    'part-time',
    'part time',
    'casual',
    'evenings',
    'weekends',
    'weekdays',
    'flexible',
    'immediate',
    'shift',
  ];
  const lower = fullText.toLowerCase();
  const hits: string[] = [];
  for (const k of keywords) {
    if (lower.includes(k)) hits.push(k);
  }
  if (hits.length === 0) return null;
  return hits.map((s) => s.charAt(0).toUpperCase() + s.slice(1)).join(', ');
}

function extractSkillPhrases(lines: string[], suggested: string[]): string[] {
  const headers = ['skills', 'technical skills', 'core competencies', 'key skills', 'expertise'];
  let capture = false;
  const buf: string[] = [];
  for (const line of lines) {
    const lower = line.toLowerCase();
    if (!capture) {
      for (const h of headers) {
        if (!lower.startsWith(h)) continue;
        capture = true;
        const colon = line.indexOf(':');
        let rest: string;
        if (colon >= 0 && colon < line.length - 1) {
          rest = line.substring(colon + 1).trim();
        } else {
          rest = line.substring(h.length).trim().replace(/^[:#\-–—\s]+/, '');
        }
        if (rest) buf.push(rest);
        break;
      }
      continue;
    }
    if (isSectionBreak(line)) break;
    buf.push(line);
  }
  if (buf.length === 0) return [];

  const joined = buf.join(' ');
  const pieces = joined
    .split(/[,•·|;\n\-]+/)
    .map((s) => s.trim())
    .filter((s) => s.length >= 2 && s.length <= 48);

  const suggestedLower = new Set(suggested.map((s) => s.toLowerCase()));
  const out: string[] = [];
  for (const p of pieces) {
    const pl = p.toLowerCase();
    if (suggestedLower.has(pl)) continue;
    if (/^\d/.test(p)) continue;
    if (out.length >= 8) break;
    if (!out.some((e) => e.toLowerCase() === pl)) out.push(p);
  }
  return out;
}

function isSectionBreak(line: string): boolean {
  const lower = line.toLowerCase();
  return (
    lower.startsWith('experience') ||
    lower.startsWith('employment') ||
    lower.startsWith('work history') ||
    lower.startsWith('education') ||
    lower.startsWith('references')
  );
}

function capWords(s: string | undefined): string | undefined {
  if (!s) return undefined;
  const t = s.trim();
  if (!t) return undefined;
  return t
    .split(/\s+/)
    .map((w) => {
      if (!w) return w;
      const lower = w.toLowerCase();
      return lower.charAt(0).toUpperCase() + lower.slice(1);
    })
    .join(' ');
}
