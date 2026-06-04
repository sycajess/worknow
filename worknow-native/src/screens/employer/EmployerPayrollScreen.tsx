import { Check, DollarSign, Plus } from 'lucide-react-native';
import { useState } from 'react';
import { Alert, Pressable, ScrollView, StyleSheet, Text, View } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { EmployerCreateContractSheet } from '../../components/EmployerCreateContractSheet';
import { useBackend } from '../../context/BackendContext';
import type { ShiftLog } from '../../domain/types';
import { BananiSwipeHire } from '../../theme/bananiSwipeHire';

function formatStatus(status: string): string {
  if (!status) return 'Unknown';
  return status.replace(/_/g, ' ').replace(/\b\w/g, (c) => c.toUpperCase());
}

function shiftBadgeStyle(status: string) {
  const s = status.toLowerCase();
  if (s === 'paid') return styles.accepted;
  if (s === 'completed' || s === 'processing') return styles.processing;
  return styles.pending;
}

function shiftSubtitle(shift: ShiftLog): string {
  const hrs = shift.hoursWorked > 0 ? `${shift.hoursWorked} hrs` : 'Hours pending';
  const pay = shift.totalPay > 0 ? `$${shift.totalPay.toFixed(2)}` : '';
  const date = shift.updatedAt.toLocaleDateString();
  return ['Shift', hrs, pay, date].filter(Boolean).join(' • ');
}

export function EmployerPayrollScreen() {
  const insets = useSafeAreaInsets();
  const { shiftLogs, completeEmployerShift, setEmployerShiftPaymentStatus } = useBackend();
  const [sendOpen, setSendOpen] = useState(false);
  const [busy, setBusy] = useState(false);

  const shiftCount = shiftLogs.length;

  const runAction = async (fn: () => Promise<void>) => {
    setBusy(true);
    try {
      await fn();
    } catch {
      Alert.alert('Action failed', 'Please try again.');
    } finally {
      setBusy(false);
    }
  };

  const onCompleteShift = (shift: ShiftLog) => {
    const defaultHours = shift.hoursWorked > 0 ? shift.hoursWorked : 8;
    Alert.alert(
      'Mark shift completed',
      `Log ${defaultHours} hours for this shift?`,
      [
        { text: 'Cancel', style: 'cancel' },
        {
          text: 'Complete',
          onPress: () => void runAction(() => completeEmployerShift(shift.id, defaultHours)),
        },
      ],
    );
  };

  return (
    <View style={[styles.root, { paddingTop: insets.top }]}>
      <View style={styles.header}>
        <Text style={styles.title}>Payroll</Text>
        <Text style={styles.sub}>Shifts & payments</Text>
        <View style={styles.stats}>
          <View style={styles.stat}>
            <Text style={styles.statLabel}>Shifts</Text>
            <Text style={[styles.statValue, { color: BananiSwipeHire.green }]}>
              {shiftCount} logged
            </Text>
          </View>
        </View>
      </View>
      <ScrollView contentContainerStyle={[styles.scroll, { paddingBottom: insets.bottom + 120 }]}>
        <View style={styles.cta}>
          <View style={styles.ctaHead}>
            <Text style={styles.ctaTitle}>Send shift</Text>
          </View>
          <Text style={styles.ctaSub}>Log a shift for a matched worker</Text>
          <Pressable style={styles.ctaBtn} onPress={() => setSendOpen(true)} disabled={busy}>
            <Plus size={14} color={BananiSwipeHire.greenForeground} />
            <Text style={styles.ctaBtnText}>Send shift to worker</Text>
          </Pressable>
        </View>

        <Text style={styles.sectionTitle}>Shift & Payroll</Text>
        {shiftLogs.length === 0 ? (
          <Text style={styles.empty}>
            No shift logs yet. Tap Send shift above to log one for a worker.
          </Text>
        ) : (
          shiftLogs.map((shift) => {
            const isCompleted = shift.shiftStatus.toLowerCase() === 'completed';
            const isPaid = shift.paymentStatus.toLowerCase() === 'paid';
            const isProcessing = shift.paymentStatus.toLowerCase() === 'processing';
            return (
              <View key={shift.id} style={styles.rowCard}>
                <View style={styles.rowTop}>
                  <View style={styles.rowBody}>
                    <Text style={styles.rowTitle}>Shift log</Text>
                    <Text style={styles.rowSub}>{shiftSubtitle(shift)}</Text>
                  </View>
                  <Text style={shiftBadgeStyle(shift.paymentStatus || shift.shiftStatus)}>
                    {formatStatus(shift.paymentStatus || shift.shiftStatus)}
                  </Text>
                </View>
                <Text style={styles.shiftDetail}>
                  Shift: {formatStatus(shift.shiftStatus)} • ${shift.hourlyRate.toFixed(2)}/hr
                </Text>
                <View style={styles.shiftActions}>
                  {!isCompleted ? (
                    <Pressable
                      style={styles.shiftBtn}
                      onPress={() => onCompleteShift(shift)}
                      disabled={busy}
                    >
                      <Check size={12} color={BananiSwipeHire.mutedForeground} />
                      <Text style={styles.shiftBtnText}>Mark completed</Text>
                    </Pressable>
                  ) : null}
                  {isCompleted && !isPaid && !isProcessing ? (
                    <Pressable
                      style={styles.shiftBtn}
                      onPress={() =>
                        void runAction(() =>
                          setEmployerShiftPaymentStatus(shift.id, 'processing'),
                        )
                      }
                      disabled={busy}
                    >
                      <Text style={styles.shiftBtnText}>Set processing</Text>
                    </Pressable>
                  ) : null}
                  {isCompleted && !isPaid ? (
                    <Pressable
                      style={styles.paidBtn}
                      onPress={() =>
                        void runAction(() => setEmployerShiftPaymentStatus(shift.id, 'paid'))
                      }
                      disabled={busy}
                    >
                      <DollarSign size={12} color={BananiSwipeHire.green} />
                      <Text style={styles.paidText}>Set paid</Text>
                    </Pressable>
                  ) : null}
                </View>
              </View>
            );
          })
        )}
      </ScrollView>
      <EmployerCreateContractSheet visible={sendOpen} onClose={() => setSendOpen(false)} />
    </View>
  );
}

