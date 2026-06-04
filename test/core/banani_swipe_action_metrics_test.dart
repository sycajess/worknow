import 'package:flutter_test/flutter_test.dart';
import 'package:worknow/core/ui/banani_responsive.dart';

void main() {
  group('BananiSwipeActionMetrics', () {
    test('uses scale-to-fit on very narrow widths', () {
      final metrics = BananiSwipeActionMetrics.forMaxWidth(180);
      expect(metrics.scaleToFit, isTrue);
      expect(metrics.smallChipSize, lessThan(36));
    });

    test('uses full size on wide widths', () {
      final metrics = BananiSwipeActionMetrics.forMaxWidth(400);
      expect(metrics.scaleToFit, isTrue);
      expect(metrics.largeChipSize, 48);
    });
  });
}
