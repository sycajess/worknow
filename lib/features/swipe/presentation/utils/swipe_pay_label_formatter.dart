/// Formats pay strings for swipe cards (primary rate only, no tips/tronc add-ons).
abstract final class SwipePayLabelFormatter {
  static String forDisplay(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return 'Pay not listed';

    final plusIndex = trimmed.toLowerCase().indexOf(' + ');
    if (plusIndex > 0) {
      final suffix = trimmed.substring(plusIndex + 3).toLowerCase();
      if (_isSupplementalSuffix(suffix)) {
        return trimmed.substring(0, plusIndex).trim();
      }
    }

    return trimmed
        .replaceAll(
          RegExp(r'\s*\([^)]*(tip|tronc|gratuity)[^)]*\)', caseSensitive: false),
          '',
        )
        .trim();
  }

  static bool _isSupplementalSuffix(String suffix) {
    const markers = [
      'tip',
      'tronc',
      'gratuity',
      'service charge',
      'bonus',
      'equity',
      'commission',
    ];
    return markers.any(suffix.contains);
  }
}
