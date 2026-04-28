import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/swipe_profile_card_item.dart';

final swipeDemoCardsProvider = Provider<List<SwipeProfileCardItem>>(
  (ref) => const [
    SwipeProfileCardItem(
      id: 'worker_1',
      title: 'Ama Boateng',
      role: 'Barista',
      payLabel: 'GHS 120/day',
      distanceLabel: '2.3 km',
      availabilityLabel: 'Evening availability',
      skillsLabel: 'Coffee prep, Customer service',
    ),
    SwipeProfileCardItem(
      id: 'worker_2',
      title: 'Kojo Mensah',
      role: 'Warehouse Assistant',
      payLabel: 'GHS 180/day',
      distanceLabel: '5.8 km',
      availabilityLabel: 'Full-time',
      skillsLabel: 'Picking, Packing, Inventory',
    ),
    SwipeProfileCardItem(
      id: 'worker_3',
      title: 'Esi Armah',
      role: 'Retail Assistant',
      payLabel: 'GHS 95/day',
      distanceLabel: '1.2 km',
      availabilityLabel: 'Weekends',
      skillsLabel: 'POS, Cash handling, Merchandising',
    ),
  ],
);
