import 'app_user_role.dart';
import 'legal_acceptance.dart';

class UserProfile {
  const UserProfile({
    required this.uid,
    required this.email,
    required this.role,
    required this.createdAt,
    required this.updatedAt,
    this.legalAcceptance,
  });

  final String uid;
  final String email;
  final AppUserRole role;
  final DateTime createdAt;
  final DateTime updatedAt;
  final LegalAcceptance? legalAcceptance;

  UserProfile copyWith({
    String? uid,
    String? email,
    AppUserRole? role,
    DateTime? createdAt,
    DateTime? updatedAt,
    LegalAcceptance? legalAcceptance,
  }) {
    return UserProfile(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      legalAcceptance: legalAcceptance ?? this.legalAcceptance,
    );
  }
}

