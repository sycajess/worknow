import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/media/network_cover_image.dart';
import '../../../../core/theme/worknow_banani_palette.dart';
import '../../../auth/presentation/pages/employer_home_page.dart';
import '../../../auth/presentation/pages/worker_home_page.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../chat/presentation/providers/chat_providers.dart';
import '../providers/mutual_match_providers.dart';
import '../../../../shared/presentation/widgets/banani_onboarding_widgets.dart';
import '../mutual_match_celebration_session.dart';

/// Full-screen mutual-match celebration when a new match is detected.
class MutualMatchCelebrationOverlay extends StatefulWidget {
  const MutualMatchCelebrationOverlay({
    required this.isWorker,
    required this.matchId,
    required this.chatUnlocked,
    required this.leftImageUrl,
    required this.rightImageUrl,
    required this.leftLabel,
    required this.rightLabel,
    required this.subtitle,
    super.key,
  });

  final bool isWorker;
  final String matchId;
  final bool chatUnlocked;
  final String? leftImageUrl;
  final String? rightImageUrl;
  final String leftLabel;
  final String rightLabel;
  final String subtitle;

  @override
  State<MutualMatchCelebrationOverlay> createState() =>
      _MutualMatchCelebrationOverlayState();
}

class _MutualMatchCelebrationOverlayState
    extends State<MutualMatchCelebrationOverlay>
    with TickerProviderStateMixin {
  static const _autoDismiss = Duration(seconds: 14);
  static const _matchPink = Color(0xFFEC4899);
  static const _matchPinkLight = Color(0xFFFF6B8B);

  late final AnimationController _entryController;
  late final AnimationController _meetController;
  late final AnimationController _pulseController;
  late final AnimationController _confettiController;
  late final AnimationController _titlePopController;
  Timer? _dismissTimer;
  bool _dismissed = false;

  @override
  void initState() {
    super.initState();
    unawaited(HapticFeedback.mediumImpact());
    unawaited(
      Future<void>.delayed(const Duration(milliseconds: 120), () {
        return HapticFeedback.heavyImpact();
      }),
    );
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
    _meetController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
    _confettiController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat();
    _titlePopController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 680),
    );

    _entryController.forward();
    unawaited(_meetController.forward());
    unawaited(_titlePopController.forward());
    _dismissTimer = Timer(_autoDismiss, _dismiss);
  }

  @override
  void dispose() {
    _dismissTimer?.cancel();
    _entryController.dispose();
    _meetController.dispose();
    _pulseController.dispose();
    _confettiController.dispose();
    _titlePopController.dispose();
    super.dispose();
  }

  void _dismiss() {
    if (_dismissed || !mounted) return;
    _dismissed = true;
    Navigator.of(context).pop();
  }

  Future<void> _startChat() async {
    _dismissTimer?.cancel();
    if (!mounted) return;

    final container = ProviderScope.containerOf(context);
    final authUid = container.read(authRepositoryProvider).getCurrentUser()?.uid;
    if (authUid == null || authUid.isEmpty || widget.matchId.isEmpty) {
      _navigateToMessagesTab();
      return;
    }

    try {
      await container.read(mutualMatchChatUnlockProvider).ensureChatUnlockedForMatch(
            matchId: widget.matchId,
            requesterUid: authUid,
          );

      final conversation = await container
          .read(chatRepositoryProvider)
          .fetchConversationByMatchId(
            matchId: widget.matchId,
            requesterUid: authUid,
          );

      if (conversation == null) {
        _navigateToMessagesTab();
        return;
      }

      if (!mounted) return;
      _dismissed = true;
      Navigator.of(context).pop();

      final chatName = widget.isWorker ? widget.rightLabel : widget.leftLabel;
      final homeRoute = widget.isWorker
          ? WorkerHomePage.routeWithTab(WorkerHomePage.tabMessages)
          : EmployerHomePage.routeWithTab(EmployerHomePage.tabChat);
      final chatRoute =
          '/chat/${conversation.id}?name=${Uri.encodeComponent(chatName)}';

      context.go(homeRoute);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        context.push(chatRoute);
      });
    } catch (_) {
      if (!mounted) return;
      _navigateToMessagesTab();
    }
  }

  void _navigateToMessagesTab() {
    _dismissed = true;
    Navigator.of(context).pop();
    if (widget.isWorker) {
      context.go(WorkerHomePage.routeWithTab(WorkerHomePage.tabMessages));
    } else {
      context.go(EmployerHomePage.routeWithTab(EmployerHomePage.tabChat));
    }
  }

  void _continueSwiping() => _dismiss();

  @override
  Widget build(BuildContext context) {
    final fade = CurvedAnimation(
      parent: _entryController,
      curve: Curves.easeOut,
    );
    final scale = Tween<double>(begin: 0.78, end: 1).animate(
      CurvedAnimation(parent: _entryController, curve: Curves.elasticOut),
    );
    final titleScale = Tween<double>(begin: 0.6, end: 1).animate(
      CurvedAnimation(parent: _titlePopController, curve: Curves.elasticOut),
    );
    final meet = CurvedAnimation(
      parent: _meetController,
      curve: Curves.easeOutCubic,
    );

    return Material(
      color: Colors.transparent,
      child: FadeTransition(
        opacity: fade,
        child: Stack(
          fit: StackFit.expand,
          children: [
            GestureDetector(
              onTap: _dismiss,
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                child: Container(color: Colors.black.withValues(alpha: 0.72)),
              ),
            ),
            SafeArea(
              child: ScaleTransition(
                scale: scale,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ScaleTransition(
                        scale: titleScale,
                        child: FadeTransition(
                          opacity: fade,
                          child: ShaderMask(
                            shaderCallback: (bounds) => const LinearGradient(
                              colors: [
                                _matchPinkLight,
                                _matchPink,
                                Colors.white,
                              ],
                            ).createShader(bounds),
                            child: const Text(
                              "It's a Match!",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 38,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.subtitle,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: WorkNowBananiPalette.mutedForeground,
                          fontSize: 15,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 36),
                      SizedBox(
                        height: 132,
                        child: AnimatedBuilder(
                          animation: Listenable.merge([
                            meet,
                            _pulseController,
                            _confettiController,
                          ]),
                          builder: (context, _) {
                            final gap = Tween<double>(begin: 88, end: 28)
                                .transform(meet.value);
                            final pulse = 1 + (_pulseController.value * 0.06);
                            return Stack(
                              alignment: Alignment.center,
                              children: [
                                Transform.scale(
                                  scale: pulse,
                                  child: Container(
                                    width: 200,
                                    height: 200,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: _matchPink.withValues(alpha: 0.4),
                                          blurRadius: 48,
                                          spreadRadius: 8,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Transform.translate(
                                      offset: Offset(-gap, 0),
                                      child: _MatchAvatar(
                                        imageUrl: widget.leftImageUrl,
                                        label: widget.leftLabel,
                                      ),
                                    ),
                                    Transform.translate(
                                      offset: Offset(gap, 0),
                                      child: _MatchAvatar(
                                        imageUrl: widget.rightImageUrl,
                                        label: widget.rightLabel,
                                      ),
                                    ),
                                  ],
                                ),
                                ..._confetti(meet.value),
                                ..._floatingConfetti(_confettiController.value),
                              ],
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 40),
                      BananiPrimaryButton(
                        label: 'Start Chat',
                        icon: Icons.chat_bubble_rounded,
                        onPressed: _startChat,
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: _continueSwiping,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: WorkNowBananiPalette.foreground,
                            side: BorderSide(
                              color: WorkNowBananiPalette.border.withValues(
                                alpha: 0.9,
                              ),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                WorkNowBananiPalette.radiusMd,
                              ),
                            ),
                          ),
                          child: const Text(
                            'Continue Swiping',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _floatingConfetti(double t) {
    const colors = [
      _matchPinkLight,
      _matchPink,
      Colors.white,
      Color(0xFFF472B6),
      Color(0xFF38BDF8),
    ];
    return List.generate(18, (i) {
      final phase = (t + i * 0.07) % 1.0;
      final angle = phase * math.pi * 2 + i;
      final radius = 72 + math.sin(phase * math.pi * 2) * 28;
      return Positioned(
        left: 110 + math.cos(angle) * radius,
        top: 20 + math.sin(angle) * radius * 0.65,
        child: Transform.rotate(
          angle: phase * math.pi * 4,
          child: Opacity(
            opacity: 0.35 + (math.sin(phase * math.pi) * 0.45),
            child: Icon(
              i.isEven ? Icons.star_rounded : Icons.circle,
              size: i % 3 == 0 ? 10 : 7,
              color: colors[i % colors.length],
            ),
          ),
        ),
      );
    });
  }

  List<Widget> _confetti(double progress) {
    if (progress < 0.4) return const [];
    final t = ((progress - 0.4) / 0.6).clamp(0.0, 1.0);
    const colors = [
      _matchPinkLight,
      _matchPink,
      Colors.white,
      Color(0xFFF472B6),
    ];
    return List.generate(10, (i) {
      final angle = (i / 10) * math.pi * 2;
      final radius = 56 + (t * 36);
      return Positioned(
        left: 120 + math.cos(angle) * radius,
        top: 48 + math.sin(angle) * radius,
        child: Opacity(
          opacity: (1 - t).clamp(0.0, 1.0),
          child: Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: colors[i % colors.length],
              shape: BoxShape.circle,
            ),
          ),
        ),
      );
    });
  }
}

class _MatchAvatar extends StatelessWidget {
  const _MatchAvatar({this.imageUrl, required this.label});

  final String? imageUrl;
  final String label;

  static const _avatarGradient = LinearGradient(
    colors: [Color(0xFFFF6B8B), Color(0xFFEC4899)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const _matchPink = Color(0xFFEC4899);

  String get _initials {
    final parts = label
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList(growable: false);
    if (parts.isEmpty) return '?';
    if (parts.length == 1) {
      final word = parts.first;
      return word.length >= 2
          ? word.substring(0, 2).toUpperCase()
          : word[0].toUpperCase();
    }
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final hasPhoto = imageUrl != null && imageUrl!.trim().isNotEmpty;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: _matchPink,
              width: 3,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x44000000),
                blurRadius: 16,
                offset: Offset(0, 6),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: hasPhoto
              ? NetworkCoverImage(
                  url: imageUrl!.trim(),
                  alignment: Alignment.center,
                  errorPlaceholder: _initialsAvatar(),
                )
              : _initialsAvatar(),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: 100,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: WorkNowBananiPalette.foreground,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _initialsAvatar() {
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: _avatarGradient),
      child: Center(
        child: Text(
          _initials,
          style: TextStyle(
            color: Colors.white,
            fontSize: _initials.length > 1 ? 28 : 32,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

/// Shows the celebration overlay once per [matchId] in this app session.
Future<void> showMutualMatchCelebration(
  BuildContext context, {
  required String matchId,
  required bool isWorker,
  required bool chatUnlocked,
  required String? leftImageUrl,
  required String? rightImageUrl,
  required String leftLabel,
  required String rightLabel,
  required String subtitle,
}) async {
  if (matchId.trim().isEmpty) return;
  if (!MutualMatchCelebrationSession.instance.tryMarkShown(matchId)) return;

  await showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Dismiss match',
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 320),
    pageBuilder: (dialogContext, _, _) {
      return MutualMatchCelebrationOverlay(
        isWorker: isWorker,
        matchId: matchId,
        chatUnlocked: chatUnlocked,
        leftImageUrl: leftImageUrl,
        rightImageUrl: rightImageUrl,
        leftLabel: leftLabel,
        rightLabel: rightLabel,
        subtitle: subtitle,
      );
    },
  );
}
