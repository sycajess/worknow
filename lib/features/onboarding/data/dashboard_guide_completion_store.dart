import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Tracks whether a user has finished the in-app dashboard guide (per role).
class DashboardGuideCompletionStore {
  DashboardGuideCompletionStore({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static String firestoreField({required bool isWorker}) {
    return isWorker
        ? 'dashboardGuideWorkerCompleted'
        : 'dashboardGuideEmployerCompleted';
  }

  String _localKey({required bool isWorker, required String uid}) {
    final role = isWorker ? 'worker' : 'employer';
    return 'worknow.dashboard_guide.$role.$uid';
  }

  Future<bool> hasCompleted({
    required bool isWorker,
    required String uid,
  }) async {
    final value = await _storage.read(key: _localKey(isWorker: isWorker, uid: uid));
    return value == '1';
  }

  Future<void> markCompleted({
    required bool isWorker,
    required String uid,
  }) {
    return _storage.write(
      key: _localKey(isWorker: isWorker, uid: uid),
      value: '1',
    );
  }
}
