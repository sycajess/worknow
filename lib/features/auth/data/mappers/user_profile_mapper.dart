import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/models/app_user_role.dart';
import '../../domain/models/legal_acceptance.dart';
import '../../domain/models/user_profile.dart';

class UserProfileMapper {
  const UserProfileMapper._();

  static Map<String, dynamic> toMap(UserProfile profile) {
    final map = <String, dynamic>{
      'uid': profile.uid,
      'email': profile.email,
      'role': profile.role.value,
      'createdAt': Timestamp.fromDate(profile.createdAt),
      'updatedAt': Timestamp.fromDate(profile.updatedAt),
    };
    final legalAcceptance = profile.legalAcceptance;
    if (legalAcceptance != null) {
      map['legalAcceptance'] = <String, dynamic>{
        'termsVersion': legalAcceptance.termsVersion,
        'privacyVersion': legalAcceptance.privacyVersion,
        'acceptedAt': Timestamp.fromDate(legalAcceptance.acceptedAt),
      };
    }
    return map;
  }

  static UserProfile fromMap(Map<String, dynamic> map) {
    return UserProfile(
      uid: map['uid'] as String,
      email: map['email'] as String,
      role: AppUserRole.fromValue(map['role'] as String),
      createdAt: _toDateTime(map['createdAt']),
      updatedAt: _toDateTime(map['updatedAt']),
      legalAcceptance: _legalAcceptanceFromMap(map['legalAcceptance']),
    );
  }

  static LegalAcceptance? _legalAcceptanceFromMap(Object? value) {
    if (value is! Map) {
      return null;
    }
    final termsVersion = value['termsVersion'];
    final privacyVersion = value['privacyVersion'];
    if (termsVersion is! String || privacyVersion is! String) {
      return null;
    }
    return LegalAcceptance(
      termsVersion: termsVersion,
      privacyVersion: privacyVersion,
      acceptedAt: _toDateTime(value['acceptedAt']),
    );
  }

  static DateTime _toDateTime(Object? value) {
    if (value is Timestamp) {
      return value.toDate();
    }
    if (value is DateTime) {
      return value;
    }
    throw ArgumentError('Unsupported date value: $value');
  }
}

