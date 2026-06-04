import 'package:flutter_test/flutter_test.dart';
import 'package:worknow/features/swipe/presentation/models/swipe_discovery_filters.dart';

void main() {
  group('SwipeDiscoveryFilters', () {
    test('defaults have no active filters', () {
      expect(SwipeDiscoveryFilters.defaults().hasActiveFilters, isFalse);
    });

    test('hasActiveFilters when distance tightened', () {
      expect(
        SwipeDiscoveryFilters.defaults()
            .copyWith(maxDistanceKm: 5)
            .hasActiveFilters,
        isTrue,
      );
    });

    test('toMap roundtrips via fromMap', () {
      final original = SwipeDiscoveryFilters.defaults().copyWith(
        maxDistanceKm: 7,
        minPay: 50,
        maxPay: 200,
        roleCategory: 'Barista',
        skills: {'a', 'b'},
        availabilityWindows: {'evenings'},
        visaStatus: 'authorized',
      );
      final restored = SwipeDiscoveryFilters.fromMap(original.toMap());
      expect(restored.maxDistanceKm, original.maxDistanceKm);
      expect(restored.minPay, original.minPay);
      expect(restored.maxPay, original.maxPay);
      expect(restored.roleCategory, original.roleCategory);
      expect(restored.skills, original.skills);
      expect(restored.availabilityWindows, original.availabilityWindows);
      expect(restored.visaStatus, original.visaStatus);
    });
  });
}
