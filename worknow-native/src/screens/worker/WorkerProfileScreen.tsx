import { useRouter } from 'expo-router';
import { type ReactNode, useState } from 'react';
import { Calendar, ChevronRight, Edit, FileText, LogOut, MapPin, Play, Settings, Sparkles, Star } from 'lucide-react-native';
import { ActivityIndicator, Alert, Pressable, ScrollView, StyleSheet, Switch, Text, View } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { BananiImage } from '../../components/BananiImage';
import { useAuth } from '../../context/AuthContext';
import { useHospitalitySkills } from '../../context/HospitalitySkillsContext';
import { displaySkillLabel, emojiForSkillLabel } from '../../domain/hospitalitySkill';
import { useBackend } from '../../context/BackendContext';
import { isReadyNowActive, formatReadyNowRemaining } from '../../domain/readyNowPolicy';
import { isReadyNowEligible } from '../../data/workerReadyNow';
import { PLACEHOLDER_IMAGES } from '../../lib/placeholders';
import {
  buildShowcasePhotoCells,
  MAX_SHOWCASE_PHOTOS,
  placeholderUriForCell,
} from '../../lib/workerProfileShowcase';
import { BananiSwipeHire } from '../../theme/bananiSwipeHire';

/** Banani `WorkerProfile.jsx` (key sections) */
const MAX_SHOWCASE_VIDEOS = 3;

