import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Set to true after the user accepts terms on [TermsAndConditionsPage].
final signUpTermsAcceptedProvider = StateProvider<bool>((ref) => false);
