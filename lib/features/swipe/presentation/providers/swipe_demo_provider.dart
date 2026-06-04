import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/swipe_profile_card_item.dart';

final swipeDemoCardsProvider = Provider<List<SwipeProfileCardItem>>(
  (ref) => const [
    SwipeProfileCardItem(
      id: 'worker_1',
      title: 'Emily Carter',
      imageUrl: 'https://i.pravatar.cc/800?img=5',
      role: 'Barista',
      payLabel: '\$22/hr',
      distanceLabel: '2.3 km',
      availabilityLabel: 'Evening availability',
      skillsLabel: 'Coffee prep, Customer service',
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
    ),
  ],
);

