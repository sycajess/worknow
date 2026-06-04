/// Hospitality sector taxonomy for jobs, workers, and discovery filters.
class WorkSectorOption {
  const WorkSectorOption({required this.id, required this.label});

  final String id;
  final String label;
}

class WorkSectors {
  const WorkSectors._();

  static const List<WorkSectorOption> defaults = <WorkSectorOption>[
    WorkSectorOption(id: 'hospitality', label: 'Hotels & Resorts'),
    WorkSectorOption(id: 'food_service', label: 'Restaurants & Dining'),
    WorkSectorOption(id: 'bars_nightlife', label: 'Bars & Nightlife'),
    WorkSectorOption(id: 'events_catering', label: 'Events & Catering'),
    WorkSectorOption(id: 'quick_service', label: 'Quick Service & Takeaway'),
    WorkSectorOption(id: 'tourism_leisure', label: 'Tourism & Leisure'),
  ];

  /// Canonical sector identifiers (stable for storage).
  static List<String> get all =>
      defaults.map((s) => s.id).toList(growable: false);

  static String labelOf(String id) {
    final normalized = id.trim().toLowerCase();
    for (final sector in defaults) {
      if (sector.id == normalized) return sector.label;
    }
    return id;
  }

  static bool isKnown(String? value) {
    if (value == null) return false;
    return all.contains(value.trim().toLowerCase());
  }

  static String? normalize(String? raw) {
    if (raw == null) return null;
    final trimmed = raw.trim().toLowerCase().replaceAll(' ', '_');
    if (trimmed.isEmpty) return null;
    return all.contains(trimmed) ? trimmed : null;
  }

  static List<WorkSectorOption> mergeRemote(List<Map<String, dynamic>>? remote) {
    if (remote == null || remote.isEmpty) {
      return List<WorkSectorOption>.from(defaults);
    }
    final seen = <String>{};
    final out = <WorkSectorOption>[];
    void addOption(WorkSectorOption option) {
      if (seen.add(option.id)) out.add(option);
    }

    for (final map in remote) {
      final id = (map['id'] as String? ?? '').trim().toLowerCase();
      if (id.isEmpty) continue;
      final label = (map['label'] as String? ?? labelOf(id)).trim();
      addOption(WorkSectorOption(id: id, label: label.isEmpty ? labelOf(id) : label));
    }
    for (final sector in defaults) {
      addOption(sector);
    }
    return out;
  }
}
