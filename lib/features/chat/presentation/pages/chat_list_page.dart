import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/firestore/firestore_stream_helpers.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/plain_tab_title.dart';
import '../../../../shared/presentation/widgets/banani_app_shell.dart';
import '../../../../core/ui/app_async_state.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../swipe/domain/match_id_utils.dart';
import '../../../swipe/presentation/utils/mutual_match_chat_unlock_handler.dart';
import '../../data/chat_conversations_list_cache.dart';
import '../../data/watch_conversations_for_user.dart';
import '../../data/services/chat_participant_avatar_resolver.dart';
import '../../data/services/chat_participant_display_name_resolver.dart';
import '../widgets/chat_participant_avatar.dart';
import '../../domain/models/chat_conversation.dart';
import '../../domain/chat_conversation_unread.dart';
import '../../domain/models/chat_message_type.dart';
import '../../../swipe/presentation/utils/mutual_match_chat_refresh.dart';
import '../providers/chat_providers.dart';

// ---------------------------------------------------------------------------
// Shared Chat List Page (worker + employer)
// ---------------------------------------------------------------------------

class ChatListPage extends ConsumerStatefulWidget {
  const ChatListPage({
    required this.accentColor,
    required this.gradientColors,
    required this.heading,
    required this.subheading,
    required this.emptyStateBody,
    this.splitMatchesAndMessages = false,
    this.isEmployerView = false,
    super.key,
  });

  final Color accentColor;
  final List<Color> gradientColors;
  final String heading;
  final String subheading;
  final String emptyStateBody;

  /// When true, new matches (no messages yet) appear above ongoing conversations.
  final bool splitMatchesAndMessages;

  /// Used when repairing conversations from match docs on first load.
  final bool isEmployerView;

  @override
  ConsumerState<ChatListPage> createState() => _ChatListPageState();
}

