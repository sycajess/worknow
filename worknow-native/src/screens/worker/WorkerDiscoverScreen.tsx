import { useRouter } from 'expo-router';
import { useEffect, useMemo, useState } from 'react';
import { Bell } from 'lucide-react-native';
import { Pressable, StyleSheet, Text, View } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { DetailOverlay } from '../../components/DetailOverlay';
import { DiscoveryCaughtUp } from '../../components/DiscoveryCaughtUp';
import { DiscoveryHeaderRefreshButton } from '../../components/DiscoveryHeaderRefreshButton';
import { MatchCelebrationModal } from '../../components/MatchCelebrationModal';
import { SwipeCard } from '../../components/SwipeCard';
import { useBackend } from '../../context/BackendContext';
import { buildGalleryUris, resolveMediaUri } from '../../lib/mediaUri';
import { BananiSwipeHire } from '../../theme/bananiSwipeHire';

export function WorkerDiscoverScreen() {
  const insets = useSafeAreaInsets();
  const router = useRouter();
  const {
    workerJobFeed,
    recordJobSwipe,
    userRefreshDiscovery,
    discoveryRefreshing,
  } = useBackend();
  const [index, setIndex] = useState(0);
  const [showDetails, setShowDetails] = useState(false);
  const [matchChatId, setMatchChatId] = useState<string | null>(null);

  useEffect(() => {
    if (index >= workerJobFeed.length && workerJobFeed.length > 0) {
      setIndex(workerJobFeed.length - 1);
    } else if (workerJobFeed.length === 0) {
      setIndex(0);
    }
  }, [workerJobFeed.length, index]);

  const job =
    workerJobFeed.length > 0
      ? workerJobFeed[Math.min(index, workerJobFeed.length - 1)]
      : null;

  const tags = useMemo(() => {
    if (!job?.requiredSkills) return ['Immediate Shift', 'Tips Shared'];
    return job.requiredSkills.split(',').map((s) => s.trim()).filter(Boolean).slice(0, 3);
  }, [job]);

  if (!job) {
    return (
      <View style={[styles.root, { paddingTop: insets.top }]}>
        <View style={styles.header}>
          <View>
            <Text style={styles.kicker}>Discover</Text>
            <Text style={styles.title}>Find your next job</Text>
          </View>
          <View style={styles.headerActions}>
            <DiscoveryHeaderRefreshButton
              refreshing={discoveryRefreshing}
              onPress={() => void userRefreshDiscovery()}
            />
            <Pressable style={styles.bell} onPress={() => router.push('/notifications')}>
              <Bell size={18} color={BananiSwipeHire.foreground} />
              <View style={styles.bellDot} />
            </Pressable>
          </View>
        </View>
        <DiscoveryCaughtUp
          loading={discoveryRefreshing}
          title="You're up to date with every job here"
          subtitle="Check back later as employers post new roles, or use the refresh control above."
        />
      </View>
    );
  }

  return (
    <View style={[styles.root, { paddingTop: insets.top }]}>
      <View style={styles.header}>
        <View>
          <Text style={styles.kicker}>Discover</Text>
          <Text style={styles.title}>Find your next job</Text>
        </View>
        <View style={styles.headerActions}>
          <DiscoveryHeaderRefreshButton
            refreshing={discoveryRefreshing}
            onPress={() => void userRefreshDiscovery()}
          />
          <Pressable style={styles.bell} onPress={() => router.push('/notifications')}>
            <Bell size={18} color={BananiSwipeHire.foreground} />
            <View style={styles.bellDot} />
          </Pressable>
        </View>
      </View>
      <View style={styles.deck}>
        <SwipeCard
          statusInfo="Hiring Now"
          title={job.title}
          subtitle={`${job.role} • ${job.distanceLabel}`}
          location={job.location}
          pay={job.pay}
          tags={tags}
          imageUri={resolveMediaUri(job.imageUrl, 'swipeJob')}
          animationKey={job.id}
          onInfoPress={() => setShowDetails(true)}
          onPass={async () => {
            await recordJobSwipe(job.id, 'pass');
          }}
          onLike={async () => {
            const result = await recordJobSwipe(job.id, 'like');
            if (result.unlocked && result.conversationId) {
              setMatchChatId(result.conversationId);
            }
          }}
          onRewind={() => setIndex((i) => Math.max(0, i - 1))}
        />
        <DetailOverlay
          visible={showDetails}
          onClose={() => setShowDetails(false)}
          accent="gold"
          badge="Details"
          title={job.title}
          galleryTitle="Job Media Gallery"
          requirementsTitle="Requirements & Shift:"
          requirements={[job.description, job.schedule].filter(Boolean)}
          galleryUris={buildGalleryUris([job.imageUrl], 'swipeJob')}
        />
      </View>
      <MatchCelebrationModal
        visible={matchChatId != null}
        onClose={() => setMatchChatId(null)}
        onOpenChat={
          matchChatId
            ? () => {
                const id = matchChatId;
                setMatchChatId(null);
                router.push(`/chat/${id}`);
              }
            : undefined
        }
      />
    </View>
  );
}

const styles = StyleSheet.create({
  root: { flex: 1, backgroundColor: BananiSwipeHire.background },
  header: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    paddingHorizontal: 20,
    paddingVertical: 14,
    borderBottomWidth: 1,
    borderBottomColor: 'rgba(33, 38, 45, 0.8)',
  },
  headerActions: { flexDirection: 'row', alignItems: 'center', gap: 8 },
  kicker: {
    fontSize: 10,
    fontWeight: '700',
    color: BananiSwipeHire.gold,
    textTransform: 'uppercase',
    letterSpacing: 2,
  },
  title: { fontSize: 20, fontWeight: '800', color: BananiSwipeHire.foreground },
  bell: {
    width: 40,
    height: 40,
    borderRadius: 20,
    backgroundColor: BananiSwipeHire.card,
    borderWidth: 1,
    borderColor: 'rgba(33, 38, 45, 0.8)',
    alignItems: 'center',
    justifyContent: 'center',
  },
  bellDot: {
    position: 'absolute',
    top: 10,
    right: 10,
    width: 8,
    height: 8,
    borderRadius: 4,
    backgroundColor: '#ef4444',
  },
  deck: { flex: 1, paddingHorizontal: 16, paddingVertical: 12, justifyContent: 'center' },
});
