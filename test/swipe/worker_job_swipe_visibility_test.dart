import 'package:flutter_test/flutter_test.dart';
import 'package:worknow/features/swipe/domain/worker_job_swipe_visibility.dart';

void main() {
  group('WorkerJobSwipeHistory', () {
    final now = DateTime(2026, 5, 20, 12);

    test('liked jobs stay hidden permanently', () {
      final history = WorkerJobSwipeHistory.fromSwipeDocs([
        {
          'jobId': 'job-1',
          'action': 'like',
          'timestamp': now.subtract(const Duration(days: 30)),
        },
      ]);

      expect(history.shouldHideJob('job-1', now), isTrue);
      expect(history.canSwipeJob('job-1', now), isFalse);
    });

    test('passed jobs stay hidden permanently (Tinder-style)', () {
      final history = WorkerJobSwipeHistory.fromSwipeDocs([
        {
          'jobId': 'job-1',
          'action': 'pass',
          'timestamp': now.subtract(const Duration(hours: 49)),
        },
      ]);

      expect(history.shouldHideJob('job-1', now), isTrue);
      expect(history.canSwipeJob('job-1', now), isFalse);
    });

    test('recent pass also stays hidden', () {
      final history = WorkerJobSwipeHistory.fromSwipeDocs([
        {
          'jobId': 'job-1',
          'action': 'pass',
          'timestamp': now.subtract(const Duration(hours: 12)),
        },
      ]);

      expect(history.shouldHideJob('job-1', now), isTrue);
      expect(history.canSwipeJob('job-1', now), isFalse);
    });

    test('unseen jobs remain in deck', () {
      final history = WorkerJobSwipeHistory.fromSwipeDocs(const []);

      expect(history.shouldHideJob('job-1', now), isFalse);
      expect(history.canSwipeJob('job-1', now), isTrue);
    });
  });
}
