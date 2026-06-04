import { useRouter } from 'expo-router';
import { Camera } from 'expo-camera';
import { Calendar, Video } from 'lucide-react-native';
import { useEffect, useMemo, useState } from 'react';
import {
  ActivityIndicator,
  FlatList,
  Pressable,
  StyleSheet,
  Text,
  TextInput,
  View,
} from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { ScheduleProposalBanner } from '../../components/ScheduleProposalBanner';
import { ScheduleSheet } from '../../components/ScheduleSheet';
import { VideoCallBanner } from '../../components/VideoCallBanner';
import { useAuth } from '../../context/AuthContext';
import { useBackend } from '../../context/BackendContext';
import { subscribeMessages } from '../../data/backend';
import {
  createScheduleProposal,
  fetchConversationById,
  isOpenProposal,
  respondToScheduleProposal,
  subscribeScheduleAppointments,
  subscribeScheduleProposals,
} from '../../data/scheduling';
import {
  acceptVideoCall,
  declineVideoCall,
  endVideoCall,
  startVideoCall,
  subscribeLatestVideoCall,
  type VideoCallSession,
} from '../../data/videoCall';
import type { ChatMessage, ScheduleAppointment, ScheduleProposal } from '../../domain/types';
import { BananiSwipeHire } from '../../theme/bananiSwipeHire';

type Props = {
  conversationId: string;
};

export function ChatThreadScreen({ conversationId }: Props) {
  const router = useRouter();
  const insets = useSafeAreaInsets();
  const { user } = useAuth();
  const { sendMessage, conversations } = useBackend();
  const [messages, setMessages] = useState<ChatMessage[]>([]);
  const [proposals, setProposals] = useState<ScheduleProposal[]>([]);
  const [appointments, setAppointments] = useState<ScheduleAppointment[]>([]);
  const [draft, setDraft] = useState('');
  const [scheduleOpen, setScheduleOpen] = useState(false);
  const [scheduleBusy, setScheduleBusy] = useState(false);
  const [ctx, setCtx] = useState<{
    matchId: string;
    jobId?: string | null;
    participantUids: string[];
  } | null>(null);
  const [latestCall, setLatestCall] = useState<VideoCallSession | null>(null);

  const conversation = conversations.find((c) => c.id === conversationId);
  const matchId = ctx?.matchId ?? conversation?.matchId ?? '';

  const activeProposal = useMemo(
    () => proposals.find((p) => isOpenProposal(p)) ?? proposals[0],
    [proposals],
  );
  const activeAppointment = appointments[0];

  useEffect(() => {
    if (!conversationId) return;
    const unsubMessages = subscribeMessages(conversationId, setMessages);
    void fetchConversationById(conversationId).then((c) => {
      if (c) setCtx({ matchId: c.matchId, jobId: c.jobId, participantUids: c.participantUids });
    });
    const unsubP = subscribeScheduleProposals(conversationId, setProposals);
    const unsubA = subscribeScheduleAppointments(conversationId, setAppointments);
    return () => {
      unsubMessages();
      unsubP();
      unsubA();
    };
  }, [conversationId]);

  useEffect(() => {
    if (!conversationId || !user?.uid) return;
    return subscribeLatestVideoCall(conversationId, user.uid, setLatestCall);
  }, [conversationId, user?.uid]);

  const peerLabel = useMemo(() => {
    const otherUid = (ctx?.participantUids ?? conversation?.participantUids ?? []).find(
      (uid) => uid.trim() && uid.trim() !== user?.uid,
    );
    return otherUid ? 'Interview partner' : 'Call';
  }, [ctx?.participantUids, conversation?.participantUids, user?.uid]);

  const openVideoCall = (call: VideoCallSession) => {
    router.push({
      pathname: '/video-call/[conversationId]',
      params: {
        conversationId,
        callId: call.id,
        matchId: call.matchId || matchId,
        displayName: peerLabel,
      },
    });
  };

  const onSend = async () => {
    if (!draft.trim()) return;
    await sendMessage(conversationId, draft.trim());
    setDraft('');
  };

  const onCreateProposal = async (draftSchedule: { proposedAt: Date; scheduleType: string }) => {
    if (!user?.uid || !matchId) return;
    setScheduleBusy(true);
    try {
      await createScheduleProposal({
        conversationId,
        matchId,
        proposerUid: user.uid,
        proposedAt: draftSchedule.proposedAt,
        scheduleType: draftSchedule.scheduleType,
        jobId: ctx?.jobId,
        note: draft.trim() || null,
      });
      if (draft.trim()) setDraft('');
    } finally {
      setScheduleBusy(false);
    }
  };

  const onVideoCall = async () => {
    if (!user?.uid || !matchId.trim()) return;
    const cam = await Camera.requestCameraPermissionsAsync();
    const mic = await Camera.requestMicrophonePermissionsAsync();
    if (cam.status !== 'granted' || mic.status !== 'granted') return;

    const peers = (ctx?.participantUids ?? conversation?.participantUids ?? []).filter(
      (uid) => uid.trim() && uid.trim() !== user.uid,
    );
    const calleeUid = peers[0]?.trim();
    if (!calleeUid) return;

    const call = await startVideoCall({
      conversationId,
      matchId,
      callerUid: user.uid,
      calleeUid,
      jobId: ctx?.jobId ?? undefined,
      jobTitle: 'WorkNow call',
    });

    openVideoCall(call);
  };

  const onRespond = async (action: 'accept' | 'decline') => {
    if (!user?.uid || !activeProposal) return;
    setScheduleBusy(true);
    try {
      await respondToScheduleProposal({
        proposalId: activeProposal.id,
        responderUid: user.uid,
        action,
      });
    } finally {
      setScheduleBusy(false);
    }
  };

  return (
    <View style={[styles.root, { paddingTop: insets.top }]}>
      <View style={styles.header}>
        <Pressable onPress={() => router.back()}>
          <Text style={styles.back}>← Back</Text>
        </Pressable>
        <Text style={styles.title}>Chat</Text>
        <View style={styles.headerActions}>
          <Pressable onPress={() => setScheduleOpen(true)} disabled={scheduleBusy}>
            <Calendar size={20} color={BananiSwipeHire.green} />
          </Pressable>
          <Pressable onPress={() => void onVideoCall()} disabled={!matchId.trim()}>
            <Video size={20} color={BananiSwipeHire.green} />
          </Pressable>
        </View>
      </View>

      {activeProposal ? (
        <ScheduleProposalBanner
          proposal={activeProposal}
          currentUid={user?.uid ?? ''}
          busy={scheduleBusy}
          onAccept={() => onRespond('accept')}
          onDecline={() => onRespond('decline')}
        />
      ) : null}

      {latestCall && user?.uid ? (
        <VideoCallBanner
          call={latestCall}
          currentUid={user.uid}
          displayName={peerLabel}
          onAccept={async () => {
            await acceptVideoCall(latestCall.id, user.uid);
            openVideoCall(latestCall);
          }}
          onDecline={() => void declineVideoCall(latestCall.id, user.uid)}
          onOpenCall={() => openVideoCall(latestCall)}
          onCancel={() => void declineVideoCall(latestCall.id, user.uid)}
          onEndActive={() => void endVideoCall(latestCall.id, user.uid)}
        />
      ) : null}

      {activeAppointment && !activeProposal ? (
        <View style={styles.apptBanner}>
          <Text style={styles.apptTitle}>
            Confirmed {activeAppointment.scheduleType.replace('_', ' ')}
          </Text>
          <Text style={styles.apptSub}>
            {activeAppointment.scheduledAt.toLocaleString(undefined, {
              weekday: 'short',
              month: 'short',
              day: 'numeric',
              hour: 'numeric',
              minute: '2-digit',
            })}
          </Text>
        </View>
      ) : null}

      <FlatList
        data={messages}
        keyExtractor={(m) => m.id}
        inverted
        contentContainerStyle={{ padding: 16, gap: 8 }}
        renderItem={({ item }) => (
          <View style={[styles.bubble, item.senderUid === user?.uid && styles.bubbleMine]}>
            <Text style={styles.bubbleText}>{item.text}</Text>
          </View>
        )}
      />

      <View style={[styles.composer, { paddingBottom: insets.bottom + 8 }]}>
        <TextInput
          style={styles.input}
          value={draft}
          onChangeText={setDraft}
          placeholder="Message…"
          placeholderTextColor={BananiSwipeHire.mutedForeground}
        />
        <Pressable style={styles.send} onPress={onSend}>
          <Text style={styles.sendText}>Send</Text>
        </Pressable>
      </View>

      {scheduleBusy ? (
        <View style={styles.busyOverlay}>
          <ActivityIndicator color={BananiSwipeHire.gold} />
        </View>
      ) : null}

      <ScheduleSheet
        visible={scheduleOpen}
        onClose={() => setScheduleOpen(false)}
        onSubmit={onCreateProposal}
      />
    </View>
  );
}

