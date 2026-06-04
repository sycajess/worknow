import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../chat/presentation/providers/chat_providers.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/mutual_match_chat_unlock.dart';
import '../../data/mutual_match_evaluator.dart';

final mutualMatchEvaluatorProvider = Provider<MutualMatchEvaluator>(
  (ref) => MutualMatchEvaluator(),
);

final mutualMatchChatUnlockProvider = Provider<MutualMatchChatUnlock>((ref) {
  return MutualMatchChatUnlock(
    firestore: ref.watch(firebaseFirestoreProvider),
    chatRepository: ref.watch(chatRepositoryProvider),
  );
});
