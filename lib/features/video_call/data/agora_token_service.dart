import 'package:agora_token_generator/agora_token_generator.dart';

import '../../../core/agora/agora_rtc_utils.dart';
import '../../../core/config/agora_local_secrets.dart';

class AgoraJoinCredentials {
  const AgoraJoinCredentials({
    required this.appId,
    required this.token,
    required this.channelName,
    required this.uid,
    required this.expiresAtEpochSec,
    required this.tokenTtlSeconds,
  });

  final String appId;
  final String token;
  final String channelName;
  final int uid;
  final int expiresAtEpochSec;
  final int tokenTtlSeconds;
}

/// Builds RTC tokens locally using [AgoraLocalSecrets] (dev — file is gitignored).
class AgoraTokenService {
  static const int _tokenTtlSeconds = 3600;

  Future<AgoraJoinCredentials> fetchRtcJoinCredentials({
    required String conversationId,
    required String requesterUid,
    String role = 'publisher',
  }) async {
    final appId = AgoraLocalSecrets.appId.trim();
    final certificate = AgoraLocalSecrets.appCertificate.trim();
    if (appId.isEmpty || certificate.isEmpty) {
      throw StateError('Agora credentials missing in agora_local_secrets.dart');
    }

    final channelName = toAgoraChannelName(conversationId);
    final uid = computeStableAgoraRtcUid(requesterUid);
    final expiresAtEpochSec =
        DateTime.now().millisecondsSinceEpoch ~/ 1000 + _tokenTtlSeconds;

    final token = RtcTokenBuilder.buildTokenWithUid(
      appId: appId,
      appCertificate: certificate,
      channelName: channelName,
      uid: uid,
      tokenExpireSeconds: _tokenTtlSeconds,
    );

    return AgoraJoinCredentials(
      appId: appId,
      token: token,
      channelName: channelName,
      uid: uid,
      expiresAtEpochSec: expiresAtEpochSec,
      tokenTtlSeconds: _tokenTtlSeconds,
    );
  }
}
