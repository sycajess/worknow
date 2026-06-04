import 'dart:async';

import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/user_safe_error.dart';
import '../../../../core/ui/worknow_snackbar.dart';
import '../../domain/models/video_call_session.dart';
import '../providers/video_call_providers.dart';

class VideoCallPage extends ConsumerStatefulWidget {
  const VideoCallPage({
    required this.callId,
    required this.conversationId,
    required this.currentUid,
    required this.displayName,
    super.key,
  });

  final String callId;
  final String conversationId;
  final String currentUid;
  final String displayName;

  @override
  ConsumerState<VideoCallPage> createState() => _VideoCallPageState();
}

class _VideoCallPageState extends ConsumerState<VideoCallPage> {
  bool _micEnabled = true;
  bool _cameraEnabled = true;
  bool _endedLocally = false;
  Timer? _durationTicker;
  int _durationSec = 0;
  RtcEngine? _engine;
  bool _isJoiningAgora = false;
  String? _agoraJoinError;
  int? _remoteUid;
  int? _localUid;
  String? _channelName;

  @override
  void initState() {
    super.initState();
    _durationTicker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _durationSec += 1);
    });
    unawaited(_setupAgora());
  }

  @override
  void dispose() {
    unawaited(_disposeAgora());
    _durationTicker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final callAsync = ref.watch(
      latestConversationCallProvider(widget.conversationId),
    );

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: callAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, stackTrace) => Center(
            child: Text(
              userSafeErrorMessage(
                fallbackMessage: 'Call unavailable right now.',
                context: 'video_call_stream_load',
                error: e,
                stackTrace: stackTrace,
              ),
              style: const TextStyle(color: Colors.white),
            ),
          ),
          data: (call) {
            if (call == null || call.id != widget.callId) {
              return _EndedState(onClose: () => Navigator.of(context).pop());
            }
            if (call.isTerminal && !_endedLocally) {
              _endedLocally = true;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!mounted) return;
                Navigator.of(context).maybePop();
              });
            }

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: Colors.white,
                        ),
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            Text(
                              widget.displayName,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 18,
                              ),
                            ),
                            Text(
                              _statusText(call.status),
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        _formatDuration(_durationSec),
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: Container(
                    width: double.infinity,
                    margin: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFF111827), Color(0xFF0B1020)],
                      ),
                    ),
                    child: Stack(
                      children: [
                        Positioned.fill(child: _buildRemoteVideoView()),
                        Positioned(
                          right: 12,
                          top: 12,
                          child: SizedBox(
                            width: 120,
                            height: 180,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: _buildLocalVideoView(),
                            ),
                          ),
                        ),
                        if (_isJoiningAgora)
                          const Align(
                            alignment: Alignment.topCenter,
                            child: Padding(
                              padding: EdgeInsets.only(top: 12),
                              child: Text(
                                'Joining secure call channel...',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ),
                        if (_agoraJoinError != null)
                          Align(
                            alignment: Alignment.bottomCenter,
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Text(
                                _agoraJoinError!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _CallIconAction(
                        icon: _micEnabled ? Icons.mic : Icons.mic_off,
                        label: _micEnabled ? 'Mute' : 'Unmute',
                        onTap: () async {
                          final next = !_micEnabled;
                          await _engine?.muteLocalAudioStream(!next);
                          if (!mounted) return;
                          setState(() => _micEnabled = next);
                        },
                      ),
                      _CallIconAction(
                        icon: _cameraEnabled
                            ? Icons.videocam
                            : Icons.videocam_off_rounded,
                        label: _cameraEnabled ? 'Camera off' : 'Camera on',
                        onTap: () async {
                          final next = !_cameraEnabled;
                          await _engine?.muteLocalVideoStream(!next);
                          if (!mounted) return;
                          setState(() => _cameraEnabled = next);
                        },
                      ),
                      _CallIconAction(
                        icon: Icons.cameraswitch_rounded,
                        label: 'Flip',
                        onTap: () async {
                          await _engine?.switchCamera();
                        },
                      ),
                      _CallIconAction(
                        icon: Icons.call_end_rounded,
                        label: 'End',
                        danger: true,
                        onTap: () async => _endCallAndLeave(call.id),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  String _statusText(VideoCallSessionStatus status) {
    switch (status) {
      case VideoCallSessionStatus.ringing:
        return 'Connecting...';
      case VideoCallSessionStatus.active:
        return 'In interview call';
      case VideoCallSessionStatus.declined:
        return 'Declined';
      case VideoCallSessionStatus.missed:
        return 'Missed';
      case VideoCallSessionStatus.ended:
        return 'Ended';
    }
  }

  String _formatDuration(int totalSec) {
    final m = (totalSec ~/ 60).toString().padLeft(2, '0');
    final s = (totalSec % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Future<void> _endCallAndLeave(String callId) async {
    _endedLocally = true;
    final streamCall = ref.read(
      latestConversationCallProvider(widget.conversationId),
    ).valueOrNull;
    if (streamCall != null && streamCall.id == callId) {
      setLocalVideoCallOverride(
        ref,
        conversationId: widget.conversationId,
        call: streamCall.copyWith(
          status: VideoCallSessionStatus.ended,
          updatedAt: DateTime.now(),
          endedAt: DateTime.now(),
          endedBy: widget.currentUid,
        ),
      );
    }
    try {
      await ref.read(videoCallRepositoryProvider).endCall(
            callId: callId,
            currentUid: widget.currentUid,
          );
      ref.invalidate(latestConversationCallProvider(widget.conversationId));
    } catch (_) {
      if (mounted) {
        context.showWorkNowSnackBar(
          'Could not update call status. Leaving call locally — '
          'refresh the page if the banner stays.',
          variant: WorkNowSnackBarVariant.warning,
        );
      }
    }
    await _disposeAgora();
    if (!mounted) return;
    Navigator.of(context).maybePop();
  }

  Future<void> _setupAgora() async {
    final repository = ref.read(videoCallRepositoryProvider);
    final tokenService = ref.read(agoraTokenServiceProvider);
    if (mounted) {
      setState(() {
        _isJoiningAgora = true;
        _agoraJoinError = null;
      });
    }
    try {
      final call = await repository.getCallById(widget.callId);
      if (call == null) {
        throw StateError('Call session not found.');
      }
      const role = 'publisher';
      final credentials = await tokenService.fetchRtcJoinCredentials(
        conversationId: call.conversationId,
        requesterUid: widget.currentUid,
        role: role,
      );
      if (credentials.appId.isEmpty ||
          credentials.token.isEmpty ||
          credentials.channelName.isEmpty) {
        throw StateError('Invalid Agora join credentials.');
      }
      final joinUid = credentials.uid;

      final engine = createAgoraRtcEngine();
      await engine.initialize(
        RtcEngineContext(
          appId: credentials.appId,
          channelProfile: ChannelProfileType.channelProfileCommunication,
        ),
      );
      await engine.enableVideo();
      await engine.setVideoEncoderConfiguration(
        const VideoEncoderConfiguration(
          dimensions: VideoDimensions(width: 1280, height: 720),
          frameRate: 24,
          orientationMode: OrientationMode.orientationModeAdaptive,
          mirrorMode: VideoMirrorModeType.videoMirrorModeEnabled,
        ),
      );
      await engine.startPreview();
      await engine.setClientRole(role: ClientRoleType.clientRoleBroadcaster);
      engine.registerEventHandler(
        RtcEngineEventHandler(
          onJoinChannelSuccess: (connection, elapsed) {
            if (!mounted) return;
            setState(() {
              _isJoiningAgora = false;
            });
          },
          onUserJoined: (connection, remoteUid, elapsed) {
            if (!mounted) return;
            setState(() {
              if (_localUid != null && remoteUid == _localUid) {
                _agoraJoinError = 'UID collision detected. Rejoin the call.';
                return;
              }
              _remoteUid = remoteUid > 0 ? remoteUid : null;
            });
          },
          onUserOffline: (connection, remoteUid, reason) {
            if (!mounted) return;
            setState(() {
              if (_remoteUid == remoteUid) {
                _remoteUid = null;
              }
            });
          },
          onTokenPrivilegeWillExpire: (connection, token) async {
            try {
              final refreshed = await tokenService.fetchRtcJoinCredentials(
                conversationId: call.conversationId,
                requesterUid: widget.currentUid,
                role: role,
              );
              await engine.renewToken(refreshed.token);
            } catch (_) {
              // Non-blocking token renewal; call continues until token expiry.
            }
          },
          onError: (err, msg) {
            if (!mounted) return;
            setState(() {
              _agoraJoinError = 'Agora error $err: $msg';
            });
          },
        ),
      );
      await engine.joinChannel(
        token: credentials.token,
        channelId: credentials.channelName,
        uid: joinUid,
        options: const ChannelMediaOptions(
          autoSubscribeVideo: true,
          autoSubscribeAudio: true,
          publishCameraTrack: true,
          publishMicrophoneTrack: true,
          clientRoleType: ClientRoleType.clientRoleBroadcaster,
        ),
      );
      _engine = engine;
      if (!mounted) return;
      setState(() {
        _localUid = joinUid;
        _channelName = credentials.channelName;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isJoiningAgora = false;
        _agoraJoinError = userSafeErrorMessage(
          fallbackMessage: 'Could not join secure call right now.',
          context: 'video_call_join',
          error: error,
        );
      });
    }
  }

  Future<void> _disposeAgora() async {
    final engine = _engine;
    _engine = null;
    if (engine == null) {
      return;
    }
    try {
      await engine.leaveChannel();
    } catch (_) {
      // Ignore best-effort teardown failures.
    }
    await engine.release();
  }

  Widget _buildRemoteVideoView() {
    final engine = _engine;
    final remoteUid = _remoteUid;
    final channelName = _channelName;
    if (engine == null || remoteUid == null || channelName == null) {
      return _videoPlaceholder(
        label: 'Waiting for ${widget.displayName}...',
        icon: Icons.videocam_off_rounded,
      );
    }
    return AgoraVideoView(
      controller: VideoViewController.remote(
        rtcEngine: engine,
        canvas: VideoCanvas(
          uid: remoteUid,
          mirrorMode: VideoMirrorModeType.videoMirrorModeDisabled,
        ),
        connection: RtcConnection(channelId: channelName),
      ),
    );
  }

  Widget _buildLocalVideoView() {
    final engine = _engine;
    if (engine == null || !_cameraEnabled) {
      return _videoPlaceholder(
        label: _cameraEnabled ? 'Starting camera...' : 'Camera off',
        icon: Icons.person_rounded,
      );
    }
    final localUid = _localUid ?? 0;
    return AgoraVideoView(
      controller: VideoViewController(
        rtcEngine: engine,
        canvas: VideoCanvas(
          uid: localUid,
          mirrorMode: VideoMirrorModeType.videoMirrorModeEnabled,
        ),
      ),
    );
  }

  Widget _videoPlaceholder({required String label, required IconData icon}) {
    return Container(
      color: const Color(0xFF0B1020),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white70, size: 32),
            const SizedBox(height: 8),
            Text(label, style: const TextStyle(color: Colors.white70)),
          ],
        ),
      ),
    );
  }

}

class _CallIconAction extends StatelessWidget {
  const _CallIconAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.danger = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(28),
          child: Ink(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: danger ? Colors.red.shade500 : Colors.white24,
            ),
            child: Icon(icon, color: Colors.white),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
      ],
    );
  }
}

class _EndedState extends StatelessWidget {
  const _EndedState({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.call_end_rounded, color: Colors.white70, size: 48),
          const SizedBox(height: 10),
          const Text('Call has ended', style: TextStyle(color: Colors.white)),
          const SizedBox(height: 14),
          FilledButton(onPressed: onClose, child: const Text('Close')),
        ],
      ),
    );
  }
}
