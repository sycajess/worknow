import { Heart, HeartOff, MapPin } from 'lucide-react-native';
import { useState } from 'react';
import { Pressable, ScrollView, StyleSheet, Text, View } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { useBackend } from '../../context/BackendContext';
import { BananiSwipeHire } from '../../theme/bananiSwipeHire';

/** Banani `WorkerLikes.jsx` */
export function WorkerLikesScreen() {
  const insets = useSafeAreaInsets();
  const [segment, setSegment] = useState(0);
  const { workerLikes, activeJobs } = useBackend();

  const youLiked = workerLikes
    .map((like) => activeJobs.find((j) => j.id === like.targetUid || j.id === like.jobId))
    .filter((j): j is NonNullable<typeof j> => Boolean(j));

  return (
    <View style={[styles.root, { paddingTop: insets.top }]}>
      <View style={styles.header}>
        <Text style={styles.title}>Likes</Text>
        <View style={styles.segment}>
          <Pressable
            style={[styles.segBtn, segment === 0 && styles.segActive]}
            onPress={() => setSegment(0)}
          >
            <Text style={[styles.segText, segment === 0 && styles.segTextActive]}>Liked You</Text>
          </Pressable>
          <Pressable
            style={[styles.segBtn, segment === 1 && styles.segActive]}
            onPress={() => setSegment(1)}
          >
            <Text style={[styles.segText, segment === 1 && styles.segTextActive]}>You Liked</Text>
          </Pressable>
        </View>
      </View>
      <ScrollView contentContainerStyle={[styles.scroll, { paddingBottom: insets.bottom + 120 }]}>
        {segment === 0 ? (
          <View style={styles.section}>
            <View style={styles.sectionHead}>
              <Text style={styles.sectionTitle}>Pending Job Offers (2)</Text>
              <Text style={styles.urgent}>Urgent</Text>
            </View>
            {youLiked.slice(0, 2).map((job) => (
              <View key={job.id} style={styles.offerCard}>
                <View style={styles.thumb} />
                <View style={styles.offerBody}>
                  <Text style={styles.offerCo}>{job.title}</Text>
                  <Text style={styles.offerRole}>{job.role}</Text>
                  <View style={styles.offerMeta}>
                    <MapPin size={10} color={BananiSwipeHire.mutedForeground} />
                    <Text style={styles.metaText}>{job.location}</Text>
                    <Text style={styles.metaText}>•</Text>
                    <Text style={styles.metaPay}>{job.pay}</Text>
                  </View>
                </View>
                <Pressable style={styles.heartBtn}>
                  <Heart size={16} color={BananiSwipeHire.goldForeground} fill={BananiSwipeHire.goldForeground} />
                </Pressable>
              </View>
            ))}
          </View>
        ) : (
          <View style={styles.section}>
            <Text style={styles.sectionTitle}>You liked ({youLiked.length})</Text>
            {youLiked.map((job) => (
              <View key={job.id} style={styles.offerCard}>
                <View style={styles.thumb} />
                <View style={styles.offerBody}>
                  <Text style={styles.offerCo}>{job.title}</Text>
                  <Text style={styles.offerRole}>{job.role}</Text>
                  <View style={styles.offerMeta}>
                    <MapPin size={10} color={BananiSwipeHire.mutedForeground} />
                    <Text style={styles.metaText}>{job.location}</Text>
                    <Text style={styles.metaText}>•</Text>
                    <Text style={styles.metaPay}>{job.pay}</Text>
                  </View>
                </View>
                <Pressable style={styles.heartBtn}>
                  <Heart size={16} color={BananiSwipeHire.goldForeground} fill={BananiSwipeHire.goldForeground} />
                </Pressable>
              </View>
            ))}
          </View>
        )}
        {segment === 1 && youLiked.length === 0 ? (
          <View style={styles.emptySection}>
            <Text style={styles.emptyHint}>When Empty: You Liked Tab</Text>
            <View style={styles.emptyBox}>
              <View style={styles.emptyIcon}>
                <HeartOff size={18} color={BananiSwipeHire.mutedForeground} />
              </View>
              <Text style={styles.emptyTitle}>No likes yet</Text>
              <Text style={styles.emptySub}>Jobs you swipe right on in Discover will show up here.</Text>
            </View>
          </View>
        ) : null}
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
  },
  title: { fontSize: 24, fontWeight: '800', color: BananiSwipeHire.foreground },
  segment: {
    flexDirection: 'row',
    backgroundColor: BananiSwipeHire.card,
    borderWidth: 1,
    borderColor: 'rgba(33, 38, 45, 0.5)',
    borderRadius: 12,
    padding: 4,
    marginTop: 12,
  },
  segBtn: { flex: 1, paddingVertical: 8, borderRadius: 8, alignItems: 'center' },
  segActive: { backgroundColor: BananiSwipeHire.gold },
  segText: { fontSize: 12, fontWeight: '600', color: BananiSwipeHire.mutedForeground },
  segTextActive: { fontWeight: '700', color: BananiSwipeHire.goldForeground },
  scroll: { padding: 20, gap: 20 },
  section: { gap: 12 },
  sectionHead: { flexDirection: 'row', justifyContent: 'space-between', alignItems: 'center' },
  sectionTitle: {
    fontSize: 12,
    fontWeight: '700',
    color: BananiSwipeHire.mutedForeground,
    textTransform: 'uppercase',
    letterSpacing: 1,
  },
  urgent: {
    fontSize: 10,
    fontWeight: '700',
    color: BananiSwipeHire.gold,
    backgroundColor: 'rgba(245, 197, 24, 0.1)',
    paddingHorizontal: 8,
    paddingVertical: 2,
    borderRadius: 999,
  },
  offerCard: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 16,
    backgroundColor: BananiSwipeHire.card,
    borderWidth: 1,
    borderColor: 'rgba(33, 38, 45, 0.6)',
    borderRadius: 16,
    padding: 16,
  },
  thumb: { width: 56, height: 56, borderRadius: 12, backgroundColor: BananiSwipeHire.background },
  offerBody: { flex: 1 },
  offerCo: { fontSize: 14, fontWeight: '700', color: BananiSwipeHire.foreground },
  offerRole: { fontSize: 12, fontWeight: '700', color: BananiSwipeHire.gold, marginTop: 2 },
  offerMeta: { flexDirection: 'row', alignItems: 'center', gap: 6, marginTop: 4 },
  metaText: { fontSize: 11, color: BananiSwipeHire.mutedForeground },
  metaPay: { fontSize: 11, fontWeight: '600', color: 'rgba(240, 243, 246, 0.9)' },
  heartBtn: {
    width: 36,
    height: 36,
    borderRadius: 18,
    backgroundColor: BananiSwipeHire.gold,
    alignItems: 'center',
    justifyContent: 'center',
  },
  emptySection: { borderTopWidth: 1, borderTopColor: 'rgba(33, 38, 45, 0.4)', paddingTop: 20, alignItems: 'center', gap: 12 },
  emptyHint: { fontSize: 11, fontWeight: '700', color: BananiSwipeHire.mutedForeground, textTransform: 'uppercase', letterSpacing: 2 },
  emptyBox: {
    backgroundColor: 'rgba(22, 27, 34, 0.4)',
    borderWidth: 1,
    borderColor: 'rgba(33, 38, 45, 0.4)',
    borderRadius: 16,
    padding: 20,
    alignItems: 'center',
    width: '100%',
  },
  emptyIcon: {
    width: 40,
    height: 40,
    borderRadius: 20,
    backgroundColor: 'rgba(33, 38, 45, 0.6)',
    alignItems: 'center',
    justifyContent: 'center',
    marginBottom: 8,
  },
  emptyTitle: { fontSize: 12, fontWeight: '700', color: BananiSwipeHire.foreground },
  emptySub: { fontSize: 11, color: BananiSwipeHire.mutedForeground, textAlign: 'center', marginTop: 4, maxWidth: 240 },
});
