class LegalAcceptance {
  const LegalAcceptance({
    required this.termsVersion,
    required this.privacyVersion,
    required this.acceptedAt,
  });

  final String termsVersion;
  final String privacyVersion;
  final DateTime acceptedAt;

  LegalAcceptance copyWith({
    String? termsVersion,
    String? privacyVersion,
    DateTime? acceptedAt,
  }) {
    return LegalAcceptance(
      termsVersion: termsVersion ?? this.termsVersion,
      privacyVersion: privacyVersion ?? this.privacyVersion,
      acceptedAt: acceptedAt ?? this.acceptedAt,
    );
  }
}
