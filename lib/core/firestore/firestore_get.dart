import 'dart:async';



import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:flutter/foundation.dart';



import 'firestore_web_queue.dart';



/// One-shot Firestore read. On web, reads run one-at-a-time to avoid SDK assertion bugs.

Future<DocumentSnapshot<Map<String, dynamic>>> firestoreGetOnce(

  DocumentReference<Map<String, dynamic>> ref, {

  bool preferCache = false,

}) {

  return firestoreRunQueued(() async {

    if (preferCache) {

      try {

        final cached = await ref.get(const GetOptions(source: Source.cache));

        if (cached.exists) {

          return cached;

        }

        // Doc not in cache — always try server (web often has no cache yet).

      } catch (_) {

        // [unavailable] or other cache errors — fall through to server fetch.

      }

    }

    if (kIsWeb) {

      try {

        return await ref

            .get(const GetOptions(source: Source.server))

            .timeout(const Duration(seconds: 8));

      } on TimeoutException {

        try {

          return await ref.get(const GetOptions(source: Source.serverAndCache));

        } catch (_) {

          return await ref.get(const GetOptions(source: Source.server));

        }

      } on FirebaseException catch (e) {

        if (e.code == 'unavailable') {

          return await ref.get(const GetOptions(source: Source.server));

        }

        rethrow;

      }

    }

    return ref.get(const GetOptions(source: Source.serverAndCache));

  });

}



/// One-shot query read. On web, serialized like document reads.

Future<QuerySnapshot<Map<String, dynamic>>> firestoreQueryOnce(

  Query<Map<String, dynamic>> query, {

  bool preferCache = false,

}) {

  return firestoreRunQueued(() async {

    if (preferCache) {

      try {

        final cached = await query.get(const GetOptions(source: Source.cache));

        if (cached.docs.isNotEmpty) {

          return cached;

        }

      } catch (_) {

        // Fall through to server fetch.

      }

    }

    if (kIsWeb) {

      try {

        return await query

            .get(const GetOptions(source: Source.server))

            .timeout(const Duration(seconds: 8));

      } on TimeoutException {

        try {

          return await query.get(const GetOptions(source: Source.serverAndCache));

        } catch (_) {

          return await query.get(const GetOptions(source: Source.server));

        }

      } on FirebaseException catch (e) {

        if (e.code == 'unavailable') {

          return await query.get(const GetOptions(source: Source.server));

        }

        rethrow;

      }

    }

    return query.get(const GetOptions(source: Source.serverAndCache));

  });

}

/// One-shot query read from the server only. Use when the UI must reflect a
/// write the client just committed; [Source.serverAndCache] can return a stale
/// snapshot from local persistence for the same query shape.
Future<QuerySnapshot<Map<String, dynamic>>> firestoreQueryFromServer(
  Query<Map<String, dynamic>> query,
) {
  return firestoreRunQueued(() async {
    if (kIsWeb) {
      try {
        return await query
            .get(const GetOptions(source: Source.server))
            .timeout(const Duration(seconds: 8));
      } on TimeoutException {
        try {
          return await query.get(const GetOptions(source: Source.serverAndCache));
        } catch (_) {
          return await query.get(const GetOptions(source: Source.server));
        }
      } on FirebaseException catch (e) {
        if (e.code == 'unavailable') {
          return await query.get(const GetOptions(source: Source.server));
        }
        rethrow;
      }
    }
    return query.get(const GetOptions(source: Source.server));
  });
}
