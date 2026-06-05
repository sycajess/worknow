import "dart:async";

import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:firebase_storage/firebase_storage.dart";

import "../../../auth/presentation/providers/auth_providers.dart";
import "../../data/chat_conversations_watch.dart";
import "../../data/repositories/chat_presence_repository.dart";
import "../../domain/models/chat_conversation.dart";
import "../../data/repositories/firebase_chat_repository.dart";
import "../../data/services/chat_participant_avatar_resolver.dart";
import "../../data/services/chat_participant_display_name_resolver.dart";
import "../../data/services/default_chat_service.dart";
import "../../domain/repositories/chat_repository.dart";
import "../../domain/services/chat_service.dart";

final chatParticipantDisplayNameResolverProvider =
    Provider<ChatParticipantDisplayNameResolver>(
  (ref) => ChatParticipantDisplayNameResolver(
    ref.watch(firebaseFirestoreProvider),
  ),
);

/// Resolves worker full name or employer company name for chat list / headers.
final chatParticipantDisplayNameProvider = FutureProvider.family<String,
    ({String participantUid, String? workerUid, String? employerUid})>(
  (ref, params) {
    return ref.watch(chatParticipantDisplayNameResolverProvider).resolve(
          participantUid: params.participantUid,
          workerUid: params.workerUid,
          employerUid: params.employerUid,
        );
  },
);

final chatParticipantAvatarResolverProvider =
    Provider<ChatParticipantAvatarResolver>(
  (ref) => ChatParticipantAvatarResolver(
    ref.watch(firebaseFirestoreProvider),
  ),
);

final chatParticipantAvatarProvider = FutureProvider.family<String?,
    ChatParticipantParams>(
  (ref, params) {
    return ref.watch(chatParticipantAvatarResolverProvider).resolve(
          participantUid: params.participantUid,
          workerUid: params.workerUid,
          employerUid: params.employerUid,
        );
  },
);

final chatRepositoryProvider = Provider<ChatRepository>(
  (ref) => FirebaseChatRepository(ref.watch(firebaseFirestoreProvider)),
);

/// Single live conversation list for the signed-in user (worker or employer).
final chatConversationsProvider = StreamProvider<List<ChatConversation>>((ref) {
  ref.keepAlive();
  final user = ref.watch(authStateChangesProvider).valueOrNull;
  if (user == null) {
    return Stream<List<ChatConversation>>.value(const []);
  }
  return watchConversationsWithCache(
    repository: ref.watch(chatRepositoryProvider),
    requesterUid: user.uid,
  );
});

final chatPresenceRepositoryProvider = Provider<ChatPresenceRepository>(
  (ref) => ChatPresenceRepository(ref.watch(firebaseFirestoreProvider)),
);

/// Keeps `presence/{uid}.lastSeenAt` fresh while the user is signed in.
final chatPresenceHeartbeatProvider = Provider<void>((ref) {
  Timer? timer;

  void stop() {
    timer?.cancel();
    timer = null;
  }

  ref.onDispose(stop);

  ref.listen(authStateChangesProvider, (previous, next) {
    stop();
    final uid = next.valueOrNull?.uid.trim() ?? '';
    if (uid.isEmpty) return;

    final repo = ref.read(chatPresenceRepositoryProvider);
    unawaited(repo.pulse(uid));
    timer = Timer.periodic(const Duration(seconds: 45), (_) {
      unawaited(repo.pulse(uid));
    });
  }, fireImmediately: true);
});

final chatParticipantLastSeenProvider =
    StreamProvider.family<DateTime?, String>((ref, participantUid) {
  final trimmed = participantUid.trim();
  if (trimmed.isEmpty) {
    return Stream.value(null);
  }
  return ref.watch(chatPresenceRepositoryProvider).watchLastSeen(trimmed);
});

final chatServiceProvider = Provider<ChatService>(
  (ref) => DefaultChatService(ref.watch(chatRepositoryProvider)),
);

final chatStorageProvider = Provider<FirebaseStorage>(
  (ref) => FirebaseStorage.instance,
);

