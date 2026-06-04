import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/foundation.dart';

/// Invokes backend mutual-match evaluation (Firestore is source of truth).
class MutualMatchEvaluator {
  MutualMatchEvaluator({FirebaseFunctions? functions})
      : _functions = functions ?? FirebaseFunctions.instance;

  final FirebaseFunctions _functions;

  /// Cloud Function outcome: `created`, `already_exists`, `no_match_yet`, etc.
  Future<String> evaluateOutcome({
    required String workerUid,
    required String employerUid,
    required String jobId,
    String? sourceSwipeActionId,
    String? triggeredByUid,
  }) async {
    final trimmedWorker = workerUid.trim();
    final trimmedEmployer = employerUid.trim();
    final trimmedJob = jobId.trim();
    if (trimmedWorker.isEmpty ||
        trimmedEmployer.isEmpty ||
        trimmedJob.isEmpty) {
      return 'invalid_payload';
    }

    try {
      final callable = _functions.httpsCallable(
        'evaluateMutualMatch',
        options: HttpsCallableOptions(
          timeout: const Duration(seconds: 30),
        ),
      );
      final result = await callable.call<Map<String, dynamic>>({
        'workerUid': trimmedWorker,
        'employerUid': trimmedEmployer,
        'jobId': trimmedJob,
        if (sourceSwipeActionId != null &&
            sourceSwipeActionId.trim().isNotEmpty)
          'sourceSwipeActionId': sourceSwipeActionId.trim(),
        if (triggeredByUid != null && triggeredByUid.trim().isNotEmpty)
          'triggeredByUid': triggeredByUid.trim(),
      });
      final data = result.data;
      return (data['outcome'] as String?)?.trim().toLowerCase() ?? '';
    } on FirebaseFunctionsException catch (error) {
      debugPrint(
        'evaluateMutualMatch failed: ${error.code} ${error.message}',
      );
      return '';
    } catch (error) {
      debugPrint('evaluateMutualMatch failed: $error');
      return '';
    }
  }

  /// Returns true when a match document exists or was created.
  Future<bool> evaluate({
    required String workerUid,
    required String employerUid,
    required String jobId,
    String? sourceSwipeActionId,
  }) async {
    final outcome = await evaluateOutcome(
      workerUid: workerUid,
      employerUid: employerUid,
      jobId: jobId,
      sourceSwipeActionId: sourceSwipeActionId,
    );
    return outcome == 'created' || outcome == 'already_exists';
  }
}
