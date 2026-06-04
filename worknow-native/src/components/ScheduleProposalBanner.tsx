import { Calendar, Check, X } from 'lucide-react-native';
import { ActivityIndicator, Pressable, StyleSheet, Text, View } from 'react-native';
import type { ScheduleProposal } from '../domain/types';
import { isOpenProposal, scheduleTypeLabel } from '../data/scheduling';
import { BananiSwipeHire } from '../theme/bananiSwipeHire';

type Props = {
  proposal: ScheduleProposal;
  currentUid: string;
  busy?: boolean;
  onAccept: () => void;
  onDecline: () => void;
};

export function ScheduleProposalBanner({ proposal, currentUid, busy, onAccept, onDecline }: Props) {
  const isProposer = proposal.proposerUid === currentUid;
  const canRespond = isOpenProposal(proposal) && !isProposer;
  const when = proposal.proposedAt.toLocaleString(undefined, {
    weekday: 'short',
    month: 'short',
    day: 'numeric',
    hour: 'numeric',
    minute: '2-digit',
  });

  return (
    <View style={styles.banner}>
      <View style={styles.head}>
        <Calendar size={16} color={BananiSwipeHire.green} />
        <Text style={styles.title}>
          {scheduleTypeLabel(proposal.scheduleType)} · {proposal.status}
        </Text>
      </View>
      <Text style={styles.when}>{when}</Text>
      {proposal.note ? <Text style={styles.note}>{proposal.note}</Text> : null}
      {canRespond ? (
        <View style={styles.actions}>
          {busy ? (
            <ActivityIndicator color={BananiSwipeHire.green} />
          ) : (
            <>
              <Pressable style={styles.accept} onPress={onAccept}>
                <Check size={14} color="#fff" />
                <Text style={styles.acceptText}>Accept</Text>
              </Pressable>
              <Pressable style={styles.decline} onPress={onDecline}>
                <X size={14} color="#f87171" />
                <Text style={styles.declineText}>Decline</Text>
              </Pressable>
            </>
          )}
        </View>
      ) : (
        <Text style={styles.hint}>
          {isProposer ? 'Waiting for the other party to respond.' : 'Proposal closed.'}
        </Text>
      )}
    </View>
  );
}

const styles = StyleSheet.create({
  banner: {
    marginHorizontal: 12,
    marginBottom: 8,
    padding: 12,
    borderRadius: 12,
    backgroundColor: 'rgba(16, 185, 129, 0.08)',
    borderWidth: 1,
    borderColor: 'rgba(16, 185, 129, 0.35)',
    gap: 6,
  },
  head: { flexDirection: 'row', alignItems: 'center', gap: 8 },
  title: { fontSize: 13, fontWeight: '800', color: BananiSwipeHire.foreground },
  when: { fontSize: 12, color: BananiSwipeHire.mutedForeground },
  note: { fontSize: 12, color: BananiSwipeHire.foreground, fontStyle: 'italic' },
  actions: { flexDirection: 'row', gap: 10, marginTop: 4 },
  accept: {
    flex: 1,
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'center',
    gap: 6,
    backgroundColor: BananiSwipeHire.green,
    paddingVertical: 8,
    borderRadius: 8,
  },
  acceptText: { fontWeight: '700', color: '#fff', fontSize: 12 },
  decline: {
    flex: 1,
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'center',
    gap: 6,
    borderWidth: 1,
    borderColor: 'rgba(248, 113, 113, 0.5)',
    paddingVertical: 8,
    borderRadius: 8,
  },
  declineText: { fontWeight: '700', color: '#f87171', fontSize: 12 },
  hint: { fontSize: 11, color: BananiSwipeHire.mutedForeground, marginTop: 4 },
});
