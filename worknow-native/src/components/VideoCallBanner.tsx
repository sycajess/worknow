import { Pressable, StyleSheet, Text, View } from 'react-native';
import type { VideoCallSession } from '../data/videoCall';
import { isTerminalVideoCallStatus } from '../data/videoCall';
import { BananiSwipeHire } from '../theme/bananiSwipeHire';

type Props = {
  call: VideoCallSession;
  currentUid: string;
  displayName: string;
  onAccept: () => void;
  onDecline: () => void;
  onOpenCall: () => void;
  onCancel: () => void;
  onEndActive: () => void;
};

export function VideoCallBanner({
  call,
  currentUid,
  displayName,
  onAccept,
  onDecline,
  onOpenCall,
  onCancel,
  onEndActive,
}: Props) {
  if (isTerminalVideoCallStatus(call.status)) return null;

  const isIncoming =
    call.status === 'ringing' && call.calleeUid.trim() === currentUid.trim();
  const isActive = call.status === 'active';
  const isOutgoingRinging =
    call.status === 'ringing' && call.callerUid.trim() === currentUid.trim();

  const title = isIncoming
    ? 'Incoming interview call'
    : isActive
      ? 'Video interview in progress'
      : 'Calling…';

  return (
    <View style={styles.wrap}>
      <Text style={styles.title}>📹 {title}</Text>
      <Text style={styles.sub}>
        {displayName} • {call.status}
        {call.jobTitle ? ` • ${call.jobTitle}` : ''}
      </Text>
      {isIncoming ? (
        <View style={styles.row}>
          <Pressable style={styles.accept} onPress={onAccept}>
            <Text style={styles.acceptText}>Accept</Text>
          </Pressable>
          <Pressable style={styles.decline} onPress={onDecline}>
            <Text style={styles.declineText}>Decline</Text>
          </Pressable>
        </View>
      ) : null}
      {isActive ? (
        <View style={styles.row}>
          <Pressable style={styles.accept} onPress={onOpenCall}>
            <Text style={styles.acceptText}>Open call</Text>
          </Pressable>
          <Pressable style={styles.decline} onPress={onEndActive}>
            <Text style={styles.declineText}>End call</Text>
          </Pressable>
        </View>
      ) : null}
      {isOutgoingRinging ? (
        <View style={styles.row}>
          <Pressable style={styles.accept} onPress={onOpenCall}>
            <Text style={styles.acceptText}>Open call</Text>
          </Pressable>
          <Pressable style={styles.decline} onPress={onCancel}>
            <Text style={styles.declineText}>Cancel</Text>
          </Pressable>
        </View>
      ) : null}
    </View>
  );
}

const styles = StyleSheet.create({
  wrap: {
    marginHorizontal: 12,
    marginBottom: 8,
    padding: 12,
    borderRadius: 14,
    backgroundColor: BananiSwipeHire.card,
    borderWidth: 1,
    borderColor: BananiSwipeHire.border,
  },
  title: { color: BananiSwipeHire.foreground, fontWeight: '700', fontSize: 14 },
  sub: { color: BananiSwipeHire.mutedForeground, fontSize: 12, marginTop: 4 },
  row: { flexDirection: 'row', gap: 8, marginTop: 10 },
  accept: {
    flex: 1,
    backgroundColor: BananiSwipeHire.green,
    paddingVertical: 10,
    borderRadius: 10,
    alignItems: 'center',
  },
  acceptText: { color: BananiSwipeHire.greenForeground, fontWeight: '800', fontSize: 13 },
  decline: {
    flex: 1,
    borderWidth: 1,
    borderColor: BananiSwipeHire.border,
    paddingVertical: 10,
    borderRadius: 10,
    alignItems: 'center',
  },
  declineText: { color: BananiSwipeHire.foreground, fontWeight: '700', fontSize: 13 },
});
