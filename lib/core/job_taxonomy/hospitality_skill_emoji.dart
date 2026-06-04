/// Emoji for API/custom skills not in the bundled list.
String emojiForSkillLabel(String label) {
  final lower = label.toLowerCase();
  if (lower.contains('barista') || lower.contains('latte') || lower.contains('espresso')) {
    return '☕';
  }
  if (lower.contains('bartender') || lower.contains('cocktail') || lower.contains('mixology')) {
    return '🍸';
  }
  if (lower.contains('sommelier') || lower.contains('wine')) return '🍷';
  if (lower.contains('chef') || lower.contains('cook') || lower.contains('kitchen')) {
    return '👨‍🍳';
  }
  if (lower.contains('pastry') || lower.contains('baker')) return '🥐';
  if (lower.contains('waiter') || lower.contains('server') || lower.contains('dining')) {
    return '🍽️';
  }
  if (lower.contains('host')) return '👋';
  if (lower.contains('hotel') || lower.contains('reception') || lower.contains('concierge')) {
    return '🏨';
  }
  if (lower.contains('housekeep')) return '🛏️';
  if (lower.contains('event') || lower.contains('banquet') || lower.contains('catering')) {
    return '🎉';
  }
  if (lower.contains('pos') || lower.contains('cash')) return '💻';
  if (lower.contains('safety') || lower.contains('haccp')) return '🛡️';
  if (lower.contains('customer') || lower.contains('guest')) return '🤝';
  if (lower.contains('inventory') || lower.contains('stock')) return '📦';
  if (lower.contains('manager') || lower.contains('supervisor') || lower.contains('lead')) {
    return '👔';
  }
  if (lower.contains('reservation')) return '📅';
  if (lower.contains('spa') || lower.contains('wellness')) return '💆';
  return '✨';
}
