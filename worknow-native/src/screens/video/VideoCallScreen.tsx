import { useRouter } from 'expo-router';
import { Mic, MicOff, PhoneOff, SwitchCamera, Video, VideoOff } from 'lucide-react-native';
import type { LucideIcon } from 'lucide-react-native';
import { useEffect, useRef, useState } from 'react';
import {
  ActivityIndicator,
  Platform,
  Pressable,
  StyleSheet,
  Text,
  View,
} from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { useAuth } from '../../context/AuthContext';
import { isMockDataMode } from '../../config/dataMode';
import { isExpoGo, nativeFeatureHint } from '../../config/runtimeCapabilities';
import {
  endVideoCall,
  getVideoCallById,
  isTerminalVideoCallStatus,
  subscribeLatestVideoCall,
  type VideoCallSession,
} from '../../data/videoCall';
import { fetchRtcJoinCredentials } from '../../services/agoraTokenService';
import { BananiSwipeHire } from '../../theme/bananiSwipeHire';

type AgoraEngine = import('react-native-agora').IRtcEngine;
type RtcSurfaceView = typeof import('react-native-agora').RtcSurfaceView;

type Props = {
  conversationId: string;
  callId: string;
  matchId: string;
  displayName: string;
};

function formatDuration(totalSec: number): string {
  const m = Math.floor(totalSec / 60)
    .toString()
    .padStart(2, '0');
  const s = (totalSec % 60).toString().padStart(2, '0');
  return `${m}:${s}`;
}

function statusLabel(status: string): string {
  switch (status) {
    case 'ringing':
      return 'Connecting...';
    case 'active':
      return 'In interview call';
    case 'declined':
      return 'Declined';
    case 'missed':
      return 'Missed';
    default:
      return 'Ended';
  }
}

