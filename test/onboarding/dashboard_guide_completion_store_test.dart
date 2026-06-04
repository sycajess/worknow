import 'package:flutter_test/flutter_test.dart';
import 'package:worknow/features/onboarding/data/dashboard_guide_completion_store.dart';

import '../support/widget_test_doubles.dart';

void main() {
  group('DashboardGuideCompletionStore', () {
    test('uses role-specific Firestore field names', () {
      expect(
        DashboardGuideCompletionStore.firestoreField(isWorker: true),
        'dashboardGuideWorkerCompleted',
      );
      expect(
        DashboardGuideCompletionStore.firestoreField(isWorker: false),
        'dashboardGuideEmployerCompleted',
      );
    });

    test('persists completion locally when Firestore is unavailable', () async {
      final storage = MemorySecureStorage();
      final store = DashboardGuideCompletionStore(storage: storage);

      expect(
        await store.hasCompleted(isWorker: true, uid: 'user-1'),
        isFalse,
      );

      await store.markCompleted(isWorker: true, uid: 'user-1');

      expect(
        await store.hasCompleted(isWorker: true, uid: 'user-1'),
        isTrue,
      );
      expect(
        await store.hasCompleted(isWorker: false, uid: 'user-1'),
        isFalse,
      );
    });
  });
}
