/// Hospitality job role labels for filters, postings, and profiles.
///
/// Stored/filtered as lowercase strings in Firestore ([SwipeDiscoveryFilters.roleCategory]).
abstract final class JobRoles {
  static const List<String> defaults = <String>[
    'Barista',
    'Bartender',
    'Mixologist',
    'Waiter / Waitress',
    'Server',
    'Host / Hostess',
    'Sommelier',
    'Chef',
    'Sous Chef',
    'Head Chef',
    'Line Cook',
    'Prep Cook',
    'Pastry Chef',
    'Kitchen Porter',
    'Kitchen Assistant',
    'Hotel Receptionist',
    'Concierge',
    'Housekeeper',
    'Room Attendant',
    'Room Service',
    'Front of House Manager',
    'Restaurant Manager',
    'Floor Manager',
    'Banquet Server',
    'Events Staff',
    'Catering Assistant',
    'Food Runner',
    'Busser',
    'Barback',
    'Shift Supervisor',
    'General Manager (Hospitality)',
    'Reservations Agent',
    'Guest Relations',
    'Spa Attendant',
    'Night Auditor',
    'Coffee Shop Manager',
    'Takeaway Counter',
    'Drive-Thru Crew',
  ];

  static String normalizeForFilter(String? raw) {
    if (raw == null) return '';
    return raw.trim().toLowerCase();
  }

  static List<String> mergeRemote(List<String>? remote) {
    if (remote == null || remote.isEmpty) return List<String>.from(defaults);
    final seen = <String>{};
    final out = <String>[];
    for (final role in [...remote, ...defaults]) {
      final trimmed = role.trim();
      if (trimmed.isEmpty) continue;
      final key = trimmed.toLowerCase();
      if (seen.add(key)) out.add(trimmed);
    }
    out.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return out;
  }
}
