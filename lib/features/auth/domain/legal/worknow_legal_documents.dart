/// In-app legal summaries and hosted full-document URLs.
class WorkNowLegalDocuments {
  const WorkNowLegalDocuments._();

  static const termsVersion = '1.0';
  static const privacyVersion = '1.0';

  static const fullTermsUrl = 'https://worknow-3af75.web.app/#terms';
  static const fullPrivacyUrl = 'https://worknow-3af75.web.app/#privacy';

  static const termsSummary = <String>[
    'By using WorkNow you agree to our Terms & Conditions and related policies.',
    'WorkNow connects hospitality workers and employers. We are not an employer, '
        'recruitment agency, or party to any employment relationship.',
    'You must be at least 16 and provide accurate account and profile information.',
    'We do not guarantee employment, interviews, hiring outcomes, or candidate suitability.',
    'You must not post misleading listings, harass others, or use the platform unlawfully.',
    'These Terms are governed by the laws of New South Wales, Australia.',
  ];

  static const privacySummary = <String>[
    'WorkNow collects information needed to operate matching, messaging, and account features '
        'in line with the Australian Privacy Act 1988 and Privacy Principles.',
    'We may collect names, contact details, profile and job data, messages, location (if enabled), '
        'and technical usage information.',
    'We use your data to run the platform, match workers and employers, provide support, '
        'and keep accounts secure. We do not sell your personal information.',
    'We may share data with matched parties, payment providers, and service providers '
        'that help us operate the app, or when required by law.',
    'You can request access, correction, or deletion of your data by contacting '
        'support@worknow.com.',
    'WorkNow is not intended for users under 16.',
  ];
}
