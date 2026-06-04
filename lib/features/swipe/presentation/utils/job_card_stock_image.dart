/// Curated Unsplash covers when a job has no image in Firestore.
abstract final class JobCardStockImage {
  static const String _default =
      'https://images.unsplash.com/photo-1497366216548-37526070297c?w=1200&q=80';

  static String resolve({String? role, String? sector, String? title}) {
    final haystack =
        '${role ?? ''} ${sector ?? ''} ${title ?? ''}'.toLowerCase();

    if (_matches(haystack, const ['barista', 'coffee', 'cafe', 'hospitality'])) {
      return 'https://images.unsplash.com/photo-1509042239860-f550ce710b93?w=1200&q=80';
    }
    if (_matches(haystack, const ['chef', 'kitchen', 'cook', 'restaurant'])) {
      return 'https://images.unsplash.com/photo-1414235077428-338989a2e8c0?w=1200&q=80';
    }
    if (_matches(haystack, const ['retail', 'store', 'shop', 'sales'])) {
      return 'https://images.unsplash.com/photo-1441986300917-64674bd600d8?w=1200&q=80';
    }
    if (_matches(haystack, const ['warehouse', 'logistics', 'driver', 'delivery'])) {
      return 'https://images.unsplash.com/photo-1586528116311-ad8dd3c8310d?w=1200&q=80';
    }
    if (_matches(haystack, const ['care', 'nurse', 'health', 'support'])) {
      return 'https://images.unsplash.com/photo-1576091160399-217ba2947753?w=1200&q=80';
    }
    if (_matches(
      haystack,
      const ['developer', 'engineer', 'software', 'tech', 'data'],
    )) {
      return 'https://images.unsplash.com/photo-1498050108023-c5249f4df085?w=1200&q=80';
    }
    if (_matches(haystack, const ['design', 'creative', 'marketing'])) {
      return 'https://images.unsplash.com/photo-1522071820081-009f0129c71c?w=1200&q=80';
    }
    if (_matches(haystack, const ['remote', 'office', 'admin'])) {
      return 'https://images.unsplash.com/photo-1451187580459-43490279c0fa?w=1200&q=80';
    }
    return _default;
  }

  static bool _matches(String haystack, List<String> needles) {
    for (final n in needles) {
      if (haystack.contains(n)) return true;
    }
    return false;
  }
}