export function WorkerProfileScreen() {
  const insets = useSafeAreaInsets();
  const router = useRouter();
  const { signOut } = useAuth();
  const {
    workerProfile,
    uploadWorkerPhoto,
    uploadWorkerShowcasePhoto,
    uploadWorkerVideo,
    uploadWorkerResume,
    setReadyNow,
  } = useBackend();
  const catalog = useHospitalitySkills();
  const [uploading, setUploading] = useState(false);

  const skillLabels =
    workerProfile?.skills?.length ?
      workerProfile.skills.map((label) => {
        const hit = catalog.find((s) => s.label === label);
        return hit ? displaySkillLabel(hit) : `${emojiForSkillLabel(label)} ${label}`;
      })
    : catalog.slice(0, 5).map(displaySkillLabel);

  const displayName =
    [workerProfile?.firstName, workerProfile?.lastName].filter(Boolean).join(' ') || 'Your profile';
  const photoUri = workerProfile?.photoUrl ?? PLACEHOLDER_IMAGES.profileHero;
  const resumeName = workerProfile?.documents?.[0]?.name;
  const readyActive =
    workerProfile != null &&
    isReadyNowActive({
      isReadyNow: workerProfile.isReadyNow,
      activatedAt: workerProfile.activatedAt ?? null,
    });
  const readyEligible = workerProfile != null && isReadyNowEligible(workerProfile);
  const readySub = readyActive && workerProfile?.activatedAt
    ? `Boost active — ${formatReadyNowRemaining(workerProfile.activatedAt)}`
    : 'Boost your profile for 48 hours — employers see you as available now.';

  const showcaseCells = buildShowcasePhotoCells(workerProfile);
  const showcaseCount = workerProfile?.showcasePhotoUrls?.length ?? 0;
  const showcaseVideos = workerProfile?.showcaseVideoUrls?.length
    ? workerProfile.showcaseVideoUrls
    : (workerProfile?.videoUrl?.trim() ? [workerProfile.videoUrl.trim()] : []);
  const hasVideo = showcaseVideos.length > 0;

  const runUpload = async (
    kind: 'photo' | 'video' | 'resume' | 'showcase',
    slotIndex = 0,
  ) => {
    setUploading(true);
    try {
      if (kind === 'photo') await uploadWorkerPhoto();
      else if (kind === 'showcase') await uploadWorkerShowcasePhoto();
      else if (kind === 'video') await uploadWorkerVideo(slotIndex);
      else await uploadWorkerResume();
    } catch {
      Alert.alert('Upload failed', 'Please try again.');
    } finally {
      setUploading(false);
    }
  };

  return (
    <View style={[styles.root, { paddingTop: insets.top }]}>
      <View style={styles.header}>
        <Text style={styles.headerTitle}>My Profile 👤</Text>
        <Pressable style={styles.editBtn} onPress={() => router.push('/worker/profile-edit')}>
          <Edit size={12} color={BananiSwipeHire.gold} />
          <Text style={styles.editText}>Edit Profile</Text>
        </Pressable>
      </View>
      <ScrollView contentContainerStyle={{ paddingBottom: insets.bottom + 120 }}>
        <View style={styles.hero}>
          <Pressable style={styles.photo} onPress={() => runUpload('photo')} disabled={uploading}>
            <BananiImage uri={photoUri} style={StyleSheet.absoluteFill} />
            {uploading ? (
              <View style={styles.uploadOverlay}>
                <ActivityIndicator color="#fff" />
              </View>
            ) : null}
            {readyActive ? (
              <View style={styles.liveBadge}>
                <View style={styles.liveDot} />
                <Text style={styles.liveText}>LIVE NOW 🚀</Text>
              </View>
            ) : null}
          </Pressable>
          <Text style={styles.name}>{displayName}</Text>
          {workerProfile?.roleInterests?.[0]?.trim() ? (
            <Text style={styles.role}>{workerProfile.roleInterests[0].trim()}</Text>
          ) : null}
          <View style={styles.locRow}>
            <MapPin size={12} color={BananiSwipeHire.mutedForeground} />
            <Text style={styles.loc}>{workerProfile?.location ?? 'Set your location'}</Text>
          </View>
        </View>
        <View style={styles.showcase}>
          <Text style={styles.showcaseTitle}>My Hospitality Showcase 📸✨</Text>
          <Text style={styles.showcaseSub}>Visual evidence of my high-quality barista & cashier experience.</Text>
          <Text style={styles.gridLabel}>
            Photos ({showcaseCount}/{MAX_SHOWCASE_PHOTOS})
          </Text>
          <View style={styles.photoGrid}>
            {showcaseCells.map((cell, index) => (
              <Pressable
                key={`${cell.label}-${index}`}
                style={styles.gridCell}
                onPress={() => {
                  if (cell.isPlaceholder && showcaseCount < MAX_SHOWCASE_PHOTOS) {
                    void runUpload('showcase');
                  }
                }}
                disabled={uploading}
              >
                <BananiImage
                  uri={cell.uri ?? placeholderUriForCell(index)}
                  style={StyleSheet.absoluteFill}
                />
                <Text style={styles.gridCaption}>
                  {cell.isPlaceholder ? '+ Add photo' : cell.label}
                </Text>
              </Pressable>
            ))}
          </View>
          <View style={styles.videoHead}>
            <Text style={styles.gridLabel}>Video showcase ({showcaseVideos.length}/{MAX_SHOWCASE_VIDEOS})</Text>
            <Pressable onPress={() => runUpload('video', Math.min(showcaseVideos.length, MAX_SHOWCASE_VIDEOS - 1))} disabled={uploading}>
              <Text style={styles.videoAdd}>{hasVideo ? '+ Upload/replace video' : '+ Upload video'} 🎥</Text>
            </Pressable>
          </View>
          <View style={styles.videoGrid}>
            {Array.from({ length: MAX_SHOWCASE_VIDEOS }).map((_, index) => {
              const uri = showcaseVideos[index];
              const filled = Boolean(uri?.trim());
              return (
                <Pressable
                  key={`video-${index}`}
                  style={styles.videoCell}
                  onPress={() => runUpload('video', index)}
                  disabled={uploading}
                >
                  {filled ? (
                    <>
                      <BananiImage uri={uri!} style={StyleSheet.absoluteFill} />
                      <View style={styles.playBtn}>
                        <Play size={12} color="#000" fill="#000" />
                      </View>
                      <Text style={styles.videoDuration}>Video {index + 1}</Text>
                    </>
                  ) : (
                    <>
                      <View style={styles.videoPlaceholder}>
                        <Play size={20} color={BananiSwipeHire.mutedForeground} />
                      </View>
                      <Text style={styles.gridCaption}>+ Add video</Text>
                    </>
                  )}
                </Pressable>
              );
            })}
          </View>
        </View>
        <View style={styles.section}>
          <View style={styles.readyBox}>
            <View style={styles.readyText}>
              <Text style={styles.readyTitle}>Ready to Work Now ⚡</Text>
              <Text style={styles.readySub}>{readySub}</Text>
            </View>
            <Switch
              value={readyActive}
              onValueChange={async (v) => {
                try {
                  await setReadyNow(v);
                } catch {
                  Alert.alert(
                    'Not ready',
                    'Add your name, location, and availability before enabling Ready to Work Now.',
                  );
                }
              }}
              disabled={!readyActive && !readyEligible}
              trackColor={{ true: BananiSwipeHire.gold }}
              thumbColor={BananiSwipeHire.gold}
            />
          </View>
          <ProfileSection icon={Sparkles} title="Skills & Certs" action="Manage">
            <View style={styles.chips}>
              {skillLabels.map((s) => (
                <Text key={s} style={styles.chip}>{s}</Text>
              ))}
            </View>
          </ProfileSection>
          <ProfileSection icon={Calendar} title="Availability" action="Set">
            <Text style={styles.avail}>🗓️ Mon - Fri • ⏰ 07:00 AM - 05:00 PM</Text>
          </ProfileSection>
          <ProfileSection icon={FileText} title="Resume / CV" action="Update">
            <Pressable onPress={() => runUpload('resume')} disabled={uploading}>
              <Text style={styles.avail}>{resumeName ?? 'Upload resume (PDF)'}</Text>
            </Pressable>
          </ProfileSection>
          <RowSection icon={Star} title="Ratings & Reviews" detail="5.0 ★ (4 hospitality reviews)" />
          <RowSection icon={Settings} title="Settings & Preferences ⚙️" />
          <Pressable
            style={styles.signOut}
            onPress={async () => {
              await signOut();
              router.replace('/landing');
            }}
          >
            <LogOut size={16} color="#f87171" />
            <Text style={styles.signOutText}>Sign Out</Text>
          </Pressable>
        </View>
      </ScrollView>
    </View>
  );
}