export function VideoCallScreen({ conversationId, callId, matchId, displayName }: Props) {
  const router = useRouter();
  const insets = useSafeAreaInsets();
  const { user } = useAuth();
  const currentUid = user?.uid ?? '';

  const [call, setCall] = useState<VideoCallSession | null>(null);
  const [durationSec, setDurationSec] = useState(0);
  const [micEnabled, setMicEnabled] = useState(true);
  const [cameraEnabled, setCameraEnabled] = useState(true);
  const [joining, setJoining] = useState(true);
  const [joinError, setJoinError] = useState<string | null>(null);
  const [remoteUid, setRemoteUid] = useState<number | null>(null);
  const [localUid, setLocalUid] = useState<number | null>(null);
  const [channelName, setChannelName] = useState<string | null>(null);
  const [nativeUnavailable, setNativeUnavailable] = useState(false);

  const engineRef = useRef<AgoraEngine | null>(null);
  const endedLocallyRef = useRef(false);
  const SurfaceViewRef = useRef<RtcSurfaceView | null>(null);

  useEffect(() => {
    const t = setInterval(() => setDurationSec((s) => s + 1), 1000);
    return () => clearInterval(t);
  }, []);

  useEffect(() => {
    if (!conversationId || !currentUid) return;
    return subscribeLatestVideoCall(conversationId, currentUid, setCall);
  }, [conversationId, currentUid]);

  useEffect(() => {
    if (!call || call.id !== callId) return;
    if (isTerminalVideoCallStatus(call.status) && !endedLocallyRef.current) {
      endedLocallyRef.current = true;
      void teardownAgora();
      router.back();
    }
  }, [call, callId, router]);

  useEffect(() => {
    if (!callId || !currentUid) return;
    void setupAgora();
    return () => {
      void teardownAgora();
    };
  }, [callId, currentUid, conversationId, matchId]);

  const teardownAgora = async () => {
    const engine = engineRef.current;
    engineRef.current = null;
    if (!engine) return;
    try {
      engine.leaveChannel();
    } catch {
      /* best-effort */
    }
    try {
      engine.release();
    } catch {
      /* best-effort */
    }
  };

  const setupAgora = async () => {
    if (Platform.OS === 'web' || isExpoGo()) {
      setNativeUnavailable(true);
      setJoining(false);
      setJoinError(
        isExpoGo() ? nativeFeatureHint('agora_rtc') : 'Video calls require an iOS or Android dev build.',
      );
      return;
    }

    let agora: typeof import('react-native-agora');
    try {
      agora = await import('react-native-agora');
      SurfaceViewRef.current = agora.RtcSurfaceView;
    } catch {
      setNativeUnavailable(true);
      setJoining(false);
      setJoinError('Install react-native-agora and run npx expo prebuild + expo run:android|ios.');
      return;
    }

    setJoining(true);
    setJoinError(null);

    try {
      const session = await getVideoCallById(callId);
      if (!session) throw new Error('Call session not found.');

      const credentials = await fetchRtcJoinCredentials({
        conversationId: session.conversationId,
        requesterUid: currentUid,
        role: 'publisher',
        callId: session.id,
        matchId: session.matchId || matchId,
      });

      if (
        !credentials.appId ||
        !credentials.token ||
        !credentials.channelName ||
        !credentials.uid
      ) {
        throw new Error('Invalid Agora join credentials.');
      }

      const engine = agora.createAgoraRtcEngine();
      engine.initialize({
        appId: credentials.appId,
        channelProfile: agora.ChannelProfileType.ChannelProfileCommunication,
      });
      engine.enableVideo();
      engine.startPreview();
      engine.setClientRole(agora.ClientRoleType.ClientRoleBroadcaster);

      const joinUid = credentials.uid;

      engine.registerEventHandler({
        onJoinChannelSuccess: () => {
          setJoining(false);
        },
        onUserJoined: (_connection, uid) => {
          if (uid === joinUid) {
            setJoinError('UID collision detected. Rejoin the call.');
            return;
          }
          setRemoteUid(uid > 0 ? uid : null);
        },
        onUserOffline: (_connection, uid) => {
          setRemoteUid((prev) => (prev === uid ? null : prev));
        },
        onTokenPrivilegeWillExpire: async () => {
          try {
            const refreshed = await fetchRtcJoinCredentials({
              conversationId: session.conversationId,
              requesterUid: currentUid,
              role: 'publisher',
              callId: session.id,
              matchId: session.matchId || matchId,
            });
            engine.renewToken(refreshed.token);
          } catch {
            /* non-blocking */
          }
        },
        onError: (err, msg) => {
          setJoinError(`Agora error ${err}: ${msg}`);
        },
      });

      engine.joinChannel(credentials.token, credentials.channelName, credentials.uid, {
        autoSubscribeAudio: true,
        autoSubscribeVideo: true,
        publishCameraTrack: true,
        publishMicrophoneTrack: true,
        clientRoleType: agora.ClientRoleType.ClientRoleBroadcaster,
      });

      engineRef.current = engine;
      setLocalUid(credentials.uid);
      setChannelName(credentials.channelName);
      setJoining(false);
    } catch (e) {
      setJoining(false);
      setJoinError(e instanceof Error ? e.message : 'Could not join secure call right now.');
    }
  };

  const onEndCall = async () => {
    endedLocallyRef.current = true;
    try {
      if (!isMockDataMode() && callId && currentUid) {
        await endVideoCall(callId, currentUid);
      }
    } catch {
      /* leave locally */
    }
    await teardownAgora();
    router.back();
  };

  const toggleMic = async () => {
    const next = !micEnabled;
    engineRef.current?.muteLocalAudioStream(!next);
    setMicEnabled(next);
  };

  const toggleCamera = async () => {
    const next = !cameraEnabled;
    engineRef.current?.muteLocalVideoStream(!next);
    setCameraEnabled(next);
  };

  const flipCamera = () => {
    engineRef.current?.switchCamera();
  };

  const SurfaceView = SurfaceViewRef.current;
  const engine = engineRef.current;
  const showEnded = !call || call.id !== callId;

  if (showEnded) {
    return (
      <View style={[styles.root, styles.centered, { paddingTop: insets.top }]}>
        <PhoneOff size={48} color={BananiSwipeHire.mutedForeground} />
        <Text style={styles.endedTitle}>Call has ended</Text>
        <Pressable style={styles.closeBtn} onPress={() => router.back()}>
          <Text style={styles.closeBtnText}>Close</Text>
        </Pressable>
      </View>
    );
  }

  return (
    <View style={[styles.root, { paddingTop: insets.top, paddingBottom: insets.bottom }]}>
      <View style={styles.topBar}>
        <Pressable onPress={() => void onEndCall()}>
          <Text style={styles.back}>←</Text>
        </Pressable>
        <View style={styles.topCenter}>
          <Text style={styles.peerName}>{displayName}</Text>
          <Text style={styles.statusText}>{statusLabel(call.status)}</Text>
        </View>
        <Text style={styles.timer}>{formatDuration(durationSec)}</Text>
      </View>

      <View style={styles.stage}>
        {SurfaceView && engine && remoteUid != null && channelName ? (
          <SurfaceView
            style={StyleSheet.absoluteFill}
            canvas={{ uid: remoteUid }}
            zOrderMediaOverlay={false}
          />
        ) : (
          <View style={[StyleSheet.absoluteFill, styles.placeholder]}>
            <VideoOff size={32} color="#fff" opacity={0.7} />
            <Text style={styles.placeholderText}>Waiting for {displayName}...</Text>
          </View>
        )}

        {SurfaceView && engine && cameraEnabled ? (
          <View style={styles.pip}>
            <SurfaceView
              style={styles.pipInner}
              canvas={{ uid: localUid ?? 0 }}
              zOrderMediaOverlay
            />
          </View>
        ) : (
          <View style={styles.pip}>
            <View style={[styles.pipInner, styles.placeholder]}>
              <Text style={styles.pipLabel}>{cameraEnabled ? 'Starting camera...' : 'Camera off'}</Text>
            </View>
          </View>
        )}

        {joining ? (
          <View style={styles.banner}>
            <ActivityIndicator color="#fff" />
            <Text style={styles.bannerText}>Joining secure call channel...</Text>
          </View>
        ) : null}
        {joinError || nativeUnavailable ? (
          <Text style={styles.errorBanner}>{joinError ?? 'Native Agora module unavailable.'}</Text>
        ) : null}
      </View>

      <View style={styles.controls}>
        <CallControl
          icon={micEnabled ? Mic : MicOff}
          label={micEnabled ? 'Mute' : 'Unmute'}
          onPress={() => void toggleMic()}
        />
        <CallControl
          icon={cameraEnabled ? Video : VideoOff}
          label={cameraEnabled ? 'Camera off' : 'Camera on'}
          onPress={() => void toggleCamera()}
        />
        <CallControl icon={SwitchCamera} label="Flip" onPress={flipCamera} />
        <CallControl icon={PhoneOff} label="End" danger onPress={() => void onEndCall()} />
      </View>
    </View>
  );
}

