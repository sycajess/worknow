class AuthUser {
  const AuthUser({
    required this.uid,
    this.email,
    this.displayName,
    this.isNewUser = false,
  });

  final String uid;
  final String? email;

  /// Full name from Firebase or Google (e.g. "Jane Doe").
  final String? displayName;

  /// `true` when this sign-in created a new Firebase account.
  final bool isNewUser;
}

