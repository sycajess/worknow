import 'hospitality_skill.dart';

/// Hospitality skill labels for worker profiles, onboarding, and job matching.
abstract final class HospitalitySkills {
  static const List<String> defaults = <String>[    'Barista',
    'Bartender',
    'Mixology',
    'Waiter / Server',
    'Host / Hostess',
    'Sommelier',
    'Chef',
    'Sous Chef',
    'Line Cook',
    'Prep Cook',
    'Pastry Chef',
    'Kitchen Porter',
    'Food Safety (HACCP)',
    'Hotel Reception',
    'Concierge',
    'Housekeeping',
    'Room Service',
    'Front of House',
    'Banquet Server',
    'Event Staff',
    'Catering Assistant',
    'Coffee Machine (Espresso)',
    'POS Systems',
    'Cash Handling',
    'Customer Service',
    'Wine Service',
    'Cocktail Preparation',
    'Menu Knowledge',
    'Allergy Awareness',
    'Inventory Control',
    'Stock Management',
    'Shift Supervision',
    'Team Leadership',
    'Opening / Closing Procedures',
    'Table Service',
    'Fine Dining Service',
    'Buffet Service',
    'Drive-Thru',
    'Takeaway / Delivery Packing',
    'Barista Latte Art',
    'Craft Beer Knowledge',
    'Hospitality Sales',
    'Guest Relations',
    'Reservations',
    'Night Audit',
    'Spa / Wellness Attendant',
    'Restaurant Supervisor',
    'Floor Manager',
  ];

  /// First 10 catalog skills shown on manual onboarding (full catalog stays in-app).
  static const List<String> manualOnboardingStarters = <String>[
    'Barista',
    'Bartender',
    'Mixology',
    'Waiter / Server',
    'Host / Hostess',
    'Sommelier',
    'Chef',
    'Sous Chef',
    'Line Cook',
    'Prep Cook',
  ];

  static final List<HospitalitySkill> bundled = <HospitalitySkill>[
    for (final label in defaults) HospitalitySkill.fromLabel(label),
  ];

  static List<String> mergeRemote(List<String>? remote) {
    return mergeRemoteSkills(remote).map((s) => s.label).toList(growable: false);
  }

  static List<HospitalitySkill> mergeRemoteSkills(List<String>? remote) {
    if (remote == null || remote.isEmpty) {
      return List<HospitalitySkill>.from(bundled);
    }
    final seen = <String>{};
    final out = <HospitalitySkill>[];
    for (final skill in [...remote, ...defaults]) {
      final trimmed = skill.trim();
      if (trimmed.isEmpty) continue;
      final key = trimmed.toLowerCase();
      if (seen.add(key)) {
        out.add(HospitalitySkill.fromLabel(trimmed));
      }
    }
    out.sort((a, b) => a.label.toLowerCase().compareTo(b.label.toLowerCase()));
    return out;
  }

  static List<HospitalitySkill> mergeRemoteEntries(List<HospitalitySkill>? remote) {
    if (remote == null || remote.isEmpty) {
      return List<HospitalitySkill>.from(bundled);
    }
    final seen = <String>{};
    final out = <HospitalitySkill>[];
    for (final skill in [...remote, ...bundled]) {
      final key = skill.label.toLowerCase();
      if (seen.add(key)) out.add(skill);
    }
    out.sort((a, b) => a.label.toLowerCase().compareTo(b.label.toLowerCase()));
    return out;
  }
}

/// App-wide positioning — WorkNow is hospitality-only.
abstract final class AppBranding {
  static const String industryName = 'Hospitality';
  static const String industryTagline = 'Built exclusively for hospitality';
  static const String industryShort = 'hotels, restaurants, bars & events';
}
