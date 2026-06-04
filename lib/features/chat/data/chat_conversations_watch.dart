import 'dart:async';

import '../domain/models/chat_conversation.dart';
import '../domain/repositories/chat_repository.dart';
import 'chat_conversations_list_cache.dart';

/// Emits cached conversations immediately, then live updates from Firestore.
Stream<List<ChatConversation>> watchConversationsWithCache({
  required ChatRepository repository,
  required String requesterUid,
}) {
  final uid = requesterUid.trim();
  final cached = ChatConversationsListCache.instance.get(uid);

  Stream<List<ChatConversation>> live() {
    return repository.watchConversationsForUser(requesterUid: uid).map(
      (conversations) {
        ChatConversationsListCache.instance.put(uid, conversations);
        return conversations;
      },
    );
  }

  return Stream.multi((controller) {
    if (cached != null && cached.isNotEmpty) {
      controller.add(cached);
    }
    final subscription = live().listen(
      controller.add,
      onError: controller.addError,
    );
    controller.onCancel = subscription.cancel;
  });
}
