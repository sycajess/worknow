import 'package:flutter_test/flutter_test.dart';
import 'package:worknow/features/worker_profile/domain/ready_now_policy.dart';

void main() {
  group('ReadyNowPolicy', () {
    test('calculatedExpiry is activatedAt + window', () {
      final activated = DateTime.utc(2026, 1, 1, 12);
      expect(
        ReadyNowPolicy.calculatedExpiry(activatedAt: activated),
        activated.add(ReadyNowPolicy.defaultWindow),
      );
    });

    test('isExpired false inside window', () {
      final activated = DateTime.utc(2026, 1, 1);
      final now = activated.add(const Duration(hours: 1));
      expect(
        ReadyNowPolicy.isExpired(now: now, activatedAt: activated),
        isFalse,
      );
    });

    test('isExpired true after window', () {
      final activated = DateTime.utc(2026, 1, 1);
      final now = activated.add(const Duration(hours: 49));
      expect(
        ReadyNowPolicy.isExpired(now: now, activatedAt: activated),
        isTrue,
      );
    });
  });
}
