import { RtcRole, RtcTokenBuilder } from 'agora-access-token';
import { httpsCallable } from 'firebase/functions';
import { isMockDataMode } from '../config/dataMode';
import { functions } from '../firebase/config';
import { computeStableAgoraRtcUid, toAgoraChannelName } from '../lib/agoraRtcUtils';

const TOKEN_TTL_SECONDS = 3600;

export type AgoraJoinCredentials = {
  appId: string;
  token: string;
  channelName: string;
  uid: number;
  expiresAtEpochSec: number;
  tokenTtlSeconds: number;
};

function localAgoraSecrets(): { appId: string; certificate: string } {
  return {
    appId: (process.env.EXPO_PUBLIC_AGORA_APP_ID ?? '').trim(),
    certificate: (process.env.EXPO_PUBLIC_AGORA_APP_CERTIFICATE ?? '').trim(),
  };
}

function buildLocalCredentials(params: {
  conversationId: string;
  requesterUid: string;
  role: 'publisher' | 'subscriber';
}): AgoraJoinCredentials {
  const { appId, certificate } = localAgoraSecrets();
  if (!appId || !certificate) {
    throw new Error(
      'Agora credentials missing. Set EXPO_PUBLIC_AGORA_APP_ID and EXPO_PUBLIC_AGORA_APP_CERTIFICATE, or use generateAgoraRtcToken.',
    );
  }

  const channelName = toAgoraChannelName(params.conversationId);
  const uid = computeStableAgoraRtcUid(params.requesterUid);
  const expiresAtEpochSec = Math.floor(Date.now() / 1000) + TOKEN_TTL_SECONDS;
  const rtcRole = params.role === 'subscriber' ? RtcRole.SUBSCRIBER : RtcRole.PUBLISHER;
  const token = RtcTokenBuilder.buildTokenWithUid(
    appId,
    certificate,
    channelName,
    uid,
    rtcRole,
    expiresAtEpochSec,
  );

  return {
    appId,
    token,
    channelName,
    uid,
    expiresAtEpochSec,
    tokenTtlSeconds: TOKEN_TTL_SECONDS,
  };
}

async function fetchCallableCredentials(params: {
  callId: string;
  conversationId: string;
  matchId: string;
  role: 'publisher' | 'subscriber';
}): Promise<AgoraJoinCredentials> {
  const fn = httpsCallable<
    {
      callId: string;
      conversationId: string;
      matchId: string;
      role: string;
    },
    {
      appId: string;
      token: string;
      channelName: string;
      uid: number;
      expiresAtEpochSec: number;
      tokenTtlSeconds: number;
    }
  >(functions, 'generateAgoraRtcToken');

  const { data } = await fn({
    callId: params.callId.trim(),
    conversationId: params.conversationId.trim(),
    matchId: params.matchId.trim(),
    role: params.role,
  });

  if (!data?.appId?.trim() || !data?.token?.trim() || !data?.channelName?.trim()) {
    throw new Error('Invalid Agora join credentials from server.');
  }

  return {
    appId: data.appId.trim(),
    token: data.token.trim(),
    channelName: data.channelName.trim(),
    uid: Number(data.uid),
    expiresAtEpochSec: Number(data.expiresAtEpochSec),
    tokenTtlSeconds: Number(data.tokenTtlSeconds) || TOKEN_TTL_SECONDS,
  };
}

/**
 * RTC join credentials — local dev tokens (Flutter `AgoraTokenService`) or Cloud Function.
 */
export async function fetchRtcJoinCredentials(params: {
  conversationId: string;
  requesterUid: string;
  role?: 'publisher' | 'subscriber';
  callId?: string;
  matchId?: string;
}): Promise<AgoraJoinCredentials> {
  const role = params.role ?? 'publisher';
  const conversationId = params.conversationId.trim();
  const requesterUid = params.requesterUid.trim();
  if (!conversationId || !requesterUid) {
    throw new Error('conversationId and requesterUid are required.');
  }

  const callId = params.callId?.trim() ?? '';
  const matchId = params.matchId?.trim() ?? '';

  if (!isMockDataMode() && callId && matchId) {
    try {
      return await fetchCallableCredentials({ callId, conversationId, matchId, role });
    } catch (err) {
      const msg = err instanceof Error ? err.message : String(err);
      if (!msg.includes('not-found') && !msg.includes('UNAUTHENTICATED')) {
        throw err;
      }
    }
  }

  const { appId, certificate } = localAgoraSecrets();
  if (appId && certificate) {
    return buildLocalCredentials({ conversationId, requesterUid, role });
  }

  if (callId && matchId) {
    return fetchCallableCredentials({ callId, conversationId, matchId, role });
  }

  throw new Error(
    'Agora not configured. Deploy generateAgoraRtcToken or set EXPO_PUBLIC_AGORA_APP_ID + EXPO_PUBLIC_AGORA_APP_CERTIFICATE.',
  );
}
