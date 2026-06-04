import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Carries first / middle / last from email sign-up until worker onboarding
/// or profile form consumes it.
class PendingSignUpNameParts {
  const PendingSignUpNameParts({
    required this.firstName,
    this.middleName = '',
    required this.lastName,
  });

  final String firstName;
  final String middleName;
  final String lastName;

  String get fullDisplayName {
    final middle = middleName.trim();
    final first = firstName.trim();
    final last = lastName.trim();
    if (middle.isEmpty) {
      return '$first $last'.trim();
    }
    return '$first $middle $last'.trim();
  }
}

final pendingSignUpNamePartsProvider =
    StateProvider<PendingSignUpNameParts?>((ref) => null);

/// Splits a Google / Firebase display name into onboarding name fields.
PendingSignUpNameParts? pendingSignUpNamePartsFromDisplayName(String? displayName) {
  final trimmed = displayName?.trim();
  if (trimmed == null || trimmed.isEmpty) {
    return null;
  }

  final parts =
      trimmed.split(RegExp(r'\s+')).where((part) => part.isNotEmpty).toList();
  if (parts.isEmpty) {
    return null;
  }
  if (parts.length == 1) {
    return PendingSignUpNameParts(firstName: parts.single, lastName: '');
  }
  if (parts.length == 2) {
    return PendingSignUpNameParts(
      firstName: parts[0],
      lastName: parts[1],
    );
  }

  return PendingSignUpNameParts(
    firstName: parts.first,
    middleName: parts.sublist(1, parts.length - 1).join(' '),
    lastName: parts.last,
  );
}
