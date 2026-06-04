import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/app_user_role.dart';

/// Temporary, onboarding-only role state before backend persistence.
final onboardingSelectedRoleProvider = StateProvider<AppUserRole?>(
  (ref) => null,
);

