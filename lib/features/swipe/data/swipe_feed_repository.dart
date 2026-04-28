import '../presentation/models/swipe_feed_page.dart';
import '../presentation/models/swipe_profile_card_item.dart';

class SwipeFeedRepository {
  const SwipeFeedRepository();

  static const List<SwipeProfileCardItem> _allCards = [
    SwipeProfileCardItem(
      id: 'worker_1',
      title: 'Ama Boateng',
      role: 'Barista',
      payLabel: 'GHS 120/day',
      distanceLabel: '2.3 km',
      availabilityLabel: 'Evening availability',
      skillsLabel: 'Coffee prep, Customer service',
      ratingLabel: '4.8',
      isVerified: true,
      identityBadge: 'Top rated',
    ),
    SwipeProfileCardItem(
      id: 'worker_2',
      title: 'Kojo Mensah',
      role: 'Warehouse Assistant',
      payLabel: 'GHS 180/day',
      distanceLabel: '5.8 km',
      availabilityLabel: 'Full-time',
      skillsLabel: 'Picking, Packing, Inventory',
      ratingLabel: '4.6',
      isVerified: true,
    ),
    SwipeProfileCardItem(
      id: 'worker_3',
      title: 'Esi Armah',
      role: 'Retail Assistant',
      payLabel: 'GHS 95/day',
      distanceLabel: '1.2 km',
      availabilityLabel: 'Weekends',
      skillsLabel: 'POS, Cash handling, Merchandising',
      ratingLabel: '4.9',
      isVerified: true,
      identityBadge: 'Fast responder',
    ),
    SwipeProfileCardItem(
      id: 'worker_4',
      title: 'Yaw Kusi',
      role: 'Kitchen Helper',
      payLabel: 'GHS 110/day',
      distanceLabel: '3.4 km',
      availabilityLabel: 'Morning shifts',
      skillsLabel: 'Prep, Cleaning, Team support',
      ratingLabel: '4.5',
    ),
    SwipeProfileCardItem(
      id: 'worker_5',
      title: 'Naa Quartey',
      role: 'Care Assistant',
      payLabel: 'GHS 210/day',
      distanceLabel: '6.9 km',
      availabilityLabel: 'Night shifts',
      skillsLabel: 'Elder care, Mobility support',
      ratingLabel: '4.7',
      isVerified: true,
    ),
    SwipeProfileCardItem(
      id: 'worker_6',
      title: 'Kobby Frimpong',
      role: 'Delivery Rider',
      payLabel: 'GHS 130/day',
      distanceLabel: '4.1 km',
      availabilityLabel: 'Flexible',
      skillsLabel: 'Route navigation, Time management',
      ratingLabel: '4.4',
    ),
    SwipeProfileCardItem(
      id: 'worker_7',
      title: 'Akua Danquah',
      role: 'Receptionist',
      payLabel: 'GHS 145/day',
      distanceLabel: '2.8 km',
      availabilityLabel: 'Weekdays',
      skillsLabel: 'Front desk, Scheduling',
      ratingLabel: '4.6',
      identityBadge: 'Interview-ready',
    ),
    SwipeProfileCardItem(
      id: 'worker_8',
      title: 'Selorm Amegashie',
      role: 'Storekeeper',
      payLabel: 'GHS 160/day',
      distanceLabel: '8.2 km',
      availabilityLabel: 'Full-time',
      skillsLabel: 'Stock checks, Audits',
      ratingLabel: '4.3',
    ),
    SwipeProfileCardItem(
      id: 'worker_9',
      title: 'Abena Owusu',
      role: 'Hostess',
      payLabel: 'GHS 100/day',
      distanceLabel: '1.9 km',
      availabilityLabel: 'Evenings',
      skillsLabel: 'Guest handling, Communication',
      ratingLabel: '4.8',
      isVerified: true,
    ),
  ];

  Future<SwipeFeedPage> fetchPage({
    required int cursor,
    required int pageSize,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 220));
    final start = cursor.clamp(0, _allCards.length);
    final end = (start + pageSize).clamp(0, _allCards.length);
    final items = _allCards.sublist(start, end);
    final nextCursor = end >= _allCards.length ? null : end;
    return SwipeFeedPage(
      items: items,
      nextCursor: nextCursor,
      hasMore: nextCursor != null,
    );
  }
}
