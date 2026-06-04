import { Calendar, CheckCircle, Clock } from 'lucide-react-native';
import { ScrollView, StyleSheet, Text, View } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { useBackend } from '../../context/BackendContext';
import { BananiSwipeHire } from '../../theme/bananiSwipeHire';

/** Banani `WorkerWork` screen — matches MCP export + Flutter `WorkerContractsPayrollPage`. */
export function WorkerWorkScreen() {
  const insets = useSafeAreaInsets();
  const { workerContracts, shiftLogs } = useBackend();
  const upcoming = workerContracts[0];
  const completed = shiftLogs.find((s) => s.shiftStatus === 'completed');

  return (
    <View style={[styles.root, { paddingTop: insets.top }]}>
      <View style={styles.header}>
        <Text style={styles.title}>Work</Text>
      </View>

      <ScrollView
        style={styles.scroll}
        contentContainerStyle={[styles.content, { paddingBottom: insets.bottom + 120 }]}
        showsVerticalScrollIndicator={false}
      >
        <View style={styles.section}>
          <View style={styles.sectionHead}>
            <Text style={styles.sectionTitle}>Upcoming shifts & jobs</Text>
            <View style={styles.liveDot} />
          </View>
          {upcoming ? (
            <ShiftCard
              badge="Upcoming"
              badgeStyle="upcoming"
              title={upcoming.jobTitle}
              subtitle={`${upcoming.companyName} • ${upcoming.jobLocation}`}
              pay={upcoming.payRateLabel}
              payLabel="Estimated Pay"
              date={upcoming.scheduleLabel}
              time={upcoming.scheduleLabel}
            />
          ) : (
            <Text style={styles.empty}>No upcoming contracts</Text>
          )}
        </View>

        <View style={styles.section}>
          <Text style={styles.sectionTitle}>Completed history</Text>
          {completed ? (
            <ShiftCard
              badge="Completed"
              badgeStyle="completed"
              title="Completed shift"
              subtitle={`${completed.hoursWorked} hrs logged`}
              pay={`$${completed.totalPay.toFixed(2)}`}
              payLabel="Paid"
              date="Shift complete"
              completed
              fundsReleased
            />
          ) : (
            <Text style={styles.empty}>No completed shifts yet</Text>
          )}
        </View>

        <View style={styles.emptySection}>
          <Text style={styles.emptyHint}>If there is no active jobs:</Text>
          <View style={styles.emptyBox}>
            <Text style={styles.emptyText}>
              No upcoming shifts or jobs. Active work appears here.
            </Text>
          </View>
          <View style={styles.emptyBox}>
            <Text style={[styles.emptyText, styles.emptyMuted]}>No completed jobs yet.</Text>
          </View>
        </View>
      </ScrollView>
    </View>
  );
}