class _ChatListPageState extends ConsumerState<ChatListPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  var _repairAttempted = false;
  var _repairRetryCount = 0;
  Timer? _repairRetryTimer;
  var _serverRefreshAttempted = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_repairConversationsFromMatches());
    });
  }

  @override
  void dispose() {
    _repairRetryTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _forceServerConversationRefresh(String uid) async {
    if (_serverRefreshAttempted || uid.isEmpty) return;
    _serverRefreshAttempted = true;
    try {
      final conversations = await fetchConversationsForUserMerged(
        firestore: ref.read(firebaseFirestoreProvider),
        requesterUid: uid,
        preferCache: false,
      );
      ChatConversationsListCache.instance.put(uid, conversations);
      refreshChatListsAfterMatch(ref);
      if (mounted) setState(() {});
    } catch (_) {}
  }

  Future<void> _repairConversationsFromMatches() async {
    if (_repairAttempted) return;
    _repairAttempted = true;

    final authUser = ref.read(authRepositoryProvider).getCurrentUser();
    if (authUser == null || !mounted) return;

    final firestore = ref.read(firebaseFirestoreProvider);
    List<QueryDocumentSnapshot<Map<String, dynamic>>> matchDocs;
    try {
      matchDocs = (await firestore
              .collection('matches')
              .where('participantUids', arrayContains: authUser.uid)
              .limit(80)
              .get())
          .docs;
    } on FirebaseException {
      return;
    }

    final existingConversationIds = {
      for (final conversation in ref.read(chatConversationsProvider).valueOrNull ??
          ChatConversationsListCache.instance.get(authUser.uid) ??
          const <ChatConversation>[])
        conversation.id.trim(),
    };

    var repairedAny = false;
    for (final doc in matchDocs) {
      if (!mounted) return;
      final matchId = doc.id.trim();
      if (matchId.isEmpty) continue;
      final conversationId =
          MatchIdUtils.conversationDocumentIdFromMatchId(matchId);
      if (existingConversationIds.contains(conversationId)) continue;
      repairedAny = true;
      await ensureChatUnlockedForMatchDoc(
        ref: ref,
        matchId: matchId,
        currentUid: authUser.uid,
        refreshLists: false,
      );
    }
    if (repairedAny && mounted) {
      refreshAfterMatchRealtime(ref);
    }
  }

  Future<void> _repairConversationsFromMatchesRetry() async {
    final authUser = ref.read(authRepositoryProvider).getCurrentUser();
    if (authUser == null || !mounted) return;
    final firestore = ref.read(firebaseFirestoreProvider);
    List<QueryDocumentSnapshot<Map<String, dynamic>>> matchDocs;
    try {
      matchDocs = (await firestore
              .collection('matches')
              .where('participantUids', arrayContains: authUser.uid)
              .limit(80)
              .get())
          .docs;
    } on FirebaseException {
      return;
    }

    final existingConversationIds = {
      for (final conversation in ref.read(chatConversationsProvider).valueOrNull ??
          ChatConversationsListCache.instance.get(authUser.uid) ??
          const <ChatConversation>[])
        conversation.id.trim(),
    };

    var repairedAny = false;
    for (final doc in matchDocs) {
      if (!mounted) return;
      final matchId = doc.id.trim();
      if (matchId.isEmpty) continue;
      final conversationId =
          MatchIdUtils.conversationDocumentIdFromMatchId(matchId);
      if (existingConversationIds.contains(conversationId)) continue;
      repairedAny = true;
      await ensureChatUnlockedForMatchDoc(
        ref: ref,
        matchId: matchId,
        currentUid: authUser.uid,
        refreshLists: false,
      );
    }
    if (repairedAny && mounted) {
      refreshAfterMatchRealtime(ref);
    }
  }

  void _scheduleRepairRetryIfNeeded({required bool showEmpty}) {
    if (!showEmpty || _repairRetryCount >= 5) return;
    if (_repairRetryTimer?.isActive ?? false) return;
    _repairRetryTimer = Timer(const Duration(milliseconds: 900), () async {
      if (!mounted) return;
      _repairRetryCount += 1;
      _serverRefreshAttempted = false;
      await _repairConversationsFromMatchesRetry();
      if (!mounted) return;
      refreshAfterMatchRealtime(ref);
      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(chatConversationsRefreshSignalProvider);
    final authUser = ref.watch(authStateChangesProvider).valueOrNull;
    if (authUser == null) {
      return const Scaffold(
        body: AppEmptyState(message: 'Sign in to view chats.'),
      );
    }

    final conversationsAsync = ref.watch(chatConversationsProvider);
    final cachedConversations =
        ChatConversationsListCache.instance.get(authUser.uid) ??
        const <ChatConversation>[];
    final conversations =
        conversationsAsync.valueOrNull ?? cachedConversations;
    final showLoading =
        conversationsAsync.isLoading && conversations.isEmpty;
    final showEmpty = conversations.isEmpty &&
        (!conversationsAsync.hasError ||
            (conversationsAsync.error != null &&
                isFirestorePermissionDenied(conversationsAsync.error!)));

    if (showEmpty) {
      _scheduleRepairRetryIfNeeded(showEmpty: true);
      unawaited(_forceServerConversationRefresh(authUser.uid));
    }

    if (conversations.isNotEmpty) {
      unawaited(_prefetchDisplayNames(conversations, authUser.uid));
    }

    final filtered = _searchQuery.isEmpty
        ? conversations
        : conversations
              .where(
                (c) => _resolvedDisplayName(ref, c, authUser.uid)
                    .toLowerCase()
                    .contains(_searchQuery.toLowerCase()),
              )
              .toList();

    return Scaffold(
      backgroundColor: BananiTabPalette.background,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: _ChatHeader(
              accentColor: widget.accentColor,
              gradientColors: widget.gradientColors,
              heading: widget.heading,
              subheading: widget.subheading,
              unreadCount: _totalUnread(conversations, authUser.uid),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 16)),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _SearchBar(
                controller: _searchController,
                onChanged: (v) => setState(() => _searchQuery = v),
                accentColor: widget.accentColor,
              ),
            ),
          ),
          if (showLoading) ...[
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              ),
            ),
          ] else if (conversationsAsync.hasError && conversations.isEmpty) ...[
            SliverToBoxAdapter(
              child: AppErrorState(
                message:
                    'Could not load conversations. Pull to refresh or try again.',
                onRetry: () {
                  refreshAfterMatchRealtime(ref);
                },
              ),
            ),
          ] else if (showEmpty) ...[
            SliverToBoxAdapter(
              child: _EmptyChatsPlaceholder(
                accentColor: widget.accentColor,
                body: widget.emptyStateBody,
              ),
            ),
          ] else if (_searchQuery.isNotEmpty && filtered.isEmpty) ...[
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Center(
                  child: Text(
                    'No conversations match your search.',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
          ] else ...[
            ..._conversationListSlivers(
              filtered: filtered,
              currentUid: authUser.uid,
            ),
          ],
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  Future<void> _prefetchDisplayNames(
    List<ChatConversation> conversations,
    String currentUid,
  ) async {
    if (conversations.isEmpty) return;
    final participants = conversations
        .map((c) {
          final otherId = otherParticipantUid(
            participantUids: c.participantUids,
            currentUid: currentUid,
          );
          if (otherId.isEmpty) return null;
          return (
            participantUid: otherId,
            workerUid: c.workerUid,
            employerUid: c.employerUid,
          );
        })
        .whereType<({String participantUid, String? workerUid, String? employerUid})>()
        .toList();
    if (participants.isEmpty) return;
    await Future.wait([
      ref
          .read(chatParticipantDisplayNameResolverProvider)
          .prefetchForConversations(participants: participants),
      ref
          .read(chatParticipantAvatarResolverProvider)
          .prefetchForConversations(participants: participants),
    ]);
    if (!mounted) return;
    for (final c in conversations) {
      final otherId = otherParticipantUid(
        participantUids: c.participantUids,
        currentUid: currentUid,
      );
      if (otherId.isEmpty) continue;
      final params = chatParticipantParams(
        participantUid: otherId,
        workerUid: c.workerUid,
        employerUid: c.employerUid,
      );
      ref.invalidate(chatParticipantDisplayNameProvider(params));
      ref.invalidate(chatParticipantAvatarProvider(params));
    }
  }

  Future<void> _openChat(ChatConversation conversation, String currentUid) async {
    var conv = conversation;
    final matchId = conversation.matchId.trim();
    if (matchId.isNotEmpty) {
      try {
        final repo = ref.read(chatRepositoryProvider);
        conv = await repo.fetchConversationByMatchId(
              matchId: matchId,
              requesterUid: currentUid,
            ) ??
            await repo.createConversationForMatch(
              matchId: matchId,
              requesterUid: currentUid,
            );
      } catch (_) {
        // Open with list conversation if ensure fails.
      }
    }

    final conversationId = conv.id.trim();
    if (conversationId.isEmpty) return;

    final otherId = otherParticipantUid(
      participantUids: conv.participantUids,
      currentUid: currentUid,
    );
    final params = chatParticipantParams(
      participantUid: otherId,
      workerUid: conv.workerUid,
      employerUid: conv.employerUid,
    );

    var name = 'Chat';
    try {
      name = await ref
          .read(chatParticipantDisplayNameProvider(params).future)
          .timeout(const Duration(seconds: 4));
    } catch (_) {}

    if (!mounted) return;
    await context.push(
      '/chat/$conversationId?name=${Uri.encodeComponent(name)}',
    );
  }

  String _resolvedDisplayName(
    WidgetRef ref,
    ChatConversation c,
    String currentUid,
  ) {
    final otherId = otherParticipantUid(
      participantUids: c.participantUids,
      currentUid: currentUid,
    );
    return ref
            .watch(
              chatParticipantDisplayNameProvider((
                participantUid: otherId,
                workerUid: c.workerUid,
                employerUid: c.employerUid,
              )),
            )
            .valueOrNull ??
        '…';
  }

  int _totalUnread(List<ChatConversation> conversations, String currentUid) {
    return ChatConversationUnread.countUnreadConversations(
      conversations: conversations,
      currentUid: currentUid,
    );
  }

  List<Widget> _conversationListSlivers({
    required List<ChatConversation> filtered,
    required String currentUid,
  }) {
    const sectionTitleStyle = TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w700,
      color: BananiTabPalette.textMuted,
      letterSpacing: 1.1,
    );

    Widget tileSliver(List<ChatConversation> items) {
      return SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, i) => _ConversationTile(
            conversation: items[i],
            currentUid: currentUid,
            accentColor: widget.accentColor,
            onTap: () => unawaited(_openChat(items[i], currentUid)),
          ),
          childCount: items.length,
        ),
      );
    }

    Widget sectionTitle(String title) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: Text(title, style: sectionTitleStyle),
        ),
      );
    }

    if (!widget.splitMatchesAndMessages) {
      return [
        const SliverToBoxAdapter(child: SizedBox(height: 16)),
        sectionTitle(_searchQuery.isEmpty ? 'Your Matches' : 'Search Results'),
        tileSliver(filtered),
      ];
    }

    final matches =
        filtered.where((c) => c.lastMessageText == null).toList(growable: false);
    final messages =
        filtered.where((c) => c.lastMessageText != null).toList(growable: false);

    final slivers = <Widget>[const SliverToBoxAdapter(child: SizedBox(height: 16))];

    if (_searchQuery.isNotEmpty) {
      slivers
        ..add(sectionTitle('Search Results'))
        ..add(tileSliver(filtered));
      return slivers;
    }

    if (matches.isNotEmpty) {
      slivers.add(
        SliverToBoxAdapter(
          child: _NewMatchesRow(
            matches: matches,
            currentUid: currentUid,
            accentColor: widget.accentColor,
            onOpen: (c) => unawaited(_openChat(c, currentUid)),
          ),
        ),
      );
    }
    if (messages.isNotEmpty) {
      slivers
        ..add(sectionTitle('ACTIVE CONVERSATIONS'))
        ..add(tileSliver(messages));
    }

    return slivers;
  }
}

