import '../presentation/models/swipe_feed_page.dart';
import '../presentation/models/swipe_discovery_filters.dart';
import '../presentation/models/swipe_profile_card_item.dart';

class SwipeFeedRepository {
  const SwipeFeedRepository();
  static const int slowQueryThresholdMs = 120;
  static const double _readyNowBoost = 0.35;

  static const List<SwipeProfileCardItem> _allCards = [
    SwipeProfileCardItem(
      id: 'worker_1',
      title: 'Emily Carter',
      imageUrl: 'https://i.pravatar.cc/800?img=5',
      role: 'Barista',
      payLabel: '\$22/hr',
      distanceLabel: '2.3 km',
      availabilityLabel: 'Evening availability',
      skillsLabel: 'Coffee prep, Customer service',
      ratingLabel: '4.8',
      isVerified: true,
      identityBadge: 'Top rated',
      visaStatus: 'authorized',
      isReadyNow: true,
      readyNowExpiresAtEpochMs: 4102444800000,
    ),
    SwipeProfileCardItem(
      id: 'worker_2',
      title: 'Liam Thompson',
      imageUrl: 'https://i.pravatar.cc/800?img=12',
      role: 'Warehouse Assistant',
      payLabel: '£18/hr',
      distanceLabel: '5.8 km',
      availabilityLabel: 'Full-time',
      skillsLabel: 'Picking, Packing, Inventory',
      ratingLabel: '4.6',
      isVerified: true,
      visaStatus: 'authorized',
      isReadyNow: false,
    ),
    SwipeProfileCardItem(
      id: 'worker_3',
      title: 'Olivia Bennett',
      imageUrl: 'https://i.pravatar.cc/800?img=32',
      role: 'Retail Assistant',
      payLabel: '\$17/hr',
      distanceLabel: '1.2 km',
      availabilityLabel: 'Weekends',
      skillsLabel: 'POS, Cash handling, Merchandising',
      ratingLabel: '4.9',
      isVerified: true,
      identityBadge: 'Fast responder',
      visaStatus: 'needs_sponsorship',
      isReadyNow: true,
      readyNowExpiresAtEpochMs: 1704067200000,
    ),
    SwipeProfileCardItem(
      id: 'worker_4',
      title: 'Noah Hughes',
      imageUrl: 'https://i.pravatar.cc/800?img=15',
      role: 'Kitchen Helper',
      payLabel: '£15/hr',
      distanceLabel: '3.4 km',
      availabilityLabel: 'Morning shifts',
      skillsLabel: 'Prep, Cleaning, Team support',
      ratingLabel: '4.5',
      visaStatus: 'authorized',
      isReadyNow: false,
    ),
    SwipeProfileCardItem(
      id: 'worker_5',
      title: 'Ava Morgan',
      imageUrl: 'https://i.pravatar.cc/800?img=47',
      role: 'Care Assistant',
      payLabel: '\$27/hr',
      distanceLabel: '6.9 km',
      availabilityLabel: 'Night shifts',
      skillsLabel: 'Elder care, Mobility support',
      ratingLabel: '4.7',
      isVerified: true,
      visaStatus: 'authorized',
      isReadyNow: true,
      readyNowExpiresAtEpochMs: 4102444800000,
    ),
    SwipeProfileCardItem(
      id: 'worker_6',
      title: 'Jack Wilson',
      imageUrl: 'https://i.pravatar.cc/800?img=58',
      role: 'Delivery Rider',
      payLabel: '£16/hr',
      distanceLabel: '4.1 km',
      availabilityLabel: 'Flexible',
      skillsLabel: 'Route navigation, Time management',
      ratingLabel: '4.4',
      visaStatus: 'needs_sponsorship',
      isReadyNow: false,
    ),
    SwipeProfileCardItem(
      id: 'worker_7',
      title: 'Sophie Davies',
      imageUrl: 'https://i.pravatar.cc/800?img=41',
      role: 'Receptionist',
      payLabel: '\$19/hr',
      distanceLabel: '2.8 km',
      availabilityLabel: 'Weekdays',
      skillsLabel: 'Front desk, Scheduling',
      ratingLabel: '4.6',
      identityBadge: 'Interview-ready',
      visaStatus: 'authorized',
      isReadyNow: true,
      readyNowExpiresAtEpochMs: 4102444800000,
    ),
    SwipeProfileCardItem(
      id: 'worker_8',
      title: 'Ethan Clarke',
      imageUrl: 'https://i.pravatar.cc/800?img=66',
      role: 'Storekeeper',
      payLabel: '£17/hr',
      distanceLabel: '8.2 km',
      availabilityLabel: 'Full-time',
      skillsLabel: 'Stock checks, Audits',
      ratingLabel: '4.3',
      visaStatus: 'authorized',
      isReadyNow: false,
    ),
    SwipeProfileCardItem(
      id: 'worker_9',
      title: 'Grace Turner',
      imageUrl: 'https://i.pravatar.cc/800?img=49',
      role: 'Hostess',
      payLabel: '\$16/hr',
      distanceLabel: '1.9 km',
      availabilityLabel: 'Evenings',
      skillsLabel: 'Guest handling, Communication',
      ratingLabel: '4.8',
      isVerified: true,
      visaStatus: 'needs_sponsorship',
      isReadyNow: true,
      readyNowExpiresAtEpochMs: 1704067200000,
    ),
  ];
  static final List<_IndexedCard> _indexedCards = _allCards
      .map((card) => _IndexedCard.fromCard(card))
      .toList(growable: false);

