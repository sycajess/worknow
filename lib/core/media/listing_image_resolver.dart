/// Resolves which image URL to show for a job listing card.
///
/// Priority: job-specific image → company logo → none (use [ListingImageFallback]).
class ListingImageResolver {
  ListingImageResolver._();

  static String? resolve({
    String? jobImageUrl,
    String? companyLogoUrl,
  }) {
    final job = _trim(jobImageUrl);
    if (job != null) return job;
    return _trim(companyLogoUrl);
  }

  static String? _trim(String? raw) {
    final value = raw?.trim() ?? '';
    return value.isEmpty ? null : value;
  }
}
