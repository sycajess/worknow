import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/legal_acceptance.dart';

/// Set when the user accepts terms on [TermsAndConditionsPage] before sign-up.
final signUpLegalAcceptanceProvider = StateProvider<LegalAcceptance?>(
  (ref) => null,
);
