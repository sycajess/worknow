import '../domain/models/chat_conversation.dart';

/// In-memory cache of the user's conversation list for fast chat tab reopen.
final class ChatConversationsListCache {
  ChatConversationsListCache._();

  static final ChatConversationsListCache instance =
      ChatConversationsListCache._();

  static const Duration ttl = Duration(minutes: 15);

  final Map<String, _Entry> _entries = <String, _Entry>{};

  List<ChatConversation>? get(String requesterUid) {
    final entry = _entries[requesterUid.trim()];
    if (entry == null) return null;
    if (DateTime.now().difference(entry.insertedAt) > ttl) {
      _entries.remove(requesterUid.trim());
      return null;
    }
    return List<ChatConversation>.from(entry.conversations);
  }

  void put(String requesterUid, List<ChatConversation> conversations) {
    final uid = requesterUid.trim();
    if (uid.isEmpty) return;
    _entries[uid] = _Entry(
      conversations: List<ChatConversation>.from(conversations),
      insertedAt: DateTime.now(),
    );
  }

  void clearForUser(String requesterUid) {
    _entries.remove(requesterUid.trim());
  }
}

class _Entry {
  _Entry({required this.conversations, required this.insertedAt});

  final List<ChatConversation> conversations;
  final DateTime insertedAt;
}