function ShiftCard({
  badge,
  badgeStyle,
  title,
  subtitle,
  pay,
  payLabel,
  date,
  time,
  completed,
  fundsReleased,
}: {
  badge: string;
  badgeStyle: 'upcoming' | 'completed';
  title: string;
  subtitle: string;
  pay: string;
  payLabel: string;
  date: string;
  time?: string;
  completed?: boolean;
  fundsReleased?: boolean;
}) {
  return (
    <View style={[styles.card, completed && styles.cardCompleted]}>
      <View style={styles.cardTop}>
        <View style={styles.cardLeft}>
          <Text
            style={[
              styles.badge,
              badgeStyle === 'upcoming' ? styles.badgeUpcoming : styles.badgeCompleted,
            ]}
          >
            {badge}
          </Text>
          <Text style={[styles.cardTitle, completed && styles.cardTitleSm]}>{title}</Text>
          <Text style={styles.cardSubtitle}>{subtitle}</Text>
        </View>
        <View style={styles.cardRight}>
          <Text style={[styles.pay, !completed && styles.payGold]}>{pay}</Text>
          <Text style={styles.payLabel}>{payLabel}</Text>
        </View>
      </View>
      <View style={styles.cardFooter}>
        {fundsReleased ? (
          <>
            <Text style={styles.footerMuted}>{date}</Text>
            <View style={styles.fundsRow}>
              <CheckCircle size={12} color={BananiSwipeHire.green} />
              <Text style={styles.fundsText}>Funds Released</Text>
            </View>
          </>
        ) : (
          <>
            <View style={styles.metaRow}>
              <Calendar size={12} color={BananiSwipeHire.gold} />
              <Text style={styles.footerMuted}>{date}</Text>
            </View>
            {time ? (
              <View style={styles.metaRow}>
                <Clock size={12} color={BananiSwipeHire.gold} />
                <Text style={styles.footerMuted}>{time}</Text>
              </View>
            ) : null}
          </>
        )}
      </View>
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
  },
  title: {
    fontSize: 24,
    fontWeight: '800',
    color: BananiSwipeHire.foreground,
    letterSpacing: -0.4,
  },
  scroll: { flex: 1 },
  content: { padding: 20, gap: 24 },
  section: { gap: 12 },
  sectionHead: { flexDirection: 'row', justifyContent: 'space-between', alignItems: 'center' },
  empty: { fontSize: 12, color: BananiSwipeHire.mutedForeground, marginTop: 8 },
  sectionTitle: {
    fontSize: 12,
    fontWeight: '700',
    color: BananiSwipeHire.mutedForeground,
    textTransform: 'uppercase',
    letterSpacing: 1,
  },
  liveDot: {
    width: 8,
    height: 8,
    borderRadius: 4,
    backgroundColor: BananiSwipeHire.green,
  },
  card: {
    backgroundColor: BananiSwipeHire.card,
    borderWidth: 1,
    borderColor: 'rgba(33, 38, 45, 0.6)',
    borderRadius: 16,
    padding: 16,
    gap: 12,
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 4 },
    shadowOpacity: 0.35,
    shadowRadius: 12,
    elevation: 6,
  },
  cardCompleted: {
    backgroundColor: BananiSwipeHire.cardDark,
    borderColor: 'rgba(33, 38, 45, 0.4)',
    opacity: 0.85,
  },
  cardTop: { flexDirection: 'row', justifyContent: 'space-between' },
  cardLeft: { flex: 1, gap: 6 },
  cardRight: { alignItems: 'flex-end' },
  badge: {
    alignSelf: 'flex-start',
    fontSize: 10,
    fontWeight: '800',
    paddingHorizontal: 8,
    paddingVertical: 2,
    borderRadius: 4,
    textTransform: 'uppercase',
    letterSpacing: 0.5,
    overflow: 'hidden',
  },
  badgeUpcoming: {
    backgroundColor: 'rgba(245, 197, 24, 0.2)',
    color: BananiSwipeHire.gold,
  },
  badgeCompleted: {
    backgroundColor: BananiSwipeHire.muted,
    color: BananiSwipeHire.mutedForeground,
    fontWeight: '700',
  },
  cardTitle: { fontSize: 16, fontWeight: '700', color: BananiSwipeHire.foreground },
  cardTitleSm: { fontSize: 14 },
  cardSubtitle: { fontSize: 12, color: BananiSwipeHire.mutedForeground },
  pay: { fontSize: 12, fontWeight: '700', color: BananiSwipeHire.foreground },
  payGold: { fontWeight: '800', color: BananiSwipeHire.gold },
  payLabel: { fontSize: 10, color: BananiSwipeHire.mutedForeground },
  cardFooter: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    paddingTop: 12,
    borderTopWidth: 1,
    borderTopColor: 'rgba(33, 38, 45, 0.4)',
  },
  metaRow: { flexDirection: 'row', alignItems: 'center', gap: 6 },
  footerMuted: { fontSize: 12, color: BananiSwipeHire.mutedForeground },
  fundsRow: { flexDirection: 'row', alignItems: 'center', gap: 4 },
  fundsText: { fontSize: 12, fontWeight: '600', color: BananiSwipeHire.green },
  emptySection: {
    borderTopWidth: 1,
    borderTopColor: 'rgba(33, 38, 45, 0.4)',
    paddingTop: 20,
    gap: 12,
  },
  emptyHint: {
    fontSize: 10,
    fontWeight: '700',
    color: BananiSwipeHire.mutedForeground,
    textTransform: 'uppercase',
    letterSpacing: 2,
    textAlign: 'center',
  },
  emptyBox: {
    backgroundColor: 'rgba(22, 27, 34, 0.4)',
    borderWidth: 1,
    borderStyle: 'dashed',
    borderColor: BananiSwipeHire.border,
    borderRadius: 12,
    padding: 16,
    alignItems: 'center',
  },
  emptyText: { fontSize: 12, fontWeight: '500', color: BananiSwipeHire.foreground, textAlign: 'center' },
  emptyMuted: { color: BananiSwipeHire.mutedForeground },
});
