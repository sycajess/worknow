import 'package:flutter_test/flutter_test.dart';
import 'package:worknow/features/swipe/data/swipe_feed_repository.dart';
import 'package:worknow/features/swipe/presentation/models/swipe_discovery_filters.dart';

void main() {
  group('SwipeFeedRepository (match ranking / filters)', () {
    const repo = SwipeFeedRepository();

    test('fetchPage returns workers within distance filter', () async {
      final page = await repo.fetchPage(
        cursor: 0,
        pageSize: 20,
        filters: SwipeDiscoveryFilters.defaults().copyWith(maxDistanceKm: 3),
      );
      expect(page.items, isNotEmpty);
      for (final card in page.items) {
        final km = RegExp(
          r'(\d+(\.\d+)?)',
        ).firstMatch(card.distanceLabel)?.group(1);
        expect(double.parse(km!), lessThanOrEqualTo(3.1));
      }
    });

    test('pagination advances cursor when more matches exist', () async {
      final first = await repo.fetchPage(
        cursor: 0,
        pageSize: 2,
        filters: SwipeDiscoveryFilters.defaults(),
      );
      expect(first.nextCursor, isNotNull);
      final second = await repo.fetchPage(
        cursor: first.nextCursor!,
        pageSize: 2,
        filters: SwipeDiscoveryFilters.defaults(),
      );
      expect(
        second.items.map((e) => e.id).toSet(),
        isNot(first.items.map((e) => e.id).toSet()),
      );
    });
  });
}