// ---------------------------------------------------------------------------
// New matches — horizontal avatar row
// ---------------------------------------------------------------------------
class _NewMatchesRow extends ConsumerWidget {
  const _NewMatchesRow({
    required this.matches,
    required this.currentUid,
    required this.accentColor,
    required this.onOpen,
  });

  final List<ChatConversation> matches;
  final String currentUid;
  final Color accentColor;
  final ValueChanged<ChatConversation> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: Text(
            'NEW MATCHES (${matches.length})',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: accentColor,
              letterSpacing: 1.1,
            ),
          ),
        ),
        SizedBox(
          height: 96,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: matches.length,
            separatorBuilder: (_, separatorIndex) => const SizedBox(width: 16),
            itemBuilder: (context, index) {
              return _NewMatchAvatarItem(
                conversation: matches[index],
                currentUid: currentUid,
                accentColor: accentColor,
                onTap: () => onOpen(matches[index]),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        const Divider(
          height: 1,
          thickness: 1,
          color: BananiTabPalette.border,
          indent: 20,
          endIndent: 20,
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _NewMatchAvatarItem extends ConsumerWidget {
  const _NewMatchAvatarItem({
    required this.conversation,
    required this.currentUid,
    required this.accentColor,
    required this.onTap,
  });

  final ChatConversation conversation;
  final String currentUid;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final otherId = otherParticipantUid(
      participantUids: conversation.participantUids,
      currentUid: currentUid,
    );
    final displayName = ref
        .watch(
          chatParticipantDisplayNameProvider((
            participantUid: otherId,
            workerUid: conversation.workerUid,
            employerUid: conversation.employerUid,
          )),
        )
        .when(
          data: (name) => name,
          loading: () => '…',
          error: (_, _) => 'Unknown',
        );
    final avatarLetter =
        displayName.isNotEmpty ? displayName[0].toUpperCase() : '?';
    final avatarColor = _colorFromId(conversation.id);
    final avatarParams = chatParticipantParams(
      participantUid: otherId,
      workerUid: conversation.workerUid,
      employerUid: conversation.employerUid,
    );

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 72,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ChatParticipantAvatar(
              params: avatarParams,
              size: 56,
              letter: avatarLetter,
              fallbackColor: avatarColor,
              gradientRing: [
                accentColor,
                accentColor.withValues(alpha: 0.65),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              displayName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: BananiTabPalette.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _colorFromId(String id) {
    final palette = [
      AppTheme.primaryTeal,
      AppTheme.plumAccent,
      AppTheme.emeraldAccent,
      AppTheme.success,
      AppTheme.warning,
      AppTheme.error,
      AppTheme.textSecondary,
      AppTheme.elevated,
    ];
    final hash = id.codeUnits.fold(0, (prev, curr) => prev + curr);
    return palette[hash % palette.length];
  }
}

// ---------------------------------------------------------------------------
// Header
// ---------------------------------------------------------------------------
class _ChatHeader extends StatelessWidget {
  const _ChatHeader({
    required this.accentColor,
    required this.gradientColors,
    required this.heading,
    required this.subheading,
    required this.unreadCount,
  });

  final Color accentColor;
  final List<Color> gradientColors;
  final String heading;
  final String subheading;
  final int unreadCount;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Container(
      padding: EdgeInsets.fromLTRB(20, top + 16, 20, 16),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: BananiTabPalette.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            PlainTabTitle.display(heading),
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: BananiTabPalette.textPrimary,
              letterSpacing: -0.4,
            ),
          ),
          if (subheading.trim().isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              subheading,
              style: const TextStyle(
                fontSize: 12,
                color: BananiTabPalette.textMuted,
                height: 1.35,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Search bar
// ---------------------------------------------------------------------------
class _SearchBar extends StatelessWidget {
  const _SearchBar({
    required this.controller,
    required this.onChanged,
    required this.accentColor,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(color: AppTheme.elevated),
        boxShadow: AppTheme.subtleShadow,
      ),
      child: Row(
        children: [
          Icon(Icons.search_rounded, color: AppTheme.textSecondary, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              style: const TextStyle(fontSize: 14, color: AppTheme.textPrimary),
              decoration: InputDecoration(
                hintText: 'Search conversations...',
                border: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                hintStyle: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Conversation tile
// ---------------------------------------------------------------------------
class _ConversationTile extends ConsumerWidget {
  const _ConversationTile({
    required this.conversation,
    required this.currentUid,
    required this.accentColor,
    required this.onTap,
  });

  final ChatConversation conversation;
  final String currentUid;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = conversation;
    final isNewMatch = c.lastMessageText == null;
    final hasUnread = _hasUnread(c, currentUid);
    final otherId = otherParticipantUid(
      participantUids: c.participantUids,
      currentUid: currentUid,
    );
    final displayName = ref
        .watch(
          chatParticipantDisplayNameProvider((
            participantUid: otherId,
            workerUid: c.workerUid,
            employerUid: c.employerUid,
          )),
        )
        .when(
          data: (name) => name,
          loading: () => '…',
          error: (_, _) => 'Unknown',
        );
    final avatarLetter = displayName.isNotEmpty
        ? displayName[0].toUpperCase()
        : '?';
    final avatarColor = _colorFromId(c.id);
    final avatarParams = chatParticipantParams(
      participantUid: otherId,
      workerUid: c.workerUid,
      employerUid: c.employerUid,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: BananiTabPalette.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: hasUnread
                  ? accentColor.withValues(alpha: 0.35)
                  : BananiTabPalette.border.withValues(alpha: 0.6),
            ),
          ),
          child: Row(
            children: [
              // Avatar
              Stack(
                children: [
                  ChatParticipantAvatar(
                    params: avatarParams,
                    size: 54,
                    letter: avatarLetter,
                    fallbackColor: avatarColor,
                    borderRadius: BorderRadius.circular(17),
                  ),
                  if (isNewMatch)
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          color: AppTheme.warning,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            displayName,
                            style: TextStyle(
                              fontWeight: hasUnread
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                              fontSize: 14.5,
                              color: AppTheme.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _formatTime(c.lastMessageAt ?? c.createdAt),
                          style: TextStyle(
                            fontSize: 11,
                            color: hasUnread
                                ? accentColor
                                : AppTheme.textSecondary,
                            fontWeight: hasUnread
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    if (isNewMatch)
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.warning.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(
                                AppTheme.radiusSm,
                              ),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.favorite_rounded,
                                  size: 11,
                                  color: AppTheme.warning,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  'New Match!',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.warning,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Start chatting…',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppTheme.textSecondary,
                                fontStyle: FontStyle.italic,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      )
                    else
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              _lastMessagePreview(c, currentUid),
                              style: TextStyle(
                                fontSize: 12.5,
                                color: hasUnread
                                    ? AppTheme.textPrimary
                                    : AppTheme.textSecondary,
                                fontWeight: hasUnread
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (hasUnread)
                            Container(
                              width: 20,
                              height: 20,
                              decoration: BoxDecoration(
                                color: accentColor,
                                shape: BoxShape.circle,
                              ),
                              child: const Center(
                                child: Text(
                                  '1',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool _hasUnread(ChatConversation c, String uid) {
    return ChatConversationUnread.hasUnreadInbound(
      conversation: c,
      currentUid: uid,
    );
  }

  String _lastMessagePreview(ChatConversation c, String currentUid) {
    final text = c.lastMessageText ?? '';
    if (text.isEmpty) {
      switch (c.lastMessageType) {
        case ChatMessageType.image:
          return ChatConversationUnread.previewForList(
            conversation: c,
            currentUid: currentUid,
            messagePreview: '📷 Photo',
          );
        case ChatMessageType.document:
          return ChatConversationUnread.previewForList(
            conversation: c,
            currentUid: currentUid,
            messagePreview: '📄 Document',
          );
        default:
          return 'Start chatting…';
      }
    }
    return ChatConversationUnread.previewForList(
      conversation: c,
      currentUid: currentUid,
      messagePreview: text,
    );
  }

  String _formatTime(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 1) return 'now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) {
      final h = dt.hour.toString().padLeft(2, '0');
      final m = dt.minute.toString().padLeft(2, '0');
      return '$h:$m';
    }
    if (diff.inDays == 1) return 'Yesterday';
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    if (diff.inDays < 7) return days[dt.weekday - 1];
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[dt.month - 1]} ${dt.day}';
  }

  Color _colorFromId(String id) {
    final palette = [
      AppTheme.primaryTeal,
      AppTheme.plumAccent,
      AppTheme.emeraldAccent,
      AppTheme.success,
      AppTheme.warning,
      AppTheme.error,
      AppTheme.textSecondary,
      AppTheme.elevated,
    ];
    final hash = id.codeUnits.fold(0, (prev, curr) => prev + curr);
    return palette[hash % palette.length];
  }
}

// ---------------------------------------------------------------------------
// Empty placeholder
// ---------------------------------------------------------------------------
class _EmptyChatsPlaceholder extends StatelessWidget {
  const _EmptyChatsPlaceholder({
    required this.accentColor,
    required this.body,
  });

  final Color accentColor;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(48),
      child: Column(
        children: [
          const SizedBox(height: 24),
          Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.chat_bubble_outline_rounded,
              size: 42,
              color: accentColor.withValues(alpha: 0.5),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'No conversations yet',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppTheme.textPrimary,
            ),
          ),
          if (body.trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              body,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                color: AppTheme.textSecondary,
                height: 1.5,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