function CallControl({
  icon: Icon,
  label,
  onPress,
  danger,
}: {
  icon: LucideIcon;
  label: string;
  onPress: () => void;
  danger?: boolean;
}) {
  return (
    <Pressable style={styles.controlCol} onPress={onPress}>
      <View style={[styles.controlBtn, danger && styles.controlBtnDanger]}>
        <Icon size={22} color="#fff" />
      </View>
      <Text style={styles.controlLabel}>{label}</Text>
    </Pressable>
  );
}

const styles = StyleSheet.create({
  root: { flex: 1, backgroundColor: '#000' },
  centered: { justifyContent: 'center', alignItems: 'center', gap: 12 },
  topBar: { flexDirection: 'row', alignItems: 'center', paddingHorizontal: 16, paddingVertical: 10 },
  back: { color: '#fff', fontSize: 22, paddingRight: 8 },
  topCenter: { flex: 1, alignItems: 'center' },
  peerName: { color: '#fff', fontWeight: '800', fontSize: 18 },
  statusText: { color: 'rgba(255,255,255,0.7)', fontSize: 13 },
  timer: { color: 'rgba(255,255,255,0.7)', fontSize: 14 },
  stage: {
    flex: 1,
    marginHorizontal: 14,
    borderRadius: 16,
    overflow: 'hidden',
    backgroundColor: '#0B1020',
  },
  placeholder: { justifyContent: 'center', alignItems: 'center', gap: 8 },
  placeholderText: { color: 'rgba(255,255,255,0.7)' },
  pip: {
    position: 'absolute',
    right: 12,
    top: 12,
    width: 120,
    height: 180,
    borderRadius: 12,
    overflow: 'hidden',
  },
  pipInner: { flex: 1, backgroundColor: '#111827' },
  pipLabel: { color: 'rgba(255,255,255,0.7)', fontSize: 11, textAlign: 'center', marginTop: 80 },
  banner: {
    position: 'absolute',
    top: 12,
    alignSelf: 'center',
    flexDirection: 'row',
    alignItems: 'center',
    gap: 8,
  },
  bannerText: { color: 'rgba(255,255,255,0.7)', fontSize: 12 },
  errorBanner: {
    position: 'absolute',
    bottom: 12,
    left: 12,
    right: 12,
    color: 'rgba(255,255,255,0.7)',
    fontSize: 12,
    textAlign: 'center',
  },
  controls: {
    flexDirection: 'row',
    justifyContent: 'space-evenly',
    paddingHorizontal: 24,
    paddingVertical: 22,
  },
  controlCol: { alignItems: 'center', gap: 6 },
  controlBtn: {
    width: 56,
    height: 56,
    borderRadius: 28,
    backgroundColor: 'rgba(255,255,255,0.24)',
    alignItems: 'center',
    justifyContent: 'center',
  },
  controlBtnDanger: { backgroundColor: '#ef4444' },
  controlLabel: { color: 'rgba(255,255,255,0.7)', fontSize: 12 },
  endedTitle: { color: '#fff', fontSize: 16 },
  closeBtn: {
    marginTop: 8,
    backgroundColor: BananiSwipeHire.green,
    paddingHorizontal: 20,
    paddingVertical: 10,
    borderRadius: 10,
  },
  closeBtnText: { color: '#fff', fontWeight: '700' },
});
