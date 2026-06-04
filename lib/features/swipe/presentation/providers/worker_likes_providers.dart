import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/models/worker_swipe_like_entry.dart';
import 'swipe_action_providers.dart';

final workerOutgoingLikesProvider =
    StreamProvider<List<WorkerSwipeLikeEntry>>((ref) {
  final user = ref.watch(authStateChangesProvider).valueOrNull;
  if (user == null) {
    return Stream.value(const <WorkerSwipeLikeEntry>[]);
  }
  return ref
      .watch(swipeActionRepositoryProvider)
      .watchWorkerOutgoingLikes(user.uid);
});

final workerIncomingLikesProvider =
    StreamProvider<List<WorkerSwipeLikeEntry>>((ref) {
  final user = ref.watch(authStateChangesProvider).valueOrNull;
  if (user == null) {
    return Stream.value(const <WorkerSwipeLikeEntry>[]);
  }
  return ref
      .watch(swipeActionRepositoryProvider)
      .watchWorkerIncomingLikes(user.uid);
});
