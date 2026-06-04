import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:async';

import '../../../../core/job/job_posting_title_resolver.dart';
import '../../../../core/logging/app_logger.dart';
import '../../../../core/errors/user_safe_error.dart';
import '../../../../core/media/media_image_compress.dart';
import '../../../../core/media/media_upload_limits.dart';
import '../../../../core/media/media_upload_rejected_exception.dart';
import '../../../../core/sync/action_sync.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/app_async_state.dart';
import '../../../../core/ui/responsive_content.dart';
import '../../../../core/ui/worknow_snackbar.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../contracts_payroll/data/contracts_payroll_repository.dart';
import '../../../contracts_payroll/domain/models/work_contract.dart';
import '../../../contracts_payroll/presentation/providers/contracts_payroll_providers.dart';
import '../../../ratings/presentation/providers/rating_providers.dart';
import '../../../scheduling/domain/repositories/schedule_proposal_repository.dart';
import '../../../scheduling/domain/models/schedule_proposal.dart';
import '../../../scheduling/domain/models/schedule_appointment.dart';
import '../../../scheduling/domain/models/schedule_appointment_status.dart';
import '../../../scheduling/domain/models/schedule_proposal_status.dart';
import '../../../scheduling/domain/models/schedule_response_action.dart';
import '../../../scheduling/presentation/providers/scheduling_providers.dart';
import '../../../video_call/domain/models/video_call_session.dart';
import '../../../video_call/presentation/pages/video_call_page.dart';
import '../../../video_call/presentation/providers/video_call_providers.dart';
import '../../data/services/chat_participant_display_name_resolver.dart';
import '../../domain/chat_conversation_unread.dart';
import '../../domain/chat_message_receipt_logic.dart';
import '../../domain/models/chat_message_receipt_state.dart';
import '../widgets/chat_contact_profile_sheet.dart';
import '../widgets/chat_message_receipt_icon.dart';
import '../../domain/repositories/chat_repository.dart';
import '../../domain/models/chat_conversation.dart';
import '../../domain/models/chat_message.dart';
import '../../domain/models/chat_message_type.dart';
import '../providers/chat_providers.dart';

class ChatPage extends ConsumerStatefulWidget {
  const ChatPage({
    required this.conversationId,
    this.otherParticipantName,
    super.key,
  });

  static const String routeName = 'chat';
  static const String routePath = '/chat/:conversationId';

  final String conversationId;
  final String? otherParticipantName;

