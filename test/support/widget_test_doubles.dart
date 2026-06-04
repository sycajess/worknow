import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:worknow/features/auth/domain/models/auth_user.dart';
import 'package:worknow/features/auth/domain/models/user_profile.dart';
import 'package:worknow/features/auth/domain/repositories/auth_repository.dart';
import 'package:worknow/features/chat/domain/models/chat_conversation.dart';
import 'package:worknow/features/chat/domain/models/chat_message.dart';
import 'package:worknow/features/chat/domain/repositories/chat_repository.dart';
import 'package:worknow/features/scheduling/domain/models/schedule_appointment.dart';
import 'package:worknow/features/scheduling/domain/models/schedule_proposal.dart';
import 'package:worknow/features/scheduling/domain/models/schedule_response_action.dart';
import 'package:worknow/features/scheduling/domain/repositories/schedule_proposal_repository.dart';

/// In-memory secure storage for widget tests (avoids platform plugins).
final class MemorySecureStorage extends FlutterSecureStorage {
  MemorySecureStorage([Map<String, String>? seed]) : _values = {...?seed};

  final Map<String, String> _values;

  @override
  Future<String?> read({
    required String key,
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async =>
      _values[key];

  @override
  Future<void> write({
    required String key,
    required String? value,
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (value == null) {
      _values.remove(key);
      return;
    }
    _values[key] = value;
  }
}

/// Lightweight doubles for widget smoke tests (no Firebase).
final class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.user});

  final AuthUser? user;

  @override
  Stream<AuthUser?> authStateChanges() => Stream<AuthUser?>.value(user);

  @override
  AuthUser? getCurrentUser() => user;

  @override
  Future<UserProfile?> getUserProfile(String uid) async => null;

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<AuthUser> signInWithGoogle() async => throw UnimplementedError();

  @override
  Future<void> signOut() async {}

  @override
  Future<AuthUser> signUp({
    required String email,
    required String password,
    String? displayName,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<void> upsertUserProfile(UserProfile profile) async {}
}

final class FakeChatRepository implements ChatRepository {
  FakeChatRepository({
    required this.conversation,
    this.messages = const <ChatMessage>[],
  });

  final ChatConversation conversation;
  final List<ChatMessage> messages;

  @override
  Stream<List<ChatConversation>> watchConversationsForUser({
    required String requesterUid,
  }) => Stream<List<ChatConversation>>.value(<ChatConversation>[conversation]);

  @override
  Future<ChatConversation?> fetchConversationByMatchId({
    required String matchId,
    required String requesterUid,
  }) async => conversation;

  @override
  Future<ChatConversation> createConversationForMatch({
    required String matchId,
    required String requesterUid,
  }) async => conversation;

  @override
  Future<void> sendMessage({
    required String conversationId,
    required String requesterUid,
    required ChatMessage message,
  }) async {}

  @override
  Future<void> markConversationRead({
    required String conversationId,
    required String requesterUid,
  }) async {}

  @override
  Stream<ChatConversation?> watchConversation({
    required String conversationId,
    required String requesterUid,
  }) => Stream<ChatConversation?>.value(conversation);

  @override
  Stream<List<ChatMessage>> watchMessages({
    required String conversationId,
    required String requesterUid,
    int limit = 50,
  }) => Stream<List<ChatMessage>>.value(messages);
}

final class FakeScheduleProposalRepository
    implements ScheduleProposalRepository {
  @override
  Future<void> cancelAppointment({
    required String appointmentId,
    required String updaterUid,
    String? note,
  }) async {}

  @override
  Future<void> createProposal({
    required String conversationId,
    required String matchId,
    required String proposerUid,
    required DateTime proposedAt,
    required String scheduleType,
    required String? jobId,
    String? note,
  }) async {}

  @override
  Future<void> rescheduleAppointment({
    required String appointmentId,
    required String updaterUid,
    required DateTime newScheduledAt,
    String? note,
  }) async {}

  @override
  Future<void> respondToProposal({
    required String proposalId,
    required String responderUid,
    required ScheduleResponseAction action,
    DateTime? counterProposedAt,
    String? note,
  }) async {}

  @override
  Stream<List<ScheduleAppointment>> watchAppointmentsByConversation(
    String conversationId,
  ) => Stream<List<ScheduleAppointment>>.value(const <ScheduleAppointment>[]);

  @override
  Stream<List<ScheduleProposal>> watchByConversation(String conversationId) =>
      Stream<List<ScheduleProposal>>.value(const <ScheduleProposal>[]);
}