const styles = StyleSheet.create({
  root: { flex: 1, backgroundColor: BananiSwipeHire.background },
  header: {
    paddingHorizontal: 20,
    paddingVertical: 16,
    borderBottomWidth: 1,
    borderBottomColor: 'rgba(33, 38, 45, 0.8)',
    backgroundColor: BananiSwipeHire.cardDark,
    gap: 8,
  },
  title: { fontSize: 24, fontWeight: '800', color: BananiSwipeHire.foreground },
  sub: { fontSize: 12, color: BananiSwipeHire.mutedForeground },
  stats: { flexDirection: 'row', gap: 12, marginTop: 8 },
  stat: { flex: 1 },
  statLabel: { fontSize: 11, color: BananiSwipeHire.mutedForeground },
  statValue: { fontSize: 14, fontWeight: '700', color: BananiSwipeHire.foreground },
  scroll: { padding: 16, gap: 12 },
  cta: {
    backgroundColor: BananiSwipeHire.card,
    borderRadius: 16,
    padding: 16,
    borderWidth: 1,
    borderColor: 'rgba(33, 38, 45, 0.8)',
    gap: 8,
  },
  ctaHead: { flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' },
  ctaTitle: { fontSize: 16, fontWeight: '800', color: BananiSwipeHire.foreground },
  ctaSub: { fontSize: 12, color: BananiSwipeHire.mutedForeground },
  ctaBtn: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'center',
    gap: 6,
    backgroundColor: BananiSwipeHire.green,
    borderRadius: 12,
    paddingVertical: 12,
    marginTop: 4,
  },
  ctaBtnText: { color: BananiSwipeHire.greenForeground, fontWeight: '700', fontSize: 14 },
  sectionTitle: {
    fontSize: 13,
    fontWeight: '700',
    color: BananiSwipeHire.mutedForeground,
    marginTop: 8,
    textTransform: 'uppercase',
    letterSpacing: 0.5,
  },
  empty: { fontSize: 13, color: BananiSwipeHire.mutedForeground, lineHeight: 20 },
  rowCard: {
    backgroundColor: BananiSwipeHire.card,
    borderRadius: 14,
    padding: 14,
    borderWidth: 1,
    borderColor: 'rgba(33, 38, 45, 0.8)',
    gap: 8,
  },
  rowTop: { flexDirection: 'row', alignItems: 'flex-start', gap: 10 },
  rowBody: { flex: 1, gap: 4 },
  rowTitle: { fontSize: 15, fontWeight: '700', color: BananiSwipeHire.foreground },
  rowSub: { fontSize: 12, color: BananiSwipeHire.mutedForeground },
  shiftDetail: { fontSize: 12, color: BananiSwipeHire.mutedForeground },
  shiftActions: { flexDirection: 'row', flexWrap: 'wrap', gap: 8 },
  shiftBtn: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 4,
    paddingHorizontal: 10,
    paddingVertical: 8,
    borderRadius: 8,
    borderWidth: 1,
    borderColor: 'rgba(33, 38, 45, 0.8)',
  },
  shiftBtnText: { fontSize: 12, color: BananiSwipeHire.mutedForeground },
  paidBtn: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 4,
    paddingHorizontal: 10,
    paddingVertical: 8,
    borderRadius: 8,
    backgroundColor: 'rgba(34, 197, 94, 0.15)',
  },
  paidText: { fontSize: 12, color: BananiSwipeHire.green, fontWeight: '600' },
  accepted: { fontSize: 11, fontWeight: '700', color: BananiSwipeHire.green },
  pending: { fontSize: 11, fontWeight: '700', color: '#F59E0B' },
  processing: { fontSize: 11, fontWeight: '700', color: '#38BDF8' },
});