  @override
  ConsumerState<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends ConsumerState<ChatPage> {
  static const int _pageSize = 30;

  final TextEditingController _composerController = TextEditingController();
  final List<_OptimisticMessage> _optimisticMessages = <_OptimisticMessage>[];
  bool _isSending = false;
  bool _isUploadingAttachment = false;
  double _attachmentUploadProgress = 0;
  int _messageLimit = _pageSize;
  String? _sendError;
  ChatConversation? _activeConversation;
  bool _isUpdatingSchedule = false;
  final Set<String> _openingAttachmentUrls = <String>{};
  final Set<String> _ratingPromptedAppointments = <String>{};
  final Set<String> _ratingReminderQueuedAppointments = <String>{};
  String? _callerRole;
  String? _lastRoleMatchId;
  bool _hasMatchedConversation = false;
  bool _trackedChatOpened = false;
  DateTime? _lastMarkReadPulse;

  String? _boundConversationId;
  int _boundMessageLimit = 0;
  Stream<ChatConversation?>? _conversationStream;
  Stream<List<ChatMessage>>? _messagesStream;
  Stream<List<WorkContract>>? _contractStream;
  Stream<List<ScheduleProposal>>? _proposalStream;
  Stream<List<ScheduleAppointment>>? _appointmentStream;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_trackChatOpenedEvent());
    });
  }

  @override
  void dispose() {
    _composerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authUser = ref.watch(authRepositoryProvider).getCurrentUser();
    if (authUser == null) {
      return const Scaffold(
        body: AppEmptyState(message: 'Sign in to access chat.'),
      );
    }

    final repository = ref.watch(chatRepositoryProvider);
    _bindChatStreams(
      repository: repository,
      requesterUid: authUser.uid,
      scheduleRepository: ref.read(scheduleProposalRepositoryProvider),
      contractsRepository: ref.read(contractsPayrollRepositoryProvider),
    );
    final conversationStream = _conversationStream!;
    final messagesStream = _messagesStream!;
    final proposalStream = _proposalStream!;
    final appointmentStream = _appointmentStream!;
    final contractStream = _contractStream!;
    final latestCallAsync = ref.watch(
      latestConversationCallProvider(widget.conversationId),
    );
    final latestCall = mergeVideoCallWithLocalOverride(
      streamCall: latestCallAsync.valueOrNull,
      localOverride: ref.watch(
        videoCallLocalOverrideProvider(widget.conversationId),
      ),
    );
    final hasMatch = _hasMatchedConversation;
    final callIconEnabled =
        hasMatch &&
        !_isSending &&
        !_isUploadingAttachment &&
        (latestCall == null || latestCall.isTerminal);
    final callButtonTooltip = _callerRole == 'employer'
        ? 'Start Candidate Interview'
        : 'Start Video Interview';

    final displayName = _headerDisplayName(ref, authUser.uid);
    final avatarLetter = displayName.isNotEmpty
        ? displayName[0].toUpperCase()
        : '?';

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Column(
        children: [
          // ── Beautiful Header ─────────────────────────────────────────────
          _ChatThreadHeader(
            displayName: displayName,
            avatarLetter: avatarLetter,
            onBack: () => Navigator.of(context).pop(),
            onProfileTap: () => _openChatContactProfile(
              currentUid: authUser.uid,
              displayName: displayName,
            ),
            onVideoCall: callIconEnabled
                ? () => _handleVideoCallTap(
                    currentUid: authUser.uid,
                    displayName: displayName,
                  )
                : null,
            videoCallTooltip: callButtonTooltip,
            onSchedule: (_isSending || _isUploadingAttachment)
                ? null
                : () => _openScheduleQuickAction(currentUid: authUser.uid),
          ),

          // ── Message list ─────────────────────────────────────────────────
          Expanded(
            child: ResponsiveContent(
              maxWidth: 900,
              child: StreamBuilder<ChatConversation?>(
                stream: conversationStream,
                builder: (context, conversationSnapshot) {
                  if (conversationSnapshot.hasError) {
                    return AppErrorState(
                      message: 'Could not load conversation.',
                      onRetry: () => setState(() {}),
                    );
                  }
                  if (!conversationSnapshot.hasData) {
                    return const AppLoadingState();
                  }
                  final conversation = conversationSnapshot.data;
                  if (conversation == null) {
                    return AppErrorState(
                      message: 'Conversation not found.',
                      onRetry: () => setState(() {}),
                    );
                  }
                  _syncConversationMeta(conversation);
                  _markConversationReadIfNeeded(
                    requesterUid: authUser.uid,
                  );
                  _maybeResolveCallerRole(
                    matchId: conversation.matchId,
                    currentUid: authUser.uid,
                  );

                  return StreamBuilder<List<ChatMessage>>(
                    stream: messagesStream,
                    builder: (context, messagesSnapshot) {
                      if (messagesSnapshot.hasError) {
                        return AppErrorState(
                          message: 'Could not load messages.',
                          onRetry: () => setState(() {}),
                        );
                      }
                      if (!messagesSnapshot.hasData) {
                        return const AppLoadingState();
                      }

                      final remoteMessages = messagesSnapshot.data!;
                      final mergedMessages = _mergeMessages(
                        remoteMessages: remoteMessages,
                        optimistic: _optimisticMessages,
                      );

                      if (mergedMessages.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 80,
                                height: 80,
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryTeal.withValues(
                                    alpha: 0.12,
                                  ),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.favorite_rounded,
                                  color: AppTheme.primaryTeal,
                                  size: 36,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'You matched with $displayName!',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Start chatting to kick things off.',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      return ListView.builder(
                        reverse: true,
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                        itemCount: mergedMessages.length + 1,
                        itemBuilder: (context, index) {
                          if (index == mergedMessages.length) {
                            return Center(
                              child: TextButton.icon(
                                onPressed: () =>
                                    setState(() => _messageLimit += _pageSize),
                                icon: const Icon(Icons.history, size: 16),
                                label: const Text(
                                  'Load older messages',
                                  style: TextStyle(fontSize: 12),
                                ),
                              ),
                            );
                          }
                          final message = mergedMessages[index];
                          final isMine = ChatConversationUnread.uidEquals(
                            message.senderUid,
                            authUser.uid,
                          );
                          final otherUid = otherParticipantUid(
                            participantUids: conversation.participantUids,
                            currentUid: authUser.uid,
                          );
                          final otherLastSeen = ref
                              .watch(
                                chatParticipantLastSeenProvider(otherUid),
                              )
                              .valueOrNull;
                          final receiptState = isMine
                              ? ChatMessageReceiptLogic.resolve(
                                  message: message,
                                  currentUid: authUser.uid,
                                  conversation: conversation,
                                  otherParticipantLastSeen: otherLastSeen,
                                )
                              : null;
                          return _MessageBubble(
                            message: message,
                            isMine: isMine,
                            timeText: _formatTimestamp(message.createdAt),
                            receiptState: receiptState,
                            isOpeningAttachment: _isOpeningAttachmentForMessage(
                              message,
                            ),
                            onOpenAttachment: _handleOpenAttachment,
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ),

          // ── Schedule proposal / appointment banners ───────────────────────
          StreamBuilder<List<WorkContract>>(
            stream: contractStream,
            builder: (context, snapshot) {
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const SizedBox.shrink();
              }
              return _ContractStatusCard(contract: snapshot.data!.first);
            },
          ),
          StreamBuilder<List<ScheduleProposal>>(
            stream: proposalStream,
            builder: (context, snapshot) {
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const SizedBox.shrink();
              }
              final proposal = snapshot.data!.first;
              return _ScheduleProposalCard(
                proposal: proposal,
                currentUid: authUser.uid,
                isUpdating: _isUpdatingSchedule,
                onAccept: () => _respondToProposal(
                  proposalId: proposal.id,
                  currentUid: authUser.uid,
                  action: ScheduleResponseAction.accept,
                ),
                onDecline: () => _respondToProposal(
                  proposalId: proposal.id,
                  currentUid: authUser.uid,
                  action: ScheduleResponseAction.decline,
                ),
                onCounter: () => _respondWithCounter(
                  proposalId: proposal.id,
                  currentUid: authUser.uid,
                ),
              );
            },
          ),
          StreamBuilder<List<ScheduleAppointment>>(
            stream: appointmentStream,
            builder: (context, snapshot) {
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const SizedBox.shrink();
              }
              final appointment = snapshot.data!.first;
              _maybePromptRatingAfterCompletion(
                appointment: appointment,
                currentUid: authUser.uid,
              );
              return _ScheduleAppointmentCard(
                appointment: appointment,
                currentUid: authUser.uid,
                isUpdating: _isUpdatingSchedule,
                onReschedule: () => _rescheduleAppointment(
                  appointmentId: appointment.id,
                  currentUid: authUser.uid,
                ),
                onCancel: () => _cancelAppointment(
                  appointmentId: appointment.id,
                  currentUid: authUser.uid,
                ),
                onRate: () => _openRatingSheet(
                  appointment: appointment,
                  currentUid: authUser.uid,
                ),
              );
            },
          ),
          if (latestCall != null &&
              latestCall.involvesUser(authUser.uid) &&
              !latestCall.isTerminal)
            _IncomingCallBanner(
              call: latestCall,
              currentUid: authUser.uid,
              displayName: displayName,
              onAccept:
                  latestCall.status == VideoCallSessionStatus.ringing &&
                      latestCall.calleeUid.trim() == authUser.uid.trim()
                  ? () => _acceptIncomingCall(
                      call: latestCall,
                      currentUid: authUser.uid,
                      displayName: displayName,
                    )
                  : null,
              onDecline:
                  latestCall.status == VideoCallSessionStatus.ringing &&
                      latestCall.calleeUid.trim() == authUser.uid.trim()
                  ? () => _declineIncomingCall(
                      callId: latestCall.id,
                      currentUid: authUser.uid,
                    )
                  : null,
              onOpenActive: latestCall.status == VideoCallSessionStatus.active
                  ? () => _openVideoCallScreen(
                      call: latestCall,
                      currentUid: authUser.uid,
                      displayName: displayName,
                    )
                  : null,
              onOpenCall:
                  latestCall.status == VideoCallSessionStatus.ringing &&
                      latestCall.calleeUid.trim() != authUser.uid.trim()
                  ? () => _openVideoCallScreen(
                      call: latestCall,
                      currentUid: authUser.uid,
                      displayName: displayName,
                    )
                  : null,
              onCancel:
                  latestCall.status == VideoCallSessionStatus.ringing
                  ? () => _cancelRingingCall(
                      call: latestCall,
                      currentUid: authUser.uid,
                    )
                  : null,
              onEndActive: latestCall.status == VideoCallSessionStatus.active
                  ? () => _endActiveCall(
                      call: latestCall,
                      currentUid: authUser.uid,
                    )
                  : null,
            ),

          // ── Error / sync banners ──────────────────────────────────────────
          if (_sendError != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              color: AppTheme.surface,
              child: Row(
                children: [
                  const Icon(
                    Icons.error_outline,
                    color: AppTheme.error,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _sendError!,
                      style: const TextStyle(
                        color: AppTheme.error,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () async => _sendMessage(authUser.uid),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          if (_isUploadingAttachment)
            LinearProgressIndicator(
              value: _attachmentUploadProgress,
              backgroundColor: Colors.transparent,
              color: AppTheme.primaryTeal,
              minHeight: 3,
            ),

          // ── Beautiful Input Bar ───────────────────────────────────────────
          _ChatInputBar(
            controller: _composerController,
            isSending: _isSending,
            isUploadingAttachment: _isUploadingAttachment,
            onSend: () => _sendMessage(authUser.uid),
            onAttachPhoto: () => _pickAndUploadAttachment(
              currentUid: authUser.uid,
              kind: _AttachmentPickKind.photo,
            ),
            onAttachVideo: () => _pickAndUploadAttachment(
              currentUid: authUser.uid,
              kind: _AttachmentPickKind.video,
            ),
            onAttachDocument: () => _pickAndUploadAttachment(
              currentUid: authUser.uid,
              kind: _AttachmentPickKind.document,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _sendMessage(String currentUid) async {
    final text = _composerController.text.trim();
    if (text.isEmpty) return;

    final tempId = 'optimistic_${DateTime.now().microsecondsSinceEpoch}';
    final optimisticMessage = ChatMessage(
      id: tempId,
      conversationId: widget.conversationId,
      senderUid: currentUid,
      type: ChatMessageType.text,
      text: text,
      createdAt: DateTime.now(),
    );

    setState(() {
      _isSending = true;
      _sendError = null;
      _composerController.clear();
      _optimisticMessages.add(_OptimisticMessage(message: optimisticMessage));
    });

    try {
      await ref
          .read(actionSyncControllerProvider.notifier)
          .runWithRetry(
            () => ref
                .read(chatServiceProvider)
                .sendTextMessage(
                  conversationId: widget.conversationId,
                  senderUid: currentUid,
                  text: text,
                ),
          );
      if (!mounted) return;
      setState(() {
        _optimisticMessages.removeWhere((entry) => entry.message.id == tempId);
        _isSending = false;
      });
    } catch (error) {
      await ref
          .read(actionSyncControllerProvider.notifier)
          .enqueue(
            label: 'chat_send_text',
            action: () => ref
                .read(chatServiceProvider)
                .sendTextMessage(
                  conversationId: widget.conversationId,
                  senderUid: currentUid,
                  text: text,
                ),
          );
      if (!mounted) return;
      setState(() {
        _isSending = false;
        _sendError = userSafeErrorMessage(
          fallbackMessage: 'Unable to send message right now.',
          context: 'chat_send_text',
          error: error,
        );
        _optimisticMessages.removeWhere((entry) => entry.message.id == tempId);
        _composerController.text = text;
      });
    }
  }

  List<ChatMessage> _mergeMessages({
    required List<ChatMessage> remoteMessages,
    required List<_OptimisticMessage> optimistic,
  }) {
    final merged = <ChatMessage>[
      ...remoteMessages,
      ...optimistic.map((entry) => entry.message),
    ];
    merged.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return merged;
  }

  String _headerDisplayName(WidgetRef ref, String currentUid) {
    final fallback = widget.otherParticipantName?.trim();
    final conversation = _activeConversation;
    if (conversation == null) {
      return (fallback != null && fallback.isNotEmpty) ? fallback : 'Chat';
    }

    final otherId = otherParticipantUid(
      participantUids: conversation.participantUids,
      currentUid: currentUid,
    );
    if (otherId.isEmpty) {
      return (fallback != null && fallback.isNotEmpty) ? fallback : 'Chat';
    }

    return ref
            .watch(
              chatParticipantDisplayNameProvider((
                participantUid: otherId,
                workerUid: conversation.workerUid,
                employerUid: conversation.employerUid,
              )),
            )
            .valueOrNull ??
        fallback ??
        'Chat';
  }

  void _markConversationReadIfNeeded({required String requesterUid}) {
    final now = DateTime.now();
    if (_lastMarkReadPulse != null &&
        now.difference(_lastMarkReadPulse!) <
            const Duration(seconds: 3)) {
      return;
    }
    _lastMarkReadPulse = now;
    unawaited(
      ref.read(chatRepositoryProvider).markConversationRead(
            conversationId: widget.conversationId,
            requesterUid: requesterUid,
          ),
    );
  }

  String _formatTimestamp(DateTime dateTime) {
    final h = dateTime.hour.toString().padLeft(2, '0');
    final m = dateTime.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  Future<void> _handleVideoCallTap({
    required String currentUid,
    required String displayName,
  }) async {
    final conversation = _activeConversation;
    if (conversation == null || conversation.matchId.trim().isEmpty) {
      if (!mounted) return;
      context.showWorkNowSnackBar(
        'Video calls unlock after a confirmed match.',
        variant: WorkNowSnackBarVariant.info,
      );
      return;
    }
    final granted = await _ensureCallPermissions();
    if (!granted || !mounted) return;

    final participants = conversation.participantUids
        .where(
          (uid) => uid.trim().isNotEmpty && uid.trim() != currentUid.trim(),
        )
        .toList(growable: false);
    if (participants.isEmpty) return;
    final calleeUid = participants.first.trim();
    final contextInfo = await _loadSchedulingContext(
      conversation: conversation,
    );

    setState(() => _sendError = null);
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showWorkNowSnackBar('Calling employer...');
    final repo = ref.read(videoCallRepositoryProvider);
    final call = await repo.startCall(
      conversationId: widget.conversationId,
      matchId: conversation.matchId,
      callerUid: currentUid,
      calleeUid: calleeUid,
      jobId: contextInfo.jobId,
      jobTitle: contextInfo.jobTitle,
    );
    if (!mounted) return;
    await _openVideoCallScreen(
      call: call,
      currentUid: currentUid,
      displayName: displayName,
    );
  }

  Future<bool> _ensureCallPermissions() async {
    final camera = await Permission.camera.request();
    final mic = await Permission.microphone.request();
    final granted = camera.isGranted && mic.isGranted;
    if (granted) return true;
    if (!mounted) return false;
    context.showWorkNowSnackBar(
      'Camera and microphone permission are required for calls.',
      variant: WorkNowSnackBarVariant.warning,
    );
    return false;
  }

  Future<void> _acceptIncomingCall({
    required VideoCallSession call,
    required String currentUid,
    required String displayName,
  }) async {
    final granted = await _ensureCallPermissions();
    if (!granted) return;
    await ref
        .read(videoCallRepositoryProvider)
        .acceptCall(callId: call.id, currentUid: currentUid);
    if (!mounted) return;
    await _openVideoCallScreen(
      call: call,
      currentUid: currentUid,
      displayName: displayName,
    );
  }

  void _markCallEndedLocally({
    required VideoCallSession call,
    required String currentUid,
    required VideoCallSessionStatus status,
  }) {
    setLocalVideoCallOverride(
      ref,
      conversationId: widget.conversationId,
      call: call.copyWith(
        status: status,
        updatedAt: DateTime.now(),
        endedAt: DateTime.now(),
        endedBy: currentUid,
      ),
    );
  }

  Future<void> _cancelRingingCall({
    required VideoCallSession call,
    required String currentUid,
  }) async {
    _markCallEndedLocally(
      call: call,
      currentUid: currentUid,
      status: VideoCallSessionStatus.ended,
    );
    try {
      await ref.read(videoCallRepositoryProvider).endCall(
            callId: call.id,
            currentUid: currentUid,
          );
      ref.invalidate(latestConversationCallProvider(widget.conversationId));
      if (!mounted) return;
      context.showWorkNowSnackBar('Call cancelled.');
    } catch (error, stackTrace) {
      appLogger.e(
        'cancel ringing call failed callId=${call.id}',
        error: error,
        stackTrace: stackTrace,
      );
      if (!mounted) return;
      context.showWorkNowSnackBar(
        'Call ended on this device. Refresh if the banner comes back.',
      );
    }
  }

  Future<void> _endActiveCall({
    required VideoCallSession call,
    required String currentUid,
  }) async {
    _markCallEndedLocally(
      call: call,
      currentUid: currentUid,
      status: VideoCallSessionStatus.ended,
    );
    try {
      await ref.read(videoCallRepositoryProvider).endCall(
            callId: call.id,
            currentUid: currentUid,
          );
      ref.invalidate(latestConversationCallProvider(widget.conversationId));
    } catch (error, stackTrace) {
      appLogger.e(
        'end active call failed callId=${call.id}',
        error: error,
        stackTrace: stackTrace,
      );
      if (!mounted) return;
      context.showWorkNowSnackBar(
        'Call ended here. Refresh if the other side still shows ringing.',
      );
    }
  }

  Future<void> _declineIncomingCall({
    required String callId,
    required String currentUid,
  }) async {
    await ref
        .read(videoCallRepositoryProvider)
        .declineCall(callId: callId, currentUid: currentUid);
  }

  Future<void> _openVideoCallScreen({
    required VideoCallSession call,
    required String currentUid,
    required String displayName,
  }) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => VideoCallPage(
          callId: call.id,
          conversationId: widget.conversationId,
          currentUid: currentUid,
          displayName: displayName,
        ),
      ),
    );
  }

  void _openChatContactProfile({
    required String currentUid,
    required String displayName,
  }) {
    final conversation = _activeConversation;
    if (conversation == null) {
      WorkNowSnackBar.show(context, 'Profile will load once chat is ready.');
      return;
    }

    final trimmedCurrent = currentUid.trim();
    var workerUid = conversation.workerUid?.trim() ?? '';
    var employerUid = conversation.employerUid?.trim() ?? '';

    if (workerUid.isEmpty || employerUid.isEmpty) {
      for (final uid in conversation.participantUids) {
        final trimmed = uid.trim();
        if (trimmed.isEmpty || trimmed == trimmedCurrent) continue;
        if (workerUid.isEmpty && _callerRole == 'employer') {
          workerUid = trimmed;
        } else if (employerUid.isEmpty && _callerRole == 'worker') {
          employerUid = trimmed;
        }
      }
    }

    final viewerIsWorker =
        _callerRole == 'worker' ||
        (workerUid.isNotEmpty && trimmedCurrent == workerUid);

    unawaited(
      ChatContactProfileSheet.show(
        context,
        matchId: conversation.matchId,
        workerUid: workerUid,
        employerUid: employerUid,
        viewerIsWorker: viewerIsWorker,
        fallbackDisplayName: displayName,
      ),
    );
  }

  Future<void> _maybeResolveCallerRole({
    required String matchId,
    required String currentUid,
  }) async {
    final normalizedMatchId = matchId.trim();
    if (normalizedMatchId.isEmpty) return;
    if (_lastRoleMatchId == normalizedMatchId) return;
    _lastRoleMatchId = normalizedMatchId;
    try {
      final snapshot = await ref
          .read(firebaseFirestoreProvider)
          .collection('matches')
          .doc(normalizedMatchId)
          .get();
      final data = snapshot.data();
      if (data == null || !mounted) return;
      final workerUid = (data['workerUid'] as String? ?? '').trim();
      final role = workerUid == currentUid.trim() ? 'worker' : 'employer';
      if (!mounted) return;
      setState(() => _callerRole = role);
    } catch (_) {
      if (!mounted) return;
      setState(() => _callerRole = null);
    }
  }

  void _syncConversationMeta(ChatConversation conversation) {
    final hasMatch = conversation.matchId.trim().isNotEmpty;
    if (_activeConversation?.id == conversation.id &&
        _hasMatchedConversation == hasMatch) {
      _activeConversation = conversation;
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() {
        _activeConversation = conversation;
        _hasMatchedConversation = hasMatch;
      });
    });
  }

  Future<void> _openScheduleQuickAction({required String currentUid}) async {
    final conversation = _activeConversation;
    if (conversation == null) {
      setState(() {
        _sendError = 'Conversation context not ready yet.';
      });
      return;
    }

    final contextInfo = await _loadSchedulingContext(
      conversation: conversation,
    );
    if (!mounted) return;

    final draft = await showModalBottomSheet<_ScheduleDraft>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _ScheduleQuickActionSheet(contextInfo: contextInfo),
    );

    if (draft == null) return;

    try {
      setState(() {
        _isUpdatingSchedule = true;
        _sendError = null;
      });
      final note = _composerController.text.trim().isEmpty
          ? null
          : _composerController.text.trim();
      await ref
          .read(actionSyncControllerProvider.notifier)
          .runWithRetry(
            () => ref
                .read(scheduleProposalRepositoryProvider)
                .createProposal(
                  conversationId: widget.conversationId,
                  matchId: conversation.matchId,
                  proposerUid: currentUid,
                  proposedAt: draft.proposedAt,
                  scheduleType: draft.scheduleType,
                  jobId: contextInfo.jobId,
                  note: note,
                ),
          );
      unawaited(
        _trackAnalyticsEvent(
          eventType: 'schedule_created',
          actorUid: currentUid,
          payload: <String, dynamic>{
            'conversationId': widget.conversationId,
            'matchId': conversation.matchId,
            'scheduleType': draft.scheduleType,
          },
        ),
      );
      if (!mounted) return;
      setState(() {
        _isUpdatingSchedule = false;
        _composerController.clear();
      });
    } catch (error) {
      final note = _composerController.text.trim().isEmpty
          ? null
          : _composerController.text.trim();
      await ref
          .read(actionSyncControllerProvider.notifier)
          .enqueue(
            label: 'schedule_create_proposal',
            action: () => ref
                .read(scheduleProposalRepositoryProvider)
                .createProposal(
                  conversationId: widget.conversationId,
                  matchId: conversation.matchId,
                  proposerUid: currentUid,
                  proposedAt: draft.proposedAt,
                  scheduleType: draft.scheduleType,
                  jobId: contextInfo.jobId,
                  note: note,
                ),
          );
      unawaited(
        _trackAnalyticsEvent(
          eventType: 'schedule_created',
          actorUid: currentUid,
          payload: <String, dynamic>{
            'conversationId': widget.conversationId,
            'matchId': conversation.matchId,
            'scheduleType': draft.scheduleType,
          },
        ),
      );
      if (!mounted) return;
      setState(() {
        _isUpdatingSchedule = false;
        _sendError = userSafeErrorMessage(
          fallbackMessage: 'Could not create schedule proposal right now.',
          context: 'chat_schedule_create',
          error: error,
        );
      });
    }
  }

  Future<_SchedulingContext> _loadSchedulingContext({
    required ChatConversation conversation,
  }) async {
    final firestore = ref.read(firebaseFirestoreProvider);
    final nameResolver = ChatParticipantDisplayNameResolver(firestore);
    final participantNames = <String>[];
    for (final uid in conversation.participantUids) {
      final name = await nameResolver.resolve(
        participantUid: uid,
        workerUid: conversation.workerUid,
        employerUid: conversation.employerUid,
      );
      if (name.isNotEmpty && name != 'Unknown') {
        participantNames.add(name);
      }
    }
    final participantsLabel = participantNames.length >= 2
        ? participantNames.join(' ↔ ')
        : (participantNames.isNotEmpty
              ? participantNames.first
              : 'Matched participants');

    final matchId = conversation.matchId.trim();
    if (matchId.isEmpty) {
      return _SchedulingContext(
        participantsLabel: participantsLabel,
        jobId: null,
        jobTitle: null,
      );
    }

    try {
      final snapshot = await ref
          .read(firebaseFirestoreProvider)
          .collection('matches')
          .doc(matchId)
          .get();
      final data = snapshot.data();
      final jobId = data?['jobId'] as String?;
      final jobTitle = await resolveJobPostingTitle(firestore, jobId);
      return _SchedulingContext(
        participantsLabel: participantsLabel,
        jobId: jobId,
        jobTitle: jobTitle,
      );
    } catch (_) {
      return _SchedulingContext(
        participantsLabel: participantsLabel,
        jobId: null,
        jobTitle: null,
      );
    }
  }

  Future<void> _pickAndUploadAttachment({
    required String currentUid,
    required _AttachmentPickKind kind,
  }) async {
    final type = kind == _AttachmentPickKind.photo
        ? ChatMessageType.image
        : ChatMessageType.document;
    final allowedExtensions = switch (kind) {
      _AttachmentPickKind.photo => const <String>['jpg', 'jpeg', 'png', 'webp'],
      _AttachmentPickKind.video =>
        const <String>['mp4', 'mov', 'm4v', 'webm'],
      _AttachmentPickKind.document =>
        const <String>['pdf', 'doc', 'docx', 'txt'],
    };
    final result = await FilePicker.pickFiles(
      allowMultiple: false,
      type: FileType.custom,
      allowedExtensions: allowedExtensions,
      withData: true,
    );
    if (result == null || result.files.isEmpty) {
      return;
    }
    final file = result.files.first;
    final rawBytes = file.bytes;
    if (rawBytes == null || rawBytes.isEmpty) {
      setState(() {
        _sendError = 'Selected file is empty or unreadable.';
      });
      return;
    }

    Uint8List uploadBytes = Uint8List.fromList(rawBytes);
    if (type == ChatMessageType.image) {
      try {
        uploadBytes = await compressChatImageForUpload(uploadBytes);
      } on MediaUploadRejectedException catch (e) {
        setState(() {
          _sendError = e.message;
        });
        return;
      }
    } else if (uploadBytes.length > MediaUploadLimits.maxChatDocumentBytes) {
      setState(() {
        _sendError =
            'This file is too large (max ${MediaUploadLimits.formatMegabytes(MediaUploadLimits.maxChatDocumentBytes)} MB).';
      });
      return;
    }

    final originalName = file.name.trim().isEmpty
        ? 'attachment'
        : file.name.trim();
    final safeName = originalName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]+'), '_');
    final ext = _fileExtension(
      safeName,
      fallback: type == ChatMessageType.image ? 'jpg' : 'bin',
    );
    final path =
        'chat_attachments/${widget.conversationId}/${DateTime.now().millisecondsSinceEpoch}_${type.name}.$ext';
    final refStorage = ref.read(chatStorageProvider).ref().child(path);

    setState(() {
      _isUploadingAttachment = true;
      _attachmentUploadProgress = 0;
      _sendError = null;
    });

    try {
      final uploadSw = Stopwatch()..start();
      try {
        final task = refStorage.putData(uploadBytes);
        task.snapshotEvents.listen((snapshot) {
          if (!mounted) return;
          final total = snapshot.totalBytes == 0 ? 1 : snapshot.totalBytes;
          setState(() {
            _attachmentUploadProgress = snapshot.bytesTransferred / total;
          });
        });
        await task;
      } finally {
        uploadSw.stop();
      }

      final url = await refStorage.getDownloadURL();
      appLogger.i(
        'media_upload firebase_put chat_attachment_${type.name} '
        'ms=${uploadSw.elapsedMilliseconds} bytes=${uploadBytes.length} ok=true',
      );
      await ref
          .read(chatServiceProvider)
          .sendAttachmentMessage(
            conversationId: widget.conversationId,
            senderUid: currentUid,
            type: type,
            attachmentUrl: url,
            attachmentName: safeName,
            attachmentSizeBytes: uploadBytes.length,
            text: _composerController.text.trim().isEmpty
                ? null
                : _composerController.text.trim(),
          );
      if (!mounted) return;
      setState(() {
        _isUploadingAttachment = false;
        _attachmentUploadProgress = 0;
        _composerController.clear();
      });
    } catch (error, stackTrace) {
      if (!mounted) return;
      appLogger.e(
        'media_upload firebase_put chat_attachment_${type.name} failed',
        error: error,
        stackTrace: stackTrace,
      );
      setState(() {
        _isUploadingAttachment = false;
        _attachmentUploadProgress = 0;
        _sendError = userSafeErrorMessage(
          fallbackMessage: 'Attachment upload failed. Please try again.',
          context: 'chat_attachment_upload',
          error: error,
          stackTrace: stackTrace,
        );
      });
    }
  }

  String _fileExtension(String fileName, {required String fallback}) {
    final idx = fileName.lastIndexOf('.');
    if (idx == -1 || idx == fileName.length - 1) {
      return fallback;
    }
    return fileName.substring(idx + 1).toLowerCase();
  }

  Future<void> _respondToProposal({
    required String proposalId,
    required String currentUid,
    required ScheduleResponseAction action,
  }) async {
    try {
      setState(() {
        _isUpdatingSchedule = true;
        _sendError = null;
      });
      await ref
          .read(actionSyncControllerProvider.notifier)
          .runWithRetry(
            () => ref
                .read(scheduleProposalRepositoryProvider)
                .respondToProposal(
                  proposalId: proposalId,
                  responderUid: currentUid,
                  action: action,
                ),
          );
      if (!mounted) return;
      setState(() {
        _isUpdatingSchedule = false;
      });
    } catch (error) {
      await ref
          .read(actionSyncControllerProvider.notifier)
          .enqueue(
            label: 'schedule_respond_proposal',
            action: () => ref
                .read(scheduleProposalRepositoryProvider)
                .respondToProposal(
                  proposalId: proposalId,
                  responderUid: currentUid,
                  action: action,
                ),
          );
      if (!mounted) return;
      setState(() {
        _isUpdatingSchedule = false;
        _sendError = userSafeErrorMessage(
          fallbackMessage: 'Could not update the proposal right now.',
          context: 'chat_schedule_respond',
          error: error,
        );
      });
    }
  }

  Future<void> _respondWithCounter({
    required String proposalId,
    required String currentUid,
  }) async {
    final counterDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (counterDate == null || !mounted) return;
    final counterTime = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 9, minute: 0),
    );
    if (counterTime == null || !mounted) return;
    final counterDateTime = DateTime(
      counterDate.year,
      counterDate.month,
      counterDate.day,
      counterTime.hour,
      counterTime.minute,
    );

    try {
      setState(() {
        _isUpdatingSchedule = true;
        _sendError = null;
      });
      final note = _composerController.text.trim().isEmpty
          ? null
          : _composerController.text.trim();
      await ref
          .read(actionSyncControllerProvider.notifier)
          .runWithRetry(
            () => ref
                .read(scheduleProposalRepositoryProvider)
                .respondToProposal(
                  proposalId: proposalId,
                  responderUid: currentUid,
                  action: ScheduleResponseAction.counter,
                  counterProposedAt: counterDateTime,
                  note: note,
                ),
          );
      if (!mounted) return;
      setState(() {
        _isUpdatingSchedule = false;
      });
    } catch (error) {
      final note = _composerController.text.trim().isEmpty
          ? null
          : _composerController.text.trim();
      await ref
          .read(actionSyncControllerProvider.notifier)
          .enqueue(
            label: 'schedule_counter_proposal',
            action: () => ref
                .read(scheduleProposalRepositoryProvider)
                .respondToProposal(
                  proposalId: proposalId,
                  responderUid: currentUid,
                  action: ScheduleResponseAction.counter,
                  counterProposedAt: counterDateTime,
                  note: note,
                ),
          );
      if (!mounted) return;
      setState(() {
        _isUpdatingSchedule = false;
        _sendError = userSafeErrorMessage(
          fallbackMessage: 'Could not counter the proposal right now.',
          context: 'chat_schedule_counter',
          error: error,
        );
      });
    }
  }

  Future<void> _rescheduleAppointment({
    required String appointmentId,
    required String currentUid,
  }) async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (pickedDate == null || !mounted) return;
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 9, minute: 0),
    );
    if (pickedTime == null || !mounted) return;
    final nextDate = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime.hour,
      pickedTime.minute,
    );

    try {
      setState(() {
        _isUpdatingSchedule = true;
        _sendError = null;
      });
      final note = _composerController.text.trim().isEmpty
          ? null
          : _composerController.text.trim();
      await ref
          .read(actionSyncControllerProvider.notifier)
          .runWithRetry(
            () => ref
                .read(scheduleProposalRepositoryProvider)
                .rescheduleAppointment(
                  appointmentId: appointmentId,
                  updaterUid: currentUid,
                  newScheduledAt: nextDate,
                  note: note,
                ),
          );
      if (!mounted) return;
      setState(() {
        _isUpdatingSchedule = false;
      });
    } catch (error) {
      final note = _composerController.text.trim().isEmpty
          ? null
          : _composerController.text.trim();
      await ref
          .read(actionSyncControllerProvider.notifier)
          .enqueue(
            label: 'schedule_reschedule_appointment',
            action: () => ref
                .read(scheduleProposalRepositoryProvider)
                .rescheduleAppointment(
                  appointmentId: appointmentId,
                  updaterUid: currentUid,
                  newScheduledAt: nextDate,
                  note: note,
                ),
          );
      if (!mounted) return;
      setState(() {
        _isUpdatingSchedule = false;
        _sendError = userSafeErrorMessage(
          fallbackMessage: 'Could not reschedule appointment right now.',
          context: 'chat_schedule_reschedule',
          error: error,
        );
      });
    }
  }

  Future<void> _cancelAppointment({
    required String appointmentId,
    required String currentUid,
  }) async {
    try {
      setState(() {
        _isUpdatingSchedule = true;
        _sendError = null;
      });
      final note = _composerController.text.trim().isEmpty
          ? null
          : _composerController.text.trim();
      await ref
          .read(actionSyncControllerProvider.notifier)
          .runWithRetry(
            () => ref
                .read(scheduleProposalRepositoryProvider)
                .cancelAppointment(
                  appointmentId: appointmentId,
                  updaterUid: currentUid,
                  note: note,
                ),
          );
      if (!mounted) return;
      setState(() {
        _isUpdatingSchedule = false;
      });
    } catch (error) {
      final note = _composerController.text.trim().isEmpty
          ? null
          : _composerController.text.trim();
      await ref
          .read(actionSyncControllerProvider.notifier)
          .enqueue(
            label: 'schedule_cancel_appointment',
            action: () => ref
                .read(scheduleProposalRepositoryProvider)
                .cancelAppointment(
                  appointmentId: appointmentId,
                  updaterUid: currentUid,
                  note: note,
                ),
          );
      if (!mounted) return;
      setState(() {
        _isUpdatingSchedule = false;
        _sendError = userSafeErrorMessage(
          fallbackMessage: 'Could not cancel appointment right now.',
          context: 'chat_schedule_cancel',
          error: error,
        );
      });
    }
  }

  Future<void> _openRatingSheet({
    required ScheduleAppointment appointment,
    required String currentUid,
  }) async {
    final scoreAndReview = await showModalBottomSheet<_RatingSubmission>(
      context: context,
      isScrollControlled: true,
      builder: (context) => const _RatingSheet(),
    );
    if (scoreAndReview == null) return;

    final conversation = _activeConversation;
    if (conversation == null) return;
    final participants = conversation.participantUids.where(
      (uid) => uid != currentUid,
    );
    final rateeUid = participants.isEmpty ? currentUid : participants.first;

    try {
      await ref
          .read(ratingRepositoryProvider)
          .submitRating(
            raterUid: currentUid,
            rateeUid: rateeUid,
            matchId: appointment.matchId,
            appointmentId: appointment.id,
            jobId: appointment.jobId,
            score: scoreAndReview.score,
            reviewText: scoreAndReview.reviewText,
          );
      if (!mounted) return;
      context.showWorkNowSnackBar(
        'Rating submitted successfully.',
        variant: WorkNowSnackBarVariant.success,
      );
    } catch (error) {
      if (!mounted) return;
      userSafeErrorMessage(
        fallbackMessage: 'Could not submit rating right now.',
        context: 'chat_submit_rating',
        error: error,
      );
      context.showWorkNowSnackBar(
        'Could not submit rating right now.',
        variant: WorkNowSnackBarVariant.error,
      );
    }
  }

  Future<void> _maybePromptRatingAfterCompletion({
    required ScheduleAppointment appointment,
    required String currentUid,
  }) async {
    if (appointment.status != ScheduleAppointmentStatus.completed) return;
    if (_ratingPromptedAppointments.contains(appointment.id)) return;
    _ratingPromptedAppointments.add(appointment.id);

    final conversation = _activeConversation;
    if (conversation == null) return;
    final participants = conversation.participantUids
        .where(
          (uid) => uid.trim().isNotEmpty && uid.trim() != currentUid.trim(),
        )
        .toList(growable: false);
    final rateeUid = participants.isEmpty
        ? currentUid
        : participants.first.trim();

    final repo = ref.read(ratingRepositoryProvider);
    final alreadyRated = await repo.hasSubmittedRating(
      appointmentId: appointment.id,
      raterUid: currentUid,
    );
    if (!mounted || alreadyRated) return;

    if (!_ratingReminderQueuedAppointments.contains(appointment.id)) {
      _ratingReminderQueuedAppointments.add(appointment.id);
      await repo.queueRatingReminderIfUnrated(
        raterUid: currentUid,
        rateeUid: rateeUid,
        matchId: appointment.matchId,
        appointmentId: appointment.id,
        conversationId: widget.conversationId,
      );
    }
    if (!mounted) return;

    await showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Rate your experience',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(
                'This shift is completed. Share a quick 1-5 star rating (optional).',
                style: Theme.of(ctx).textTheme.bodyMedium,
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      child: const Text('Later'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: () async {
                        Navigator.of(ctx).pop();
                        await _openRatingSheet(
                          appointment: appointment,
                          currentUid: currentUid,
                        );
                      },
                      child: const Text('Rate now'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool _isOpeningAttachmentForMessage(ChatMessage message) {
    final url = (message.attachmentUrl ?? '').trim();
    if (url.isEmpty) return false;
    return _openingAttachmentUrls.contains(url);
  }

  Future<void> _handleOpenAttachment(String rawUrl) async {
    final url = rawUrl.trim();
    if (url.isEmpty) return;
    final uri = Uri.tryParse(url);
    if (uri == null) {
      if (!mounted) return;
      context.showWorkNowSnackBar(
        'Attachment URL is invalid.',
        variant: WorkNowSnackBarVariant.error,
      );
      return;
    }
    setState(() {
      _openingAttachmentUrls.add(url);
    });
    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!mounted || opened) return;
      context.showWorkNowSnackBar(
        'Could not open attachment on this device.',
        variant: WorkNowSnackBarVariant.error,
      );
    } finally {
      if (mounted) {
        setState(() {
          _openingAttachmentUrls.remove(url);
        });
      }
    }
  }

  void _bindChatStreams({
    required ChatRepository repository,
    required String requesterUid,
    required ScheduleProposalRepository scheduleRepository,
    required ContractsPayrollRepository contractsRepository,
  }) {
    final convId = widget.conversationId;
    if (_boundConversationId != convId) {
      _boundConversationId = convId;
      _boundMessageLimit = 0;
      _conversationStream = repository.watchConversation(
        conversationId: convId,
        requesterUid: requesterUid,
      );
      _contractStream = contractsRepository.watchContractsByConversation(convId);
      _proposalStream = scheduleRepository.watchByConversation(convId);
      _appointmentStream =
          scheduleRepository.watchAppointmentsByConversation(convId);
    }
    if (_messagesStream == null || _boundMessageLimit != _messageLimit) {
      _boundMessageLimit = _messageLimit;
      _messagesStream = repository.watchMessages(
        conversationId: convId,
        requesterUid: requesterUid,
        limit: _messageLimit,
      );
    }
  }

  Future<void> _trackChatOpenedEvent() async {
    if (_trackedChatOpened) return;
    final user = ref.read(authRepositoryProvider).getCurrentUser();
    if (user == null) return;
    _trackedChatOpened = true;
    await _trackAnalyticsEvent(
      eventType: 'chat_opened',
      actorUid: user.uid,
      payload: <String, dynamic>{'conversationId': widget.conversationId},
    );
  }

  Future<void> _trackAnalyticsEvent({
    required String eventType,
    required String actorUid,
    required Map<String, dynamic> payload,
  }) async {
    try {
      await ref
          .read(firebaseFirestoreProvider)
          .collection('analytics_events')
          .add({
            'eventType': eventType.trim(),
            'actorUid': actorUid.trim(),
            'payload': payload,
            'createdAt': FieldValue.serverTimestamp(),
          });
    } catch (_) {
      // Analytics should never block product flows.
    }
  }
}

class _OptimisticMessage {
  const _OptimisticMessage({required this.message});

  final ChatMessage message;
}

class _AttachmentBubbleContent extends StatelessWidget {
  const _AttachmentBubbleContent({
    required this.message,
    this.isMine = false,
    this.isOpeningAttachment = false,
    this.onOpenAttachment,
  });

  final ChatMessage message;
  final bool isMine;
  final bool isOpeningAttachment;
  final Future<void> Function(String rawUrl)? onOpenAttachment;

  @override
  Widget build(BuildContext context) {
    if (message.type == ChatMessageType.text) {
      return Text(
        message.text ?? '',
        style: TextStyle(
          fontSize: 14,
          color: isMine ? Colors.white : AppTheme.textPrimary,
          height: 1.4,
        ),
      );
    }

    final content = <Widget>[];
    if (message.type == ChatMessageType.image &&
        (message.attachmentUrl ?? '').trim().isNotEmpty) {
      content.add(
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.network(
            message.attachmentUrl!,
            width: 220,
            height: 140,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => const SizedBox(
              width: 220,
              height: 140,
              child: Center(child: Text('Image preview unavailable')),
            ),
          ),
        ),
      );
      content.add(const SizedBox(height: 8));
    }

    final name = message.attachmentName ?? 'attachment';
    final isPdf = name.toLowerCase().endsWith('.pdf');
    content.add(
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            message.type == ChatMessageType.image
                ? Icons.image_outlined
                : (isPdf
                      ? Icons.picture_as_pdf_outlined
                      : Icons.description_outlined),
            size: 16,
            color: isMine ? Colors.white : AppTheme.textSecondary,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              name,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: isMine ? Colors.white : AppTheme.textPrimary,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
    if ((message.attachmentSizeBytes ?? 0) > 0) {
      content.add(const SizedBox(height: 2));
      content.add(
        Text(
          _formatBytes(message.attachmentSizeBytes!),
          style: TextStyle(
            fontSize: 11,
            color: isMine ? Colors.white70 : AppTheme.textSecondary,
          ),
        ),
      );
    }
    if ((message.text ?? '').trim().isNotEmpty) {
      content.add(const SizedBox(height: 4));
      content.add(Text(message.text!.trim()));
    }
    if ((message.attachmentUrl ?? '').trim().isNotEmpty) {
      content.add(
        Align(
          alignment: Alignment.centerLeft,
          child: Wrap(
            spacing: 6,
            children: [
              TextButton.icon(
                onPressed: isOpeningAttachment
                    ? null
                    : () => onOpenAttachment?.call(message.attachmentUrl!),
                icon: isOpeningAttachment
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.open_in_new_rounded, size: 16),
                label: Text(
                  isOpeningAttachment ? 'Opening...' : 'Open / Download',
                ),
              ),
              TextButton.icon(
                onPressed: () async {
                  await Clipboard.setData(
                    ClipboardData(text: message.attachmentUrl!),
                  );
                  if (context.mounted) {
                    context.showWorkNowSnackBar(
                      'Attachment link copied.',
                      variant: WorkNowSnackBarVariant.success,
                    );
                  }
                },
                icon: const Icon(Icons.link, size: 16),
                label: const Text('Copy link'),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: content,
    );
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    final kb = bytes / 1024;
    if (kb < 1024) return '${kb.toStringAsFixed(1)} KB';
    final mb = kb / 1024;
    return '${mb.toStringAsFixed(1)} MB';
  }
}

class _ContractStatusCard extends StatelessWidget {
  const _ContractStatusCard({required this.contract});

  final WorkContract contract;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 6, 16, 6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Contract • ${contract.status.value}',
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${contract.jobTitle} • ${contract.companyName}',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Pay: ${contract.payRateLabel} • ${contract.scheduleLabel}',
            style: const TextStyle(color: AppTheme.textSecondary),
          ),
          if (contract.status == WorkContractStatus.accepted) ...[
            const SizedBox(height: 6),
            const Text(
              'Active booking linked to this chat schedule.',
              style: TextStyle(
                color: AppTheme.success,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ScheduleProposalCard extends StatelessWidget {
  const _ScheduleProposalCard({
    required this.proposal,
    required this.currentUid,
    required this.isUpdating,
    required this.onAccept,
    required this.onDecline,
    required this.onCounter,
  });

  final ScheduleProposal proposal;
  final String currentUid;
  final bool isUpdating;
  final VoidCallback onAccept;
  final VoidCallback onDecline;
  final VoidCallback onCounter;

  @override
  Widget build(BuildContext context) {
    final isOpen =
        proposal.status == ScheduleProposalStatus.pending ||
        proposal.status == ScheduleProposalStatus.countered;
    final canRespond =
        isOpen && proposal.proposerUid.trim() != currentUid.trim();

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Schedule request (${_statusLabel(proposal.status)})',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text('Type: ${_labelForScheduleType(proposal.scheduleType)}'),
            Text('Proposed by: ${proposal.proposerUid}'),
            Text('When: ${_formatDateTime(proposal.proposedAt)}'),
            if ((proposal.note ?? '').trim().isNotEmpty)
              Text('Note: ${proposal.note!.trim()}'),
            if (canRespond) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton(
                    onPressed: isUpdating ? null : onAccept,
                    child: const Text('Accept'),
                  ),
                  OutlinedButton(
                    onPressed: isUpdating ? null : onDecline,
                    child: const Text('Decline'),
                  ),
                  OutlinedButton(
                    onPressed: isUpdating ? null : onCounter,
                    child: const Text('Propose new time'),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    final y = dateTime.year.toString().padLeft(4, '0');
    final mo = dateTime.month.toString().padLeft(2, '0');
    final d = dateTime.day.toString().padLeft(2, '0');
    final h = dateTime.hour.toString().padLeft(2, '0');
    final mi = dateTime.minute.toString().padLeft(2, '0');
    return '$y-$mo-$d $h:$mi';
  }

  String _labelForScheduleType(String type) {
    return type.trim().toLowerCase() == 'trial_shift'
        ? 'Trial Shift'
        : 'Interview';
  }

  String _statusLabel(ScheduleProposalStatus status) {
    switch (status) {
      case ScheduleProposalStatus.pending:
        return 'Pending';
      case ScheduleProposalStatus.accepted:
        return 'Accepted';
      case ScheduleProposalStatus.countered:
        return 'Rescheduled';
      case ScheduleProposalStatus.declined:
        return 'Declined';
    }
  }
}

class _ScheduleAppointmentCard extends StatelessWidget {
  const _ScheduleAppointmentCard({
    required this.appointment,
    required this.currentUid,
    required this.isUpdating,
    required this.onReschedule,
    required this.onCancel,
    required this.onRate,
  });

  final ScheduleAppointment appointment;
  final String currentUid;
  final bool isUpdating;
  final VoidCallback onReschedule;
  final VoidCallback onCancel;
  final VoidCallback onRate;

  @override
  Widget build(BuildContext context) {
    final isCanceled = appointment.status == ScheduleAppointmentStatus.canceled;
    final isCompleted =
        appointment.status == ScheduleAppointmentStatus.completed;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Scheduled (${_statusLabel(appointment.status)})',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text('Type: ${_labelForScheduleType(appointment.scheduleType)}'),
            Text('When: ${_formatDateTime(appointment.scheduledAt)}'),
            Text('Updated by: ${appointment.updatedBy}'),
            if (!isCanceled) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton(
                    onPressed: (isUpdating || !isCompleted) ? null : onRate,
                    child: const Text('Rate'),
                  ),
                  OutlinedButton(
                    onPressed: isUpdating ? null : onReschedule,
                    child: const Text('Reschedule'),
                  ),
                  OutlinedButton(
                    onPressed: isUpdating ? null : onCancel,
                    child: const Text('Cancel'),
                  ),
                ],
              ),
              if (!isCompleted)
                const Padding(
                  padding: EdgeInsets.only(top: 6),
                  child: Text(
                    'Ratings unlock after appointment is marked completed.',
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    final y = dateTime.year.toString().padLeft(4, '0');
    final mo = dateTime.month.toString().padLeft(2, '0');
    final d = dateTime.day.toString().padLeft(2, '0');
    final h = dateTime.hour.toString().padLeft(2, '0');
    final mi = dateTime.minute.toString().padLeft(2, '0');
    return '$y-$mo-$d $h:$mi';
  }

  String _labelForScheduleType(String type) {
    return type.trim().toLowerCase() == 'trial_shift'
        ? 'Trial Shift'
        : 'Interview';
  }

  String _statusLabel(ScheduleAppointmentStatus status) {
    switch (status) {
      case ScheduleAppointmentStatus.confirmed:
        return 'Accepted';
      case ScheduleAppointmentStatus.rescheduled:
        return 'Rescheduled';
      case ScheduleAppointmentStatus.completed:
        return 'Completed';
      case ScheduleAppointmentStatus.canceled:
        return 'Canceled';
    }
  }
}

class _RatingSheet extends StatefulWidget {
  const _RatingSheet();

  @override
  State<_RatingSheet> createState() => _RatingSheetState();
}

class _RatingSheetState extends State<_RatingSheet> {
  double _score = 5;
  final TextEditingController _reviewController = TextEditingController();

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reviewLength = _reviewController.text.length;
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Rate this completed interaction'),
          const SizedBox(height: 10),
          Text('Score: ${_score.toStringAsFixed(0)}'),
          Slider(
            value: _score,
            min: 1,
            max: 5,
            divisions: 4,
            label: _score.toStringAsFixed(0),
            onChanged: (value) => setState(() => _score = value),
          ),
          TextField(
            controller: _reviewController,
            maxLines: 4,
            maxLength: 500,
            decoration: const InputDecoration(
              labelText: 'Optional written feedback',
              hintText: 'Share anything helpful (optional)',
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Text('$reviewLength/500'),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: () {
                    Navigator.of(context).pop(
                      _RatingSubmission(
                        score: _score.round(),
                        reviewText: _reviewController.text.trim().isEmpty
                            ? null
                            : _reviewController.text.trim(),
                      ),
                    );
                  },
                  child: const Text('Submit rating'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RatingSubmission {
  const _RatingSubmission({required this.score, required this.reviewText});

  final int score;
  final String? reviewText;
}

class _ScheduleQuickActionSheet extends StatefulWidget {
  const _ScheduleQuickActionSheet({required this.contextInfo});

  final _SchedulingContext contextInfo;

  @override
  State<_ScheduleQuickActionSheet> createState() =>
      _ScheduleQuickActionSheetState();
}

class _ScheduleQuickActionSheetState extends State<_ScheduleQuickActionSheet> {
  DateTime _selectedDateTime = DateTime.now().add(const Duration(hours: 2));
  String _scheduleType = 'interview';

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Schedule interview / trial shift',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text('Participants: ${widget.contextInfo.participantsLabel}'),
          if ((widget.contextInfo.jobTitle ?? '').trim().isNotEmpty) ...[
            const SizedBox(height: 4),
            Text('Job: ${widget.contextInfo.jobTitle!.trim()}'),
          ],
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _scheduleType,
            decoration: const InputDecoration(labelText: 'Type'),
            items: const [
              DropdownMenuItem(value: 'interview', child: Text('Interview')),
              DropdownMenuItem(
                value: 'trial_shift',
                child: Text('Trial Shift'),
              ),
            ],
            onChanged: (value) {
              if (value == null) return;
              setState(() => _scheduleType = value);
            },
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _pickDateTime,
                  icon: const Icon(Icons.calendar_today_outlined),
                  label: Text(_formatDateTime(_selectedDateTime)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(
                    _ScheduleDraft(
                      proposedAt: _selectedDateTime,
                      scheduleType: _scheduleType,
                    ),
                  ),
                  child: const Text('Send / update schedule'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _pickDateTime() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDateTime,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (pickedDate == null || !mounted) return;
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDateTime),
    );
    if (pickedTime == null || !mounted) return;
    setState(() {
      _selectedDateTime = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime.hour,
        pickedTime.minute,
      );
    });
  }

  String _formatDateTime(DateTime dateTime) {
    final y = dateTime.year.toString().padLeft(4, '0');
    final mo = dateTime.month.toString().padLeft(2, '0');
    final d = dateTime.day.toString().padLeft(2, '0');
    final h = dateTime.hour.toString().padLeft(2, '0');
    final mi = dateTime.minute.toString().padLeft(2, '0');
    return '$y-$mo-$d $h:$mi';
  }
}

class _SchedulingContext {
  const _SchedulingContext({
    required this.participantsLabel,
    required this.jobId,
    this.jobTitle,
  });

  final String participantsLabel;
  final String? jobId;
  final String? jobTitle;
}

class _ScheduleDraft {
  const _ScheduleDraft({required this.proposedAt, required this.scheduleType});

  final DateTime proposedAt;
  final String scheduleType;
}

// ═══════════════════════════════════════════════════════════════════════════
// VISUAL WIDGETS
// ═══════════════════════════════════════════════════════════════════════════

class _ChatThreadHeader extends StatelessWidget {
  const _ChatThreadHeader({
    required this.displayName,
    required this.avatarLetter,
    required this.onBack,
    required this.onProfileTap,
    required this.onVideoCall,
    required this.videoCallTooltip,
    required this.onSchedule,
  });

  final String displayName;
  final String avatarLetter;
  final VoidCallback onBack;
  final VoidCallback onProfileTap;
  final VoidCallback? onVideoCall;
  final String videoCallTooltip;
  final VoidCallback? onSchedule;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return Container(
      padding: EdgeInsets.fromLTRB(8, top + 6, 12, 12),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.primaryTeal, AppTheme.plumAccent],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Colors.white,
              size: 20,
            ),
            onPressed: onBack,
          ),
          Expanded(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onProfileTap,
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.22),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            avatarLetter,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          displayName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Icon(
                        Icons.info_outline_rounded,
                        color: Colors.white.withValues(alpha: 0.75),
                        size: 18,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (onSchedule != null)
            IconButton(
              tooltip: 'Schedule interview/shift',
              onPressed: onSchedule,
              icon: Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.event_available_outlined,
                  color: Colors.white,
                  size: 18,
                ),
              ),
            ),
          IconButton(
            tooltip: videoCallTooltip,
            onPressed: onVideoCall,
            icon: Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: onVideoCall == null
                    ? Colors.white.withValues(alpha: 0.1)
                    : Colors.white.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.videocam_rounded,
                color: onVideoCall == null
                    ? Colors.white.withValues(alpha: 0.55)
                    : Colors.white,
                size: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CallJobSubtitle extends ConsumerWidget {
  const _CallJobSubtitle({required this.call});

  final VideoCallSession call;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storedTitle = call.jobTitle?.trim() ?? '';
    if (storedTitle.isNotEmpty) {
      return Text(
        'Interview: $storedTitle',
        style: const TextStyle(color: Colors.white54, fontSize: 11),
      );
    }

    final jobId = call.jobId?.trim() ?? '';
    if (jobId.isEmpty) {
      return const SizedBox.shrink();
    }

    return FutureBuilder<String?>(
      future: resolveJobPostingTitle(
        ref.read(firebaseFirestoreProvider),
        jobId,
      ),
      builder: (context, snapshot) {
        final title = snapshot.data?.trim() ?? '';
        if (title.isEmpty) {
          return const SizedBox.shrink();
        }
        return Text(
          'Interview: $title',
          style: const TextStyle(color: Colors.white54, fontSize: 11),
        );
      },
    );
  }
}

class _IncomingCallBanner extends StatelessWidget {
  const _IncomingCallBanner({
    required this.call,
    required this.currentUid,
    required this.displayName,
    this.onAccept,
    this.onDecline,
    this.onOpenActive,
    this.onOpenCall,
    this.onCancel,
    this.onEndActive,
  });

  final VideoCallSession call;
  final String currentUid;
  final String displayName;
  final VoidCallback? onAccept;
  final VoidCallback? onDecline;
  final VoidCallback? onOpenActive;
  final VoidCallback? onOpenCall;
  final VoidCallback? onCancel;
  final VoidCallback? onEndActive;

  @override
  Widget build(BuildContext context) {
    final isIncoming =
        call.status == VideoCallSessionStatus.ringing &&
        call.calleeUid.trim() == currentUid.trim();
    final isActive = call.status == VideoCallSessionStatus.active;
    final onTapBanner = isActive
        ? onOpenActive
        : (call.status == VideoCallSessionStatus.ringing && !isIncoming
              ? onOpenCall
              : null);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTapBanner,
        borderRadius: BorderRadius.circular(14),
        child: Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.elevated),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.videocam_rounded, color: Colors.white, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isIncoming
                      ? 'Incoming candidate interview call'
                      : (isActive
                            ? 'Video interview in progress'
                            : 'Calling...'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '$displayName • ${call.status.name}',
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
          _CallJobSubtitle(call: call),
          if (isIncoming) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: onAccept,
                    child: const Text('Accept'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: onDecline,
                    child: const Text('Decline'),
                  ),
                ),
              ],
            ),
          ] else if (isActive) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: onOpenActive,
                    icon: const Icon(Icons.videocam_rounded, size: 18),
                    label: const Text('Open call'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: onEndActive,
                    child: const Text('End call'),
                  ),
                ),
              ],
            ),
          ] else if (call.status == VideoCallSessionStatus.ringing) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: onOpenCall,
                    icon: const Icon(Icons.videocam_rounded, size: 18),
                    label: const Text('Open call'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: onCancel,
                    child: const Text('Cancel'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    required this.message,
    required this.isMine,
    required this.timeText,
    this.receiptState,
    required this.isOpeningAttachment,
    required this.onOpenAttachment,
  });

  final ChatMessage message;
  final bool isMine;
  final String timeText;
  final ChatMessageReceiptState? receiptState;
  final bool isOpeningAttachment;
  final Future<void> Function(String rawUrl) onOpenAttachment;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: isMine ? 60 : 0,
        right: isMine ? 0 : 60,
        bottom: 6,
      ),
      child: Align(
        alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
        child: Column(
          crossAxisAlignment: isMine
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                gradient: isMine
                    ? const LinearGradient(
                        colors: [AppTheme.primaryTeal, AppTheme.plumAccent],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
                color: isMine ? null : AppTheme.surface,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(18),
                  topRight: const Radius.circular(18),
                  bottomLeft: Radius.circular(isMine ? 18 : 4),
                  bottomRight: Radius.circular(isMine ? 4 : 18),
                ),
                boxShadow: [
                  BoxShadow(
                    color: isMine
                        ? AppTheme.primaryTeal.withValues(alpha: 0.25)
                        : Colors.black.withValues(alpha: 0.06),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: _AttachmentBubbleContent(
                message: message,
                isMine: isMine,
                isOpeningAttachment: isOpeningAttachment,
                onOpenAttachment: onOpenAttachment,
              ),
            ),
            const SizedBox(height: 3),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  timeText,
                  style: TextStyle(
                    fontSize: 10,
                    color: AppTheme.textMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (isMine && receiptState != null) ...[
                  const SizedBox(width: 4),
                  ChatMessageReceiptIcon(state: receiptState!),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatInputBar extends StatefulWidget {
  const _ChatInputBar({
    required this.controller,
    required this.isSending,
    required this.isUploadingAttachment,
    required this.onSend,
    required this.onAttachPhoto,
    required this.onAttachVideo,
    required this.onAttachDocument,
  });

  final TextEditingController controller;
  final bool isSending;
  final bool isUploadingAttachment;
  final VoidCallback onSend;
  final VoidCallback onAttachPhoto;
  final VoidCallback onAttachVideo;
  final VoidCallback onAttachDocument;

  @override
  State<_ChatInputBar> createState() => _ChatInputBarState();
}

class _ChatInputBarState extends State<_ChatInputBar> {
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  void _showAttachmentOptions() {
    if (widget.isSending || widget.isUploadingAttachment) return;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 36,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: AppTheme.elevated,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                _AttachmentOptionTile(
                  icon: Icons.photo_outlined,
                  label: 'Photo',
                  onTap: () {
                    Navigator.pop(sheetContext);
                    widget.onAttachPhoto();
                  },
                ),
                _AttachmentOptionTile(
                  icon: Icons.videocam_outlined,
                  label: 'Video',
                  onTap: () {
                    Navigator.pop(sheetContext);
                    widget.onAttachVideo();
                  },
                ),
                _AttachmentOptionTile(
                  icon: Icons.description_outlined,
                  label: 'Document',
                  onTap: () {
                    Navigator.pop(sheetContext);
                    widget.onAttachDocument();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final busy = widget.isSending || widget.isUploadingAttachment;
    final focused = _focusNode.hasFocus;
    return Container(
      padding: EdgeInsets.only(
        left: 12,
        right: 12,
        top: 10,
        bottom: MediaQuery.of(context).padding.bottom + 10,
      ),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _InputIconBtn(
            icon: Icons.attach_file_rounded,
            onTap: busy ? null : _showAttachmentOptions,
            tooltip: 'Attach',
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Container(
              constraints: const BoxConstraints(maxHeight: 120),
              decoration: BoxDecoration(
                color: AppTheme.background,
                borderRadius: BorderRadius.circular(22),
                border: focused
                    ? Border.all(color: AppTheme.plumAccent, width: 1.5)
                    : Border.all(color: Colors.transparent, width: 1.5),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
              child: TextField(
                controller: widget.controller,
                focusNode: _focusNode,
                minLines: 1,
                maxLines: 5,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppTheme.textPrimary,
                ),
                decoration: const InputDecoration(
                  hintText: 'Type a message...',
                  hintStyle: TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 14,
                  ),
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                  errorBorder: InputBorder.none,
                  focusedErrorBorder: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(vertical: 10),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: busy ? null : widget.onSend,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: busy
                    ? null
                    : const LinearGradient(
                        colors: [AppTheme.primaryTeal, AppTheme.plumAccent],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                color: busy ? AppTheme.elevated : null,
                shape: BoxShape.circle,
                boxShadow: busy
                    ? null
                    : [
                        BoxShadow(
                          color: AppTheme.primaryTeal.withValues(alpha: 0.35),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
              ),
              child: widget.isSending
                  ? const Center(
                      child: SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      ),
                    )
                  : const Icon(
                      Icons.send_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AttachmentOptionTile extends StatelessWidget {
  const _AttachmentOptionTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.textPrimary),
      title: Text(
        label,
        style: const TextStyle(
          color: AppTheme.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
      onTap: onTap,
    );
  }
}

enum _AttachmentPickKind {
  photo,
  video,
  document,
}

class _InputIconBtn extends StatelessWidget {
  const _InputIconBtn({required this.icon, required this.tooltip, this.onTap});

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(
            icon,
            size: 22,
            color: onTap == null ? AppTheme.textMuted : AppTheme.textSecondary,
          ),
        ),
      ),
    );
  }
}
