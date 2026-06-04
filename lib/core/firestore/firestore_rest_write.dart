import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../firebase_options.dart';

/// Patches Firestore documents over HTTPS — bypasses the broken web SDK write path.
class FirestoreRestWrite {
  FirestoreRestWrite({String? projectId})
      : _projectId = projectId ?? DefaultFirebaseOptions.web.projectId;

  final String _projectId;

  Future<void> patchFields({
    required String collectionId,
    required String documentId,
    required Map<String, Object?> fields,
    required List<String> fieldPaths,
  }) async {
    if (!kIsWeb) {
      throw UnsupportedError('FirestoreRestWrite is only used on web.');
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw StateError('Sign in required to update Firestore.');
    }
    final token = await user.getIdToken();
    if (token == null || token.isEmpty) {
      throw StateError('Could not obtain auth token.');
    }

    final maskQuery = fieldPaths
        .map((path) => 'updateMask.fieldPaths=${Uri.encodeQueryComponent(path)}')
        .join('&');
    final url = Uri.parse(
      'https://firestore.googleapis.com/v1/projects/$_projectId'
      '/databases/(default)/documents/$collectionId/$documentId?$maskQuery',
    );

    final response = await http.patch(
      url,
      headers: <String, String>{
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(<String, dynamic>{
        'fields': _encodeFields(fields),
      }),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        'Firestore REST patch failed (${response.statusCode}): ${response.body}',
      );
    }
  }

  Map<String, dynamic> _encodeFields(Map<String, Object?> fields) {
    return <String, dynamic>{
      for (final entry in fields.entries) entry.key: _encodeValue(entry.value),
    };
  }

  Map<String, dynamic> _encodeValue(Object? value) {
    if (value == null) {
      return const <String, dynamic>{'nullValue': null};
    }
    if (value is List) {
      return <String, dynamic>{
        'arrayValue': <String, dynamic>{
          'values': value.map(_encodeValue).toList(growable: false),
        },
      };
    }
    if (value is String) {
      return <String, dynamic>{'stringValue': value};
    }
    if (value is bool) {
      return <String, dynamic>{'booleanValue': value};
    }
    if (value is int) {
      return <String, dynamic>{'integerValue': value.toString()};
    }
    if (value is double) {
      return <String, dynamic>{'doubleValue': value};
    }
    if (value is DateTime) {
      return <String, dynamic>{
        'timestampValue': value.toUtc().toIso8601String(),
      };
    }
    throw ArgumentError('Unsupported Firestore REST value: ${value.runtimeType}');
  }
}
