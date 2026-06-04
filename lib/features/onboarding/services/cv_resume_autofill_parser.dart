/// Heuristic parsing of CV plain text into onboarding fields.
/// Results are best-effort; the user should always review and edit.
class CvResumeAutofillResult {
  const CvResumeAutofillResult({
    this.firstName,
    this.middleName,
    this.lastName,
    this.location,
    this.availability,
    this.matchedSuggestedSkills = const [],
    this.extraSkillPhrases = const [],
  });

  final String? firstName;
  final String? middleName;
  final String? lastName;
  final String? location;
  final String? availability;
  final List<String> matchedSuggestedSkills;
  final List<String> extraSkillPhrases;
}

class CvResumeAutofillParser {
  CvResumeAutofillParser._();

  static final RegExp _email = RegExp(
    r'[\w.+-]+@[\w-]+\.[\w.-]+',
    caseSensitive: false,
  );

  static final RegExp _ukPostcode = RegExp(
    r'\b([A-Z]{1,2}\d[A-Z\d]?\s*\d[A-Z]{2})\b',
    caseSensitive: false,
  );

  static CvResumeAutofillResult parse(
    String rawText, {
    required List<String> suggestedSkills,
  }) {
    final text = rawText.replaceAll('\r\n', '\n').replaceAll('\r', '\n').trim();
    if (text.isEmpty) {
      return const CvResumeAutofillResult();
    }

    final lines = text
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList(growable: false);

    String? firstName;
    String? middleName;
    String? lastName;

    final labeled = _parseLabeledName(lines);
    if (labeled != null) {
      firstName = labeled.$1;
      middleName = labeled.$2;
      lastName = labeled.$3;
    } else {
      final candidate = _guessNameFromHeader(lines);
      if (candidate != null) {
        firstName = candidate.$1;
        middleName = candidate.$2;
        lastName = candidate.$3;
      }
    }

    final location = _parseLocation(lines, text);
    final availability = _parseAvailability(lines, text);

    final lower = text.toLowerCase();
    final matched = <String>[];
    for (final s in suggestedSkills) {
      if (s.trim().isEmpty) continue;
      if (lower.contains(s.toLowerCase())) {
        matched.add(s);
      }
    }

    final extras = _extractSkillPhrases(lines, suggestedSkills);

    return CvResumeAutofillResult(
      firstName: _capWords(firstName),
      middleName: _capWords(middleName),
      lastName: _capWords(lastName),
      location: location,
      availability: availability,
      matchedSuggestedSkills: matched,
      extraSkillPhrases: extras,
    );
  }

  static (String, String?, String)? _parseLabeledName(List<String> lines) {
    final patterns = [
      RegExp(r'^(?:full\s*name|name|applicant)\s*[:#\-]\s*(.+)$', caseSensitive: false),
    ];
    for (final line in lines.take(40)) {
      for (final p in patterns) {
        final m = p.firstMatch(line);
        if (m == null) continue;
        final rest = m.group(1)?.trim();
        if (rest == null || rest.isEmpty) continue;
        final parts = rest.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
        if (parts.length < 2) continue;
        return _splitNameParts(parts);
      }
    }
    return null;
  }

  static (String, String?, String)? _guessNameFromHeader(List<String> lines) {
    for (final line in lines.take(12)) {
      if (_email.hasMatch(line)) continue;
      if (line.contains('@')) continue;
      if (RegExp(r'\d{3}[-.\s]?\d{3}[-.\s]?\d{4}').hasMatch(line)) continue;
      final parts = line.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
      if (parts.length < 2 || parts.length > 5) continue;
      if (!parts.every(_looksLikeNameToken)) continue;
      return _splitNameParts(parts);
    }
    final firstLine = lines.isNotEmpty ? lines.first : '';
    if (firstLine.length > 60) return null;
    if (!_looksLikeNameLine(firstLine)) return null;
    final parts = firstLine.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    if (parts.length < 2) return null;
    return _splitNameParts(parts);
  }

  static bool _looksLikeNameToken(String w) {
    final t = w.replaceAll(RegExp(r"[-']"), '');
    if (t.length < 2 || t.length > 24) return false;
    return RegExp(r'^[A-Za-z]+$').hasMatch(t);
  }

