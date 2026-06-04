import 'hospitality_skill_emoji.dart';

/// One hospitality skill with a display emoji (Banani chips).
class HospitalitySkill {
  const HospitalitySkill({required this.label, required this.emoji});

  final String label;
  final String emoji;

  String get displayLabel => '$emoji $label';

  static HospitalitySkill fromLabel(String label, {String? emoji}) {
    final trimmed = label.trim();
    return HospitalitySkill(
      label: trimmed,
      emoji: emoji ?? emojiForSkillLabel(trimmed),
    );
  }

  Map<String, dynamic> toJson() => {'label': label, 'emoji': emoji};

  static HospitalitySkill? fromJson(Object? raw) {
    if (raw is Map) {
      final label = (raw['label'] as String? ?? '').trim();
      if (label.isEmpty) return null;
      final emoji = (raw['emoji'] as String? ?? '').trim();
      return HospitalitySkill.fromLabel(label, emoji: emoji.isNotEmpty ? emoji : null);
    }
    if (raw is String) {
      final label = raw.trim();
      if (label.isEmpty) return null;
      return HospitalitySkill.fromLabel(label);
    }
    return null;
  }
}
