import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/swipe_action_repository.dart';

final swipeActionRepositoryProvider = Provider<SwipeActionRepository>(
  (ref) => SwipeActionRepository(ref.watch(firebaseFirestoreProvider)),
);

