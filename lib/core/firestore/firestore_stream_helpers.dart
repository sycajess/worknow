import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

bool isFirestorePermissionDenied(Object error) {
  return error is FirebaseException && error.code == 'permission-denied';
}

bool isFirestoreUnavailable(Object error) {
  return error is FirebaseException &&
      (error.code == 'unavailable' || error.code == 'deadline-exceeded');
}

/// Emits [emptyValue] when Firestore rules block the listener (dev / new users).
Stream<T> firestoreStreamOrEmptyOnPermissionDenied<T>(
  Stream<T> source,
  T emptyValue,
) {
  return source.transform(
    StreamTransformer<T, T>.fromHandlers(
      handleData: (data, sink) => sink.add(data),
      handleError: (error, stackTrace, sink) {
        if (isFirestorePermissionDenied(error)) {
          sink.add(emptyValue);
          return;
        }
        sink.addError(error, stackTrace);
      },
    ),
  );
}
