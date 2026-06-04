import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/models/employer_incoming_worker_like_entry.dart';
import 'swipe_action_providers.dart';

final employerIncomingWorkerLikesProvider =
    StreamProvider<List<EmployerIncomingWorkerLikeEntry>>((ref) {
  final user = ref.watch(authStateChangesProvider).valueOrNull;
  if (user == null) {
    return Stream.value(const <EmployerIncomingWorkerLikeEntry>[]);
  }
  return ref
      .watch(swipeActionRepositoryProvider)
      .watchEmployerIncomingWorkerLikes(user.uid);
});
