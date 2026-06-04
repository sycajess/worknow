import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// Serializes Firestore work on web so listeners and writes do not race (ca9/b815).
Future<void>? _webOpsQueue;

Future<T> firestoreRunQueued<T>(Future<T> Function() operation) {
  if (!kIsWeb) {
    return operation();
  }

  final completer = Completer<T>();
  _webOpsQueue = (_webOpsQueue ?? Future<void>.value()).then((_) async {
    try {
      final result = await operation();
      if (!completer.isCompleted) {
        completer.complete(result);
      }
    } catch (e, st) {
      if (!completer.isCompleted) {
        completer.completeError(e, st);
      }
    }
  });
  return completer.future;
}

Future<void> firestoreSetMerge(
  DocumentReference<Map<String, dynamic>> ref,
  Map<String, Object?> data,
) {
  return firestoreRunQueued(
    () => ref.set(data, SetOptions(merge: true)),
  );
}

Future<void> firestoreUpdate(
  DocumentReference<Map<String, dynamic>> ref,
  Map<String, Object?> data,
) {
  return firestoreRunQueued(() => ref.update(data));
}