  static bool _looksLikeNameLine(String line) {
    final parts = line.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.length < 2 || parts.length > 5) return false;
    return parts.every(_looksLikeNameToken);
  }

  static (String, String?, String) _splitNameParts(List<String> parts) {
    if (parts.length == 2) {
      return (parts[0], null, parts[1]);
    }
    if (parts.length == 3) {
      return (parts[0], parts[1], parts[2]);
    }
    final last = parts.last;
    final first = parts.first;
    final middle = parts.sublist(1, parts.length - 1).join(' ');
    return (first, middle.isEmpty ? null : middle, last);
  }

  static String? _parseLocation(List<String> lines, String fullText) {
    final header = RegExp(
      r'^(?:location|address|based\s*in|city|town)\s*[:#\-]\s*(.+)$',
      caseSensitive: false,
    );
    for (final line in lines.take(50)) {
      final m = header.firstMatch(line);
      if (m != null) {
        final v = m.group(1)?.trim();
        if (v != null && v.length >= 2 && v.length < 120) return v;
      }
    }
    final pc = _ukPostcode.firstMatch(fullText);
    if (pc != null) {
      final idx = pc.start;
      final start = (idx - 40).clamp(0, fullText.length);
      final slice = fullText.substring(start, idx).trim();
      final tail = slice.split(RegExp(r'[\n,;]')).last.trim();
      if (tail.length >= 2 && tail.length < 80) return tail;
      return pc.group(1);
    }
    return null;
  }

  static String? _parseAvailability(List<String> lines, String fullText) {
    final header = RegExp(
      r'^(?:availability|hours|schedule|notice\s*period)\s*[:#\-]\s*(.+)$',
      caseSensitive: false,
    );
    for (final line in lines.take(60)) {
      final m = header.firstMatch(line);
      if (m != null) {
        final v = m.group(1)?.trim();
        if (v != null && v.length >= 2 && v.length < 200) return v;
      }
    }
    final keywords = [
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
    final lower = fullText.toLowerCase();
    final hits = <String>[];
    for (final k in keywords) {
      if (lower.contains(k)) hits.add(k);
    }
    if (hits.isEmpty) return null;
    return hits.map((s) => s[0].toUpperCase() + s.substring(1)).join(', ');
  }

  static List<String> _extractSkillPhrases(List<String> lines, List<String> suggested) {
    const headers = [
      'skills',
      'technical skills',
      'core competencies',
      'key skills',
      'expertise',
    ];
    var capture = false;
    final buf = <String>[];
    for (final line in lines) {
      final lower = line.toLowerCase();
      if (!capture) {
        for (final h in headers) {
          if (!lower.startsWith(h)) continue;
          capture = true;
          final colon = line.indexOf(':');
          String rest;
          if (colon >= 0 && colon < line.length - 1) {
            rest = line.substring(colon + 1).trim();
          } else {
            rest = line.substring(h.length).trimLeft();
            rest = rest.replaceFirst(RegExp(r'^[:#\-–—\s]+'), '').trim();
          }
          if (rest.isNotEmpty) buf.add(rest);
          break;
        }
        continue;
      }
      if (_isSectionBreak(line)) {
        break;
      }
      buf.add(line);
    }
    if (buf.isEmpty) return const [];

    final joined = buf.join(' ');
    final pieces = joined
        .split(RegExp(r'[,•·|;\n\-]+'))
        .map((s) => s.trim())
        .where((s) => s.length >= 2 && s.length <= 48)
        .toList();

    final suggestedLower = suggested.map((s) => s.toLowerCase()).toSet();
    final out = <String>[];
    for (final p in pieces) {
      final pl = p.toLowerCase();
      if (suggestedLower.contains(pl)) continue;
      if (RegExp(r'^\d').hasMatch(p)) continue;
      if (out.length >= 8) break;
      if (!out.any((e) => e.toLowerCase() == pl)) out.add(p);
    }
    return out;
  }

  static bool _isSectionBreak(String line) {
    final lower = line.toLowerCase();
    return lower.startsWith('experience') ||
        lower.startsWith('employment') ||
        lower.startsWith('work history') ||
        lower.startsWith('education') ||
        lower.startsWith('references');
  }

  static String? _capWords(String? s) {
    if (s == null) return null;
    final t = s.trim();
    if (t.isEmpty) return null;
    return t
        .split(RegExp(r'\s+'))
        .map((w) {
          if (w.isEmpty) return w;
          final lower = w.toLowerCase();
          return lower[0].toUpperCase() + lower.substring(1);
        })
        .join(' ');
  }
}