  Future<SwipeFeedPage> fetchPage({
    required int cursor,
    required int pageSize,
    required SwipeDiscoveryFilters filters,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 220));
    final stopwatch = Stopwatch()..start();
    final normalizedFilters = _NormalizedFilters.fromFilters(filters);
    final rankedCandidates = _indexedCards
        .where((indexed) => _matchesFilters(indexed, normalizedFilters))
        .toList(growable: false)
      ..sort((a, b) => b.rankingScore.compareTo(a.rankingScore));
    final start = cursor.clamp(0, rankedCandidates.length);
    final targetEnd = start + pageSize;
    final probeEnd = targetEnd + 1;
    final items = <SwipeProfileCardItem>[];
    final scannedCount = _indexedCards.length;
    var filteredCount = 0;

    for (final indexed in rankedCandidates) {
      if (filteredCount >= start && filteredCount < targetEnd) {
        items.add(indexed.card);
      }
      filteredCount += 1;
      if (filteredCount >= probeEnd) {
        // Stop after probing one extra match to determine hasMore.
        break;
      }
    }

    final hasMore = filteredCount > targetEnd;
    final nextCursor = hasMore ? targetEnd : null;
    stopwatch.stop();
    return SwipeFeedPage(
      items: items,
      nextCursor: nextCursor,
      hasMore: hasMore,
      scannedCount: scannedCount,
      filteredCount: filteredCount,
      queryDurationMs: stopwatch.elapsedMilliseconds,
    );
  }

  bool _matchesFilters(_IndexedCard card, _NormalizedFilters filters) {
    final matchesDistance = card.distanceKm <= filters.maxDistanceKm;
    final matchesPay = card.pay >= filters.minPay && card.pay <= filters.maxPay;
    final matchesRole =
        filters.roleCategory == null || card.role == filters.roleCategory;
    final matchesSkills = filters.skills.isEmpty ||
        filters.skills.every((requiredSkill) => card.skills.contains(requiredSkill));
    final matchesAvailability = filters.availabilityWindows.isEmpty ||
        filters.availabilityWindows.contains(card.availability);
    final matchesVisa =
        filters.visaStatus == null || card.visaStatus == filters.visaStatus;

    return matchesDistance &&
        matchesPay &&
        matchesRole &&
        matchesSkills &&
        matchesAvailability &&
        matchesVisa;
  }

}

class _IndexedCard {
  const _IndexedCard({
    required this.card,
    required this.distanceKm,
    required this.pay,
    required this.role,
    required this.availability,
    required this.skills,
    required this.visaStatus,
    required this.rankingScore,
  });

  factory _IndexedCard.fromCard(SwipeProfileCardItem card) {
    final rating = _parseNumber(card.ratingLabel ?? '0');
    final nowEpochMs = DateTime.now().millisecondsSinceEpoch;
    final isReadyNowActive = card.isReadyNow &&
        (card.readyNowExpiresAtEpochMs ?? 0) > nowEpochMs;
    final readyNowBoost = isReadyNowActive ? SwipeFeedRepository._readyNowBoost : 0.0;
    final rankingScore = rating + readyNowBoost;
    return _IndexedCard(
      card: card,
      distanceKm: _parseNumber(card.distanceLabel),
      pay: _parseNumber(card.payLabel),
      role: card.role.trim().toLowerCase(),
      availability: card.availabilityLabel.trim().toLowerCase(),
      skills: card.skillsLabel
          .split(',')
          .map((value) => value.trim().toLowerCase())
          .where((value) => value.isNotEmpty)
          .toSet(),
      visaStatus: (card.visaStatus ?? '').trim().toLowerCase(),
      rankingScore: rankingScore,
    );
  }

  final SwipeProfileCardItem card;
  final double distanceKm;
  final double pay;
  final String role;
  final String availability;
  final Set<String> skills;
  final String visaStatus;
  final double rankingScore;

  static double _parseNumber(String raw) {
    final match = RegExp(r'(\d+(\.\d+)?)').firstMatch(raw);
    if (match == null) return 0;
    return double.tryParse(match.group(1) ?? '') ?? 0;
  }
}

class _NormalizedFilters {
  const _NormalizedFilters({
    required this.maxDistanceKm,
    required this.minPay,
    required this.maxPay,
    required this.roleCategory,
    required this.skills,
    required this.availabilityWindows,
    required this.visaStatus,
  });

  factory _NormalizedFilters.fromFilters(SwipeDiscoveryFilters filters) {
    return _NormalizedFilters(
      maxDistanceKm: filters.maxDistanceKm,
      minPay: filters.minPay,
      maxPay: filters.maxPay,
      roleCategory: filters.roleCategory?.trim().toLowerCase(),
      skills: filters.skills.map((value) => value.trim().toLowerCase()).toSet(),
      availabilityWindows: filters.availabilityWindows
          .map((value) => value.trim().toLowerCase())
          .toSet(),
      visaStatus: filters.visaStatus?.trim().toLowerCase(),
    );
  }

  final double maxDistanceKm;
  final int minPay;
  final int maxPay;
  final String? roleCategory;
  final Set<String> skills;
  final Set<String> availabilityWindows;
  final String? visaStatus;
}

