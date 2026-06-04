import { useRouter } from 'expo-router';
import { useEffect, useState } from 'react';
import { Check, ChevronDown } from 'lucide-react-native';
import { Modal, Pressable, StyleSheet, Text, View } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { DetailOverlay } from '../../components/DetailOverlay';
import { DiscoveryCaughtUp } from '../../components/DiscoveryCaughtUp';
import { DiscoveryHeaderRefreshButton } from '../../components/DiscoveryHeaderRefreshButton';
import { MatchCelebrationModal } from '../../components/MatchCelebrationModal';
import { SwipeCard } from '../../components/SwipeCard';
import { WorkerReviewsSheet } from '../../components/WorkerReviewsSheet';
import { fetchRatingSummary, formatRatingLabel } from '../../data/ratings';
import { useBackend } from '../../context/BackendContext';
import { buildGalleryUris, resolveMediaUri } from '../../lib/mediaUri';
import { BananiSwipeHire } from '../../theme/bananiSwipeHire';

export function EmployerTalentScreen() {
  const insets = useSafeAreaInsets();
  const router = useRouter();
  const {
    talentFeed,
    employerJobs,
    recordTalentSwipe,
    userRefreshDiscovery,
    discoveryRefreshing,
  } = useBackend();
  const [index, setIndex] = useState(0);
  const [showDetails, setShowDetails] = useState(false);
  const [matchChatId, setMatchChatId] = useState<string | null>(null);
  const [reviewsOpen, setReviewsOpen] = useState(false);
  const [ratingLabel, setRatingLabel] = useState<string | null>(null);
  const [jobPickerOpen, setJobPickerOpen] = useState(false);

  const activeJobs = employerJobs.filter((j) => j.status === 'active');
  const [selectedJobId, setSelectedJobId] = useState<string | null>(null);
  const selectedJob =
    activeJobs.find((j) => j.id === selectedJobId) ?? activeJobs[0] ?? employerJobs[0];

  useEffect(() => {
    if (activeJobs.length === 0) return;
    if (!selectedJobId || !activeJobs.some((j) => j.id === selectedJobId)) {
      setSelectedJobId(activeJobs[0].id);
    }
  }, [activeJobs, selectedJobId]);

  useEffect(() => {
    if (index >= talentFeed.length && talentFeed.length > 0) {
      setIndex(talentFeed.length - 1);
    } else if (talentFeed.length === 0) {
      setIndex(0);
    }
  }, [talentFeed.length, index]);

  const candidate = talentFeed.length > 0 ? talentFeed[Math.min(index, talentFeed.length - 1)] : null;

  useEffect(() => {
    if (!candidate?.uid) return;
    void fetchRatingSummary(candidate.uid).then((s) => setRatingLabel(formatRatingLabel(s)));
  }, [candidate?.uid]);

  if (!selectedJob) {
    return (
      <View style={[styles.root, { paddingTop: insets.top, justifyContent: 'center', alignItems: 'center' }]}>
        <Text style={styles.title}>Post an active job to start discovering talent</Text>
      </View>
    );
  }

  if (!candidate) {
    return (
      <View style={[styles.root, { paddingTop: insets.top }]}>
        <View style={styles.header}>
          <View style={styles.headerTop}>
            <View>
              <Text style={styles.kicker}>Employer Portal</Text>
              <Text style={styles.title}>Discover Talent</Text>
            </View>
            <View style={styles.headerActions}>
              <DiscoveryHeaderRefreshButton
                refreshing={discoveryRefreshing}
                onPress={() => void userRefreshDiscovery()}
              />
              <Text style={styles.badge}>Hiring Live</Text>
            </View>
          </View>
        </View>
        <DiscoveryCaughtUp
          loading={discoveryRefreshing}
          title="You're up to date with everyone here"
          subtitle="Check back later as new workers join, or use the refresh control above."
        />
      </View>
    );
  }

  return (
    <View style={[styles.root, { paddingTop: insets.top }]}>
      <View style={styles.header}>
        <View style={styles.headerTop}>
          <View>
            <Text style={styles.kicker}>Employer Portal</Text>
            <Text style={styles.title}>Discover Talent</Text>
          </View>
          <View style={styles.headerActions}>
            <DiscoveryHeaderRefreshButton
              refreshing={discoveryRefreshing}
              onPress={() => void userRefreshDiscovery()}
            />
            <Text style={styles.badge}>Hiring Live</Text>
          </View>
        </View>
        {activeJobs.length > 1 ? (
          <Pressable style={styles.picker} onPress={() => setJobPickerOpen(true)}>
            <Text style={styles.pickerLabel}>
              Likes for <Text style={styles.pickerJob}>{selectedJob.title}</Text>
            </Text>
            <ChevronDown size={14} color={BananiSwipeHire.mutedForeground} />
          </Pressable>
        ) : null}
      </View>
      <Modal transparent animationType="fade" visible={jobPickerOpen} onRequestClose={() => setJobPickerOpen(false)}>
        <Pressable style={styles.modalBackdrop} onPress={() => setJobPickerOpen(false)}>
          <Pressable style={styles.modalSheet} onPress={(e) => e.stopPropagation()}>
            <Text style={styles.modalTitle}>Select job posting</Text>
            {(activeJobs.length > 0 ? activeJobs : employerJobs).map((job) => {
              const selected = job.id === selectedJob.id;
              return (
                <Pressable
                  key={job.id}
                  style={[styles.jobOption, selected && styles.jobOptionSelected]}
                  onPress={() => {
                    setSelectedJobId(job.id);
                    setJobPickerOpen(false);
                    setIndex(0);
                  }}
                >
                  <View style={styles.jobOptionText}>
                    <Text style={styles.jobOptionTitle}>{job.title}</Text>
                    <Text style={styles.jobOptionSub}>
                      {job.location} • {job.status}
                    </Text>
                  </View>
                  {selected ? <Check size={16} color={BananiSwipeHire.green} /> : null}
                </Pressable>
              );
            })}
          </Pressable>
        </Pressable>
      </Modal>
      <View style={styles.deck}>
        <SwipeCard
          isEmployerFlow
          statusInfo="Available Now"
          title={candidate.displayName}
          subtitle={candidate.subtitle}
          location={candidate.location}
          pay={candidate.pay}
          tags={candidate.tags}
          imageUri={resolveMediaUri(candidate.imageUri, 'swipeWorker')}
          animationKey={candidate.uid}
          ratingLabel={ratingLabel ?? candidate.ratingLabel}
          onInfoPress={() => setShowDetails(true)}
          onReviewsPress={() => setReviewsOpen(true)}
          onPass={async () => {
            await recordTalentSwipe(candidate.uid, selectedJob.id, 'pass');
          }}
          onLike={async () => {
            const result = await recordTalentSwipe(candidate.uid, selectedJob.id, 'like');
            if (result.unlocked && result.conversationId) {
              setMatchChatId(result.conversationId);
            }
          }}
        />
        <DetailOverlay
          visible={showDetails}
          onClose={() => setShowDetails(false)}
          accent="green"
          badge="Candidate Info"
          title={candidate.displayName}
          galleryTitle="Hospitality Media Gallery"
          requirementsTitle="Skills & Availability:"
          requirements={candidate.tags.map((t) => `• ${t}`)}
          galleryUris={buildGalleryUris(
            [candidate.imageUri, ...(candidate.galleryUris ?? [])],
            'swipeWorker',
          )}
        />
      </View>
      <WorkerReviewsSheet
        visible={reviewsOpen}
        workerUid={candidate.uid}
        workerName={candidate.displayName}
        onClose={() => setReviewsOpen(false)}
      />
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
    paddingHorizontal: 20,
    paddingVertical: 14,
    gap: 12,
    borderBottomWidth: 1,
    borderBottomColor: 'rgba(33, 38, 45, 0.8)',
    backgroundColor: BananiSwipeHire.cardDark,
  },
  headerTop: { flexDirection: 'row', justifyContent: 'space-between', alignItems: 'center' },
  headerActions: { flexDirection: 'row', alignItems: 'center', gap: 8 },
  kicker: {
    fontSize: 10,
    fontWeight: '700',
    color: BananiSwipeHire.green,
    textTransform: 'uppercase',
    letterSpacing: 2,
  },
  title: { fontSize: 20, fontWeight: '800', color: BananiSwipeHire.foreground },
  badge: {
    fontSize: 12,
    fontWeight: '700',
    color: BananiSwipeHire.green,
    backgroundColor: 'rgba(16, 185, 129, 0.1)',
    paddingHorizontal: 10,
    paddingVertical: 4,
    borderRadius: 999,
  },
  picker: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    backgroundColor: BananiSwipeHire.background,
    borderWidth: 1,
    borderColor: 'rgba(33, 38, 45, 0.8)',
    borderRadius: 12,
    paddingHorizontal: 12,
    paddingVertical: 10,
  },
  pickerLabel: { fontSize: 12, color: BananiSwipeHire.mutedForeground },
  pickerJob: {
    fontWeight: '700',
    color: BananiSwipeHire.foreground,
    backgroundColor: '#1D2430',
    paddingHorizontal: 8,
    paddingVertical: 2,
    borderRadius: 4,
    borderWidth: 1,
    borderColor: 'rgba(33, 38, 45, 0.6)',
  },
  deck: { flex: 1, paddingHorizontal: 16, paddingVertical: 12, justifyContent: 'center' },
  modalBackdrop: {
    flex: 1,
    backgroundColor: 'rgba(0,0,0,0.6)',
    justifyContent: 'flex-end',
  },
  modalSheet: {
    backgroundColor: BananiSwipeHire.cardDark,
    borderTopLeftRadius: 16,
    borderTopRightRadius: 16,
    padding: 20,
    gap: 8,
    maxHeight: '60%',
  },
  modalTitle: {
    fontSize: 14,
    fontWeight: '800',
    color: BananiSwipeHire.foreground,
    marginBottom: 8,
  },
  jobOption: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    padding: 12,
    borderRadius: 12,
    borderWidth: 1,
    borderColor: 'rgba(33, 38, 45, 0.8)',
    backgroundColor: BananiSwipeHire.background,
  },
  jobOptionSelected: {
    borderColor: 'rgba(16, 185, 129, 0.5)',
    backgroundColor: 'rgba(16, 185, 129, 0.08)',
  },
  jobOptionText: { flex: 1, marginRight: 8 },
  jobOptionTitle: { fontSize: 14, fontWeight: '700', color: BananiSwipeHire.foreground },
  jobOptionSub: { fontSize: 11, color: BananiSwipeHire.mutedForeground, marginTop: 2 },
});
