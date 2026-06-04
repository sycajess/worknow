import { useRouter } from 'expo-router';
import { type ReactNode, useState } from 'react';
import {
  Briefcase,
  ChevronRight,
  Edit,
  FileText,
  Info,
  LogOut,
  Mail,
  MapPin,
  Phone,
  Play,
  Settings,
  Star,
} from 'lucide-react-native';
import { ActivityIndicator, Alert, Pressable, ScrollView, StyleSheet, Text, View } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { BananiImage } from '../../components/BananiImage';
import { useAuth } from '../../context/AuthContext';
import { useBackend } from '../../context/BackendContext';
import { MAX_SHOWCASE_PHOTOS, placeholderUriForCell } from '../../lib/workerProfileShowcase';
import { PLACEHOLDER_IMAGES } from '../../lib/placeholders';
import { BananiSwipeHire } from '../../theme/bananiSwipeHire';

const MAX_SHOWCASE_VIDEOS = 3;

export function EmployerCompanyScreen() {
  const insets = useSafeAreaInsets();
  const router = useRouter();
  const { signOut } = useAuth();
  const {
    employerProfile,
    employerJobs,
    uploadEmployerLogo,
    uploadEmployerShowcasePhoto,
    uploadEmployerShowcaseVideo,
    uploadEmployerDocument,
  } = useBackend();
  const [uploading, setUploading] = useState(false);

  const companyName = employerProfile?.companyName?.trim() || 'Your company';
  const location = employerProfile?.location?.trim() || 'Add your location';
  const description =
    employerProfile?.description?.trim() ||
    'Add a company description so candidates know your culture and venue.';
  const logoUri = employerProfile?.logoUrl ?? PLACEHOLDER_IMAGES.company;
  const docCount = employerProfile?.documents?.length ?? 0;
  const docDetail =
    docCount === 0 ? 'No documents yet' : `${docCount} document${docCount === 1 ? '' : 's'} on file`;

  const showcasePhotos = employerProfile?.showcasePhotoUrls ?? [];
  const showcaseVideos = employerProfile?.showcaseVideoUrls ?? [];
  const filledPhotos = showcasePhotos.filter((u) => u.trim()).length;

  const runUpload = async (kind: 'logo' | 'photo' | 'video', slotIndex = 0) => {
    setUploading(true);
    try {
      if (kind === 'logo') await uploadEmployerLogo();
      else if (kind === 'photo') await uploadEmployerShowcasePhoto(slotIndex);
      else await uploadEmployerShowcaseVideo(slotIndex);
    } catch {
      Alert.alert('Upload failed', 'Please try again.');
    } finally {
      setUploading(false);
    }
  };

  return (
    <View style={[styles.root, { paddingTop: insets.top }]}>
      <View style={styles.header}>
        <Text style={styles.headerTitle}>Company Profile 🏢</Text>
        <Pressable style={styles.editBtn} onPress={() => router.push('/employer/profile-edit')}>
          <Edit size={12} color={BananiSwipeHire.green} />
          <Text style={styles.editText}>Edit Profile</Text>
        </Pressable>
      </View>
      <ScrollView contentContainerStyle={{ paddingBottom: insets.bottom + 120 }}>
        <View style={styles.hero}>
          <Pressable style={styles.logo} onPress={() => void runUpload('logo')} disabled={uploading}>
            <BananiImage uri={logoUri} style={StyleSheet.absoluteFill} />
            {uploading ? (
              <View style={styles.uploadOverlay}>
                <ActivityIndicator color="#fff" />
              </View>
            ) : null}
          </Pressable>
          <Text style={styles.name}>{companyName}</Text>
          <View style={styles.locRow}>
            <MapPin size={12} color={BananiSwipeHire.mutedForeground} />
            <Text style={styles.loc}>{location}</Text>
          </View>
        </View>

        <View style={styles.showcase}>
          <Text style={styles.showcaseTitle}>Our Workspace Gallery 📸✨</Text>
          <Text style={styles.showcaseSub}>
            Show your venue, kitchen, and work environment.
          </Text>
          <Text style={styles.gridLabel}>
            Photos ({filledPhotos}/{MAX_SHOWCASE_PHOTOS})
          </Text>
          <View style={styles.photoGrid}>
            {Array.from({ length: MAX_SHOWCASE_PHOTOS }).map((_, index) => {
              const uri = showcasePhotos[index]?.trim();
              const filled = Boolean(uri);
              return (
                <Pressable
                  key={`photo-${index}`}
                  style={styles.gridCell}
                  onPress={() => void runUpload('photo', index)}
                  disabled={uploading}
                >
                  <BananiImage
                    uri={filled ? uri! : placeholderUriForCell(index)}
                    style={StyleSheet.absoluteFill}
                  />
                  <Text style={styles.gridCaption}>
                    {filled ? `Photo ${index + 1}` : '+ Add photo'}
                  </Text>
                </Pressable>
              );
            })}
          </View>
          <View style={styles.videoHead}>
            <Text style={styles.gridLabel}>
              Video ({showcaseVideos.filter((u) => u.trim()).length}/{MAX_SHOWCASE_VIDEOS})
            </Text>
            <Pressable
              onPress={() =>
                void runUpload(
                  'video',
                  Math.min(showcaseVideos.length, MAX_SHOWCASE_VIDEOS - 1),
                )
              }
              disabled={uploading}
            >
              <Text style={styles.videoAdd}>+ Add video 🎥</Text>
            </Pressable>
          </View>
          <View style={styles.videoGrid}>
            {Array.from({ length: MAX_SHOWCASE_VIDEOS }).map((_, index) => {
              const uri = showcaseVideos[index]?.trim();
              const filled = Boolean(uri);
              return (
                <Pressable
                  key={`video-${index}`}
                  style={styles.videoCell}
                  onPress={() => void runUpload('video', index)}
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
          <Card title="Company Info" icon={Info} action="Contact">
            <Text style={styles.bodyText}>{description}</Text>
            {employerProfile?.contactEmail ? (
              <View style={styles.contact}>
                <Mail size={12} color={BananiSwipeHire.green} />
                <Text style={styles.contactText}>{employerProfile.contactEmail}</Text>
              </View>
            ) : null}
            {employerProfile?.contactPhone ? (
              <View style={styles.contact}>
                <Phone size={12} color={BananiSwipeHire.green} />
                <Text style={styles.contactText}>{employerProfile.contactPhone}</Text>
              </View>
            ) : null}
            {employerProfile?.contactName ? (
              <Text style={styles.contactPerson}>Contact: {employerProfile.contactName}</Text>
            ) : null}
          </Card>
          <Card title="Business Location" icon={MapPin}>
            <Text style={styles.bodyText}>{location}</Text>
          </Card>
          <RowCard title="Ratings & Reviews" icon={Star} detail="No reviews yet" />
          <RowCard title="Active Jobs" icon={Briefcase} detail={`${employerJobs.filter((j) => j.status === 'active').length} active`} />
          <Pressable
            onPress={() => {
              void (async () => {
                setUploading(true);
                try {
                  await uploadEmployerDocument();
                } catch {
                  Alert.alert('Upload failed', 'Please try again.');
                } finally {
                  setUploading(false);
                }
              })();
            }}
            disabled={uploading}
          >
            <RowCard title="Company Documents" icon={FileText} detail={docDetail} />
          </Pressable>
          <RowCard title="Settings & Preferences" icon={Settings} />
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

function Card({
  title,
  icon: Icon,
  action,
  children,
}: {
  title: string;
  icon: typeof Info;
  action?: string;
  children: ReactNode;
}) {
  return (
    <View style={styles.card}>
      <View style={styles.cardHead}>
        <View style={styles.cardHeadLeft}>
          <Icon size={16} color={BananiSwipeHire.green} />
          <Text style={styles.cardTitle}>{title}</Text>
        </View>
        {action ? <Text style={styles.cardAction}>{action}</Text> : null}
      </View>
      {children}
    </View>
  );
}

function RowCard({
  title,
  icon: Icon,
  detail,
}: {
  title: string;
  icon: typeof Star;
  detail?: string;
}) {
  return (
    <View style={styles.rowCard}>
      <View style={styles.rowLeft}>
        <Icon size={16} color={BananiSwipeHire.green} />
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
    backgroundColor: 'rgba(16, 185, 129, 0.1)',
    borderWidth: 1,
    borderColor: 'rgba(16, 185, 129, 0.3)',
    paddingHorizontal: 12,
    paddingVertical: 6,
    borderRadius: 999,
  },
  editText: { fontSize: 12, fontWeight: '700', color: BananiSwipeHire.green },
  hero: { alignItems: 'center', padding: 20 },
  logo: {
    width: 280,
    maxWidth: '100%',
    aspectRatio: 1,
    borderRadius: 24,
    backgroundColor: BananiSwipeHire.card,
    borderWidth: 2,
    borderColor: BananiSwipeHire.green,
    overflow: 'hidden',
  },
  uploadOverlay: {
    ...StyleSheet.absoluteFill,
    backgroundColor: 'rgba(0,0,0,0.45)',
    alignItems: 'center',
    justifyContent: 'center',
  },
  name: { fontSize: 24, fontWeight: '900', color: '#fff', marginTop: 16 },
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
  gridLabel: {
    fontSize: 10,
    fontWeight: '700',
    color: BananiSwipeHire.mutedForeground,
    textTransform: 'uppercase',
    marginTop: 8,
  },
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
  videoHead: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    marginTop: 8,
  },
  videoAdd: { fontSize: 10, fontWeight: '700', color: BananiSwipeHire.green },
  videoGrid: { flexDirection: 'row', gap: 8 },
  videoCell: {
    flex: 1,
    aspectRatio: 1,
    borderRadius: 12,
    backgroundColor: BananiSwipeHire.card,
    borderWidth: 1,
    borderColor: 'rgba(33, 38, 45, 0.4)',
    justifyContent: 'center',
    alignItems: 'center',
    overflow: 'hidden',
  },
  videoPlaceholder: {
    ...StyleSheet.absoluteFill,
    alignItems: 'center',
    justifyContent: 'center',
    backgroundColor: BananiSwipeHire.card,
  },
  playBtn: {
    width: 28,
    height: 28,
    borderRadius: 14,
    backgroundColor: '#fff',
    alignItems: 'center',
    justifyContent: 'center',
    zIndex: 1,
  },
  videoDuration: {
    position: 'absolute',
    bottom: 4,
    right: 6,
    fontSize: 8,
    color: '#fff',
    backgroundColor: 'rgba(0,0,0,0.75)',
    paddingHorizontal: 4,
    borderRadius: 4,
  },
  section: { padding: 20, gap: 16 },
  card: {
    backgroundColor: BananiSwipeHire.card,
    borderWidth: 1,
    borderColor: 'rgba(33, 38, 45, 0.6)',
    borderRadius: 16,
    padding: 16,
    gap: 10,
  },
  cardHead: { flexDirection: 'row', justifyContent: 'space-between' },
  cardHeadLeft: { flexDirection: 'row', alignItems: 'center', gap: 8 },
  cardTitle: {
    fontSize: 12,
    fontWeight: '700',
    color: BananiSwipeHire.mutedForeground,
    textTransform: 'uppercase',
  },
  cardAction: { fontSize: 11, fontWeight: '700', color: BananiSwipeHire.green },
  bodyText: { fontSize: 12, color: 'rgba(240, 243, 246, 0.9)', lineHeight: 18 },
  contact: { flexDirection: 'row', alignItems: 'center', gap: 6, marginTop: 4 },
  contactText: { fontSize: 11, color: BananiSwipeHire.mutedForeground },
  contactPerson: { fontSize: 11, color: BananiSwipeHire.mutedForeground, marginTop: 4 },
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
  rowDetail: { fontSize: 12, color: BananiSwipeHire.mutedForeground, marginTop: 2 },
  signOut: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'center',
    gap: 8,
    paddingVertical: 14,
    borderRadius: 12,
    borderWidth: 1,
    borderColor: 'rgba(248, 113, 113, 0.35)',
    backgroundColor: 'rgba(248, 113, 113, 0.08)',
  },
  signOutText: { fontSize: 14, fontWeight: '700', color: '#f87171' },
});
