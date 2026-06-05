import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import 'firestore_get.dart';
/// Real-time snapshots on native; serialized polling on web (avoids ca9/b815).
Stream<T> firestoreMapQuery<T>({
  required Query<Map<String, dynamic>> query,
  required T Function(QuerySnapshot<Map<String, dynamic>> snapshot) mapper,
  bool includeMetadataChanges = false,
  Duration webPollInterval = const Duration(seconds: 3),
  /// On web, emitted synchronously on listen before the first queued Firestore read.
  T? webImmediateValue,
  /// On web, try local persistence before the first server round-trip.
  bool webFirstFetchPreferCache = false,
}) {
  if (!kIsWeb) {
    return query
        .snapshots(includeMetadataChanges: includeMetadataChanges)
        .map(mapper);
  }
  return Stream.multi((controller) {
    Timer? timer;

    Future<void> emit({required bool preferCache}) async {
      try {
        final snapshot = await firestoreQueryOnce(
          query,
          preferCache: preferCache,
        );
        if (!controller.isClosed) {
          controller.add(mapper(snapshot));
        }
      } catch (error, stackTrace) {
        if (!controller.isClosed) {
          controller.addError(error, stackTrace);
        }
      }
    }

    controller.onListen = () {
      if (webImmediateValue != null) {
        controller.add(webImmediateValue);
      }
      unawaited(emit(preferCache: webFirstFetchPreferCache));
      timer = Timer.periodic(webPollInterval, (_) {
        unawaited(emit(preferCache: true));
      });
    };

    controller.onCancel = () {
      timer?.cancel();
    };
  });
}

/// Real-time doc snapshots on native; polling on web.
Stream<T> firestoreMapDocument<T>({
  required DocumentReference<Map<String, dynamic>> ref,
  required T Function(DocumentSnapshot<Map<String, dynamic>> snapshot) mapper,
  bool includeMetadataChanges = false,
  Duration webPollInterval = const Duration(seconds: 3),
}) {
  if (!kIsWeb) {
    return ref
        .snapshots(includeMetadataChanges: includeMetadataChanges)
        .map(mapper);
  }
  return Stream.multi((controller) {
    Timer? timer;

    Future<void> emit({required bool preferCache}) async {
      try {
        final snapshot = await firestoreGetOnce(ref, preferCache: preferCache);
        if (!controller.isClosed) {
          controller.add(mapper(snapshot));
        }
      } catch (error, stackTrace) {
        if (!controller.isClosed) {
          controller.addError(error, stackTrace);
        }
      }
    }

    controller.onListen = () {
      unawaited(emit(preferCache: true));
      timer = Timer.periodic(webPollInterval, (_) {
        unawaited(emit(preferCache: true));
      });
    };

    controller.onCancel = () {
      timer?.cancel();
    };
  });
}