const styles = StyleSheet.create({
  root: { flex: 1, backgroundColor: BananiSwipeHire.background },
  header: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    paddingHorizontal: 16,
    paddingVertical: 12,
    borderBottomWidth: 1,
    borderBottomColor: BananiSwipeHire.border,
  },
  headerActions: { flexDirection: 'row', gap: 16, alignItems: 'center' },
  back: { color: BananiSwipeHire.mutedForeground, fontSize: 14 },
  title: { fontSize: 17, fontWeight: '800', color: BananiSwipeHire.foreground },
  apptBanner: {
    marginHorizontal: 12,
    marginBottom: 8,
    padding: 10,
    borderRadius: 10,
    backgroundColor: BananiSwipeHire.card,
    borderWidth: 1,
    borderColor: BananiSwipeHire.border,
  },
  apptTitle: { fontWeight: '700', color: BananiSwipeHire.green, fontSize: 12 },
  apptSub: { fontSize: 11, color: BananiSwipeHire.mutedForeground, marginTop: 2 },
  bubble: {
    alignSelf: 'flex-start',
    maxWidth: '80%',
    backgroundColor: BananiSwipeHire.card,
    padding: 10,
    borderRadius: 12,
  },
  bubbleMine: { alignSelf: 'flex-end', backgroundColor: 'rgba(16, 185, 129, 0.2)' },
  bubbleText: { color: BananiSwipeHire.foreground, fontSize: 14 },
  composer: {
    flexDirection: 'row',
    gap: 8,
    paddingHorizontal: 12,
    paddingTop: 8,
    borderTopWidth: 1,
    borderTopColor: BananiSwipeHire.border,
  },
  input: {
    flex: 1,
    backgroundColor: BananiSwipeHire.card,
    borderRadius: 12,
    paddingHorizontal: 14,
    paddingVertical: 10,
    color: BananiSwipeHire.foreground,
    borderWidth: 1,
    borderColor: BananiSwipeHire.border,
  },
  send: {
    backgroundColor: BananiSwipeHire.green,
    paddingHorizontal: 16,
    justifyContent: 'center',
    borderRadius: 12,
  },
  sendText: { fontWeight: '800', color: BananiSwipeHire.greenForeground },
  busyOverlay: {
    ...StyleSheet.absoluteFill,
    backgroundColor: 'rgba(0,0,0,0.25)',
    alignItems: 'center',
    justifyContent: 'center',
  },
});
