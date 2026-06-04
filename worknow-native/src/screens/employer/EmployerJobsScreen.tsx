import { useRouter } from 'expo-router';
import { Edit, Plus, RotateCcw, Trash2 } from 'lucide-react-native';
import { Pressable, ScrollView, StyleSheet, Text, View } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { BananiImage } from '../../components/BananiImage';
import { useBackend } from '../../context/BackendContext';
import { resolveMediaUri } from '../../lib/mediaUri';
import { BananiSwipeHire } from '../../theme/bananiSwipeHire';

export function EmployerJobsScreen() {
  const insets = useSafeAreaInsets();
  const router = useRouter();
  const { employerJobs, setJobStatus } = useBackend();

  const active = employerJobs.filter((j) => j.status === 'active').length;
  const closed = employerJobs.filter((j) => j.status === 'closed').length;

  return (
    <View style={[styles.root, { paddingTop: insets.top }]}>
      <View style={styles.header}>
        <View style={styles.headerRow}>
          <View>
            <Text style={styles.title}>My Jobs</Text>
            <Text style={styles.sub}>Create, manage & track postings</Text>
          </View>
          <Pressable style={styles.postBtn} onPress={() => router.push('/job-form/new')}>
            <Plus size={14} color={BananiSwipeHire.greenForeground} />
            <Text style={styles.postBtnText}>Post a Job</Text>
          </Pressable>
        </View>
        <View style={styles.stats}>
          {[
            { label: 'Total', value: String(employerJobs.length) },
            { label: 'Active', value: String(active), green: true },
            { label: 'Closed', value: String(closed) },
          ].map((s) => (
            <View key={s.label} style={styles.stat}>
              <Text style={styles.statLabel}>{s.label}</Text>
              <Text style={[styles.statValue, s.green && styles.statGreen]}>{s.value}</Text>
            </View>
          ))}
        </View>
      </View>
      <ScrollView contentContainerStyle={[styles.scroll, { paddingBottom: insets.bottom + 120 }]}>
        {employerJobs.length === 0 ? (
          <View style={styles.empty}>
            <Text style={styles.emptyTitle}>No job postings yet</Text>
            <Text style={styles.emptySub}>Create your first role to start matching with talent.</Text>
            <Pressable style={styles.emptyBtn} onPress={() => router.push('/job-form/new')}>
              <Text style={styles.emptyBtnText}>Post a Job</Text>
            </Pressable>
          </View>
        ) : null}
        {employerJobs.map((job) => (
          <View key={job.id} style={[styles.jobCard, job.status === 'closed' && styles.jobClosed]}>
            <BananiImage
              uri={resolveMediaUri(job.imageUrl, 'swipeJob')}
              style={styles.jobThumb}
            />
            <View style={styles.jobTop}>
              <View>
                <Text style={job.status === 'active' ? styles.badgeActive : styles.badgeClosed}>
                  {job.status === 'active' ? 'Active' : 'Closed'}
                </Text>
                <Text style={styles.jobTitle}>{job.title}</Text>
                <Text style={styles.jobSub}>{job.schedule}</Text>
              </View>
              <Text style={job.status === 'active' ? styles.jobPay : styles.jobPayMuted}>{job.pay}</Text>
            </View>
            <View style={styles.jobFooter}>
              <Text style={styles.loc}>{job.location}</Text>
              {job.status === 'active' ? (
                <View style={styles.jobActions}>
                  <Pressable style={styles.editBtn} onPress={() => router.push(`/job-form/${job.id}`)}>
                    <Edit size={12} color={BananiSwipeHire.green} />
                    <Text style={styles.editText}>Edit</Text>
                  </Pressable>
                  <Pressable style={styles.delBtn} onPress={() => setJobStatus(job.id, 'closed')}>
                    <Trash2 size={12} color="#f87171" />
                    <Text style={styles.delText}>Delete</Text>
                  </Pressable>
                </View>
              ) : (
                <Pressable style={styles.reactivate} onPress={() => setJobStatus(job.id, 'active')}>
                  <RotateCcw size={12} color="rgba(16, 185, 129, 0.8)" />
                  <Text style={styles.reactivateText}>Reactivate</Text>
                </Pressable>
              )}
            </View>
          </View>
        ))}
      </ScrollView>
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
    gap: 16,
  },
  headerRow: { flexDirection: 'row', justifyContent: 'space-between', alignItems: 'flex-start' },
  title: { fontSize: 24, fontWeight: '800', color: BananiSwipeHire.foreground },
  sub: { fontSize: 12, color: BananiSwipeHire.mutedForeground, marginTop: 2 },
  postBtn: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 4,
    backgroundColor: BananiSwipeHire.green,
    paddingHorizontal: 14,
    paddingVertical: 8,
    borderRadius: 12,
  },
  postBtnText: { fontSize: 12, fontWeight: '700', color: BananiSwipeHire.greenForeground },
  stats: { flexDirection: 'row', gap: 12 },
  stat: {
    flex: 1,
    backgroundColor: 'rgba(13, 17, 23, 0.6)',
    borderWidth: 1,
    borderColor: BananiSwipeHire.border,
    borderRadius: 12,
    padding: 10,
    alignItems: 'center',
  },
  statLabel: { fontSize: 10, color: BananiSwipeHire.mutedForeground, textTransform: 'uppercase' },
  statValue: { fontSize: 16, fontWeight: '800', color: BananiSwipeHire.foreground, marginTop: 2 },
  statGreen: { color: BananiSwipeHire.green },
  scroll: { padding: 20, gap: 16 },
  empty: {
    padding: 24,
    alignItems: 'center',
    gap: 8,
    borderRadius: 16,
    borderWidth: 1,
    borderColor: BananiSwipeHire.border,
    backgroundColor: BananiSwipeHire.card,
  },
  emptyTitle: { fontSize: 16, fontWeight: '800', color: BananiSwipeHire.foreground },
  emptySub: { fontSize: 12, color: BananiSwipeHire.mutedForeground, textAlign: 'center' },
  emptyBtn: {
    marginTop: 8,
    backgroundColor: BananiSwipeHire.green,
    paddingHorizontal: 16,
    paddingVertical: 10,
    borderRadius: 12,
  },
  emptyBtnText: { fontSize: 12, fontWeight: '800', color: BananiSwipeHire.greenForeground },
  jobCard: {
    backgroundColor: BananiSwipeHire.card,
    borderWidth: 1,
    borderColor: 'rgba(33, 38, 45, 0.6)',
    borderRadius: 16,
    padding: 16,
    gap: 12,
  },
  jobThumb: { width: '100%', height: 120, borderRadius: 12 },
  jobClosed: { backgroundColor: BananiSwipeHire.cardDark, opacity: 0.75 },
  jobTop: { flexDirection: 'row', justifyContent: 'space-between' },
  badgeActive: {
    fontSize: 9,
    fontWeight: '800',
    color: BananiSwipeHire.green,
    backgroundColor: 'rgba(16, 185, 129, 0.1)',
    borderWidth: 1,
    borderColor: 'rgba(16, 185, 129, 0.35)',
    paddingHorizontal: 8,
    paddingVertical: 2,
    borderRadius: 4,
    alignSelf: 'flex-start',
    textTransform: 'uppercase',
  },
  badgeClosed: {
    fontSize: 9,
    fontWeight: '800',
    color: BananiSwipeHire.mutedForeground,
    backgroundColor: BananiSwipeHire.muted,
    paddingHorizontal: 8,
    paddingVertical: 2,
    borderRadius: 4,
    alignSelf: 'flex-start',
    textTransform: 'uppercase',
  },
  jobTitle: { fontSize: 16, fontWeight: '700', color: BananiSwipeHire.foreground, marginTop: 6 },
  jobSub: { fontSize: 12, color: BananiSwipeHire.mutedForeground },
  jobPay: { fontSize: 14, fontWeight: '800', color: BananiSwipeHire.green },
  jobPayMuted: { fontSize: 12, fontWeight: '700', color: BananiSwipeHire.mutedForeground },
  jobFooter: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    paddingTop: 12,
    borderTopWidth: 1,
    borderTopColor: 'rgba(33, 38, 45, 0.4)',
  },
  loc: { fontSize: 12, color: BananiSwipeHire.mutedForeground },
  jobActions: { flexDirection: 'row', gap: 12 },
  editBtn: { flexDirection: 'row', alignItems: 'center', gap: 4 },
  editText: { fontSize: 12, fontWeight: '700', color: BananiSwipeHire.green },
  delBtn: { flexDirection: 'row', alignItems: 'center', gap: 4 },
  delText: { fontSize: 12, fontWeight: '700', color: '#f87171' },
  reactivate: { flexDirection: 'row', alignItems: 'center', gap: 4 },
  reactivateText: { fontSize: 12, fontWeight: '700', color: 'rgba(16, 185, 129, 0.8)' },
});