function ProfileSection({
  icon: Icon,
  title,
  action,
  children,
}: {
  icon: typeof Sparkles;
  title: string;
  action: string;
  children: ReactNode;
}) {
  return (
    <View style={styles.card}>
      <View style={styles.cardHead}>
        <View style={styles.cardHeadLeft}>
          <Icon size={16} color={BananiSwipeHire.gold} />
          <Text style={styles.cardTitle}>{title}</Text>
        </View>
        <Text style={styles.cardAction}>{action}</Text>
      </View>
      {children}
    </View>
  );
}

function RowSection({
  icon: Icon,
  title,
  detail,
}: {
  icon: typeof Star;
  title: string;
  detail?: string;
}) {
  return (
    <View style={styles.rowCard}>
      <View style={styles.rowLeft}>
        <Icon size={16} color={BananiSwipeHire.gold} />
        <View>
          <Text style={styles.cardTitle}>{title}</Text>
          {detail ? <Text style={styles.rowDetail}>{detail}</Text> : null}
        </View>
      </View>
      <ChevronRight size={16} color={BananiSwipeHire.mutedForeground} />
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
    paddingVertical: 16,
    borderBottomWidth: 1,
    borderBottomColor: 'rgba(33, 38, 45, 0.8)',
    backgroundColor: BananiSwipeHire.cardDark,
  },
  headerTitle: { fontSize: 20, fontWeight: '800', color: BananiSwipeHire.foreground },
  editBtn: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 4,
    backgroundColor: 'rgba(245, 197, 24, 0.1)',
    borderWidth: 1,
    borderColor: 'rgba(245, 197, 24, 0.3)',
    paddingHorizontal: 12,
    paddingVertical: 6,
    borderRadius: 999,
  },
  editText: { fontSize: 12, fontWeight: '700', color: BananiSwipeHire.gold },
  hero: { alignItems: 'center', padding: 20 },
  uploadOverlay: {
    ...StyleSheet.absoluteFill,
    backgroundColor: 'rgba(0,0,0,0.45)',
    alignItems: 'center',
    justifyContent: 'center',
    borderRadius: 24,
  },
  photo: {
    width: 280,
    maxWidth: '100%',
    aspectRatio: 1,
    borderRadius: 24,
    backgroundColor: BananiSwipeHire.card,
    borderWidth: 2,
    borderColor: BananiSwipeHire.gold,
    overflow: 'hidden',
  },
  liveBadge: {
    position: 'absolute',
    top: 16,
    right: 16,
    flexDirection: 'row',
    alignItems: 'center',
    gap: 4,
    backgroundColor: BananiSwipeHire.gold,
    paddingHorizontal: 10,
    paddingVertical: 4,
    borderRadius: 999,
  },
  liveDot: { width: 8, height: 8, borderRadius: 4, backgroundColor: BananiSwipeHire.green },
  liveText: { fontSize: 12, fontWeight: '800', color: BananiSwipeHire.goldForeground },
  name: { fontSize: 24, fontWeight: '900', color: '#fff', marginTop: 16 },
  role: {
    fontSize: 14,
    fontWeight: '700',
    color: BananiSwipeHire.gold,
    textTransform: 'uppercase',
    letterSpacing: 1,
    marginTop: 4,
  },
  locRow: { flexDirection: 'row', alignItems: 'center', gap: 4, marginTop: 4 },
  loc: { fontSize: 12, color: BananiSwipeHire.mutedForeground },
  showcase: {
    padding: 20,
    backgroundColor: 'rgba(22, 27, 34, 0.6)',
    borderTopWidth: 1,
    borderBottomWidth: 1,
    borderColor: 'rgba(33, 38, 45, 0.5)',
    gap: 8,
  },
  showcaseTitle: { fontSize: 14, fontWeight: '800', color: '#fff' },
  showcaseSub: { fontSize: 12, color: BananiSwipeHire.mutedForeground },
  gridLabel: { fontSize: 10, fontWeight: '700', color: BananiSwipeHire.mutedForeground, textTransform: 'uppercase', marginTop: 8 },
  photoGrid: { flexDirection: 'row', flexWrap: 'wrap', gap: 8 },
  gridCell: {
    width: '31%',
    aspectRatio: 1,
    borderRadius: 12,
    backgroundColor: BananiSwipeHire.card,
    borderWidth: 1,
    borderColor: 'rgba(33, 38, 45, 0.4)',
    justifyContent: 'flex-end',
    overflow: 'hidden',
  },
  gridCaption: {
    fontSize: 9,
    fontWeight: '700',
    color: '#fff',
    textAlign: 'center',
    backgroundColor: 'rgba(0,0,0,0.75)',
    paddingVertical: 4,
  },
  videoHead: { flexDirection: 'row', justifyContent: 'space-between', alignItems: 'center', marginTop: 12 },
  videoAdd: { fontSize: 10, fontWeight: '700', color: BananiSwipeHire.gold },
  videoGrid: { flexDirection: 'row', flexWrap: 'wrap', gap: 8 },
  videoCell: {
    width: '31%',
    aspectRatio: 1,
    borderRadius: 12,
    backgroundColor: BananiSwipeHire.card,
    borderWidth: 1,
    borderColor: 'rgba(33, 38, 45, 0.4)',
    alignItems: 'center',
    justifyContent: 'center',
    overflow: 'hidden',
  },
  videoPlaceholder: {
    flex: 1,
    alignItems: 'center',
    justifyContent: 'center',
    width: '100%',
  },
  playBtn: {
    width: 28,
    height: 28,
    borderRadius: 14,
    backgroundColor: 'rgba(255,255,255,0.9)',
    alignItems: 'center',
    justifyContent: 'center',
  },
  videoDuration: {
    position: 'absolute',
    bottom: 4,
    right: 6,
    fontSize: 8,
    fontWeight: '700',
    color: '#fff',
    backgroundColor: 'rgba(0,0,0,0.75)',
    paddingHorizontal: 4,
    borderRadius: 2,
    fontFamily: 'monospace',
  },
  section: { padding: 20, gap: 16 },
  readyBox: {
    flexDirection: 'row',
    gap: 12,
    backgroundColor: 'rgba(245, 197, 24, 0.1)',
    borderWidth: 1,
    borderColor: 'rgba(245, 197, 24, 0.3)',
    borderRadius: 16,
    padding: 16,
    alignItems: 'center',
  },
  readyText: { flex: 1 },
  readyTitle: { fontSize: 12, fontWeight: '800', color: BananiSwipeHire.gold, textTransform: 'uppercase' },
  readySub: { fontSize: 12, color: 'rgba(240, 243, 246, 0.9)', marginTop: 4, lineHeight: 18 },
  card: {
    backgroundColor: BananiSwipeHire.card,
    borderWidth: 1,
    borderColor: 'rgba(33, 38, 45, 0.6)',
    borderRadius: 16,
    padding: 16,
    gap: 12,
  },
  cardHead: { flexDirection: 'row', justifyContent: 'space-between', alignItems: 'center' },
  cardHeadLeft: { flexDirection: 'row', alignItems: 'center', gap: 8 },
  cardTitle: { fontSize: 12, fontWeight: '700', color: BananiSwipeHire.mutedForeground, textTransform: 'uppercase' },
  cardAction: { fontSize: 11, fontWeight: '700', color: BananiSwipeHire.gold },
  chips: { flexDirection: 'row', flexWrap: 'wrap', gap: 6 },
  chip: {
    fontSize: 12,
    color: 'rgba(240, 243, 246, 0.9)',
    backgroundColor: BananiSwipeHire.background,
    borderWidth: 1,
    borderColor: 'rgba(33, 38, 45, 0.4)',
    paddingHorizontal: 10,
    paddingVertical: 4,
    borderRadius: 999,
  },
  avail: { fontSize: 12, color: 'rgba(240, 243, 246, 0.9)', backgroundColor: 'rgba(13, 17, 23, 0.5)', padding: 12, borderRadius: 12 },
  signOut: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'center',
    gap: 8,
    marginTop: 8,
    paddingVertical: 14,
    borderRadius: 12,
    borderWidth: 1,
    borderColor: 'rgba(248, 113, 113, 0.35)',
    backgroundColor: 'rgba(248, 113, 113, 0.08)',
  },
  signOutText: { fontSize: 14, fontWeight: '700', color: '#f87171' },
  rowCard: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    backgroundColor: BananiSwipeHire.card,
    borderWidth: 1,
    borderColor: 'rgba(33, 38, 45, 0.6)',
    borderRadius: 16,
    padding: 16,
  },
  rowLeft: { flexDirection: 'row', alignItems: 'center', gap: 8 },
  rowDetail: { fontSize: 12, color: 'rgba(240, 243, 246, 0.9)', marginTop: 2 },
});
