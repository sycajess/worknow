import { useRouter } from 'expo-router';
import { useCallback, useEffect, useState } from 'react';
import { ActivityIndicator, Alert, Pressable, ScrollView, StyleSheet, Text, View } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { BananiButton } from '../../components/BananiButton';
import { BananiImage } from '../../components/BananiImage';
import { BananiInputField } from '../../components/BananiInputField';
import { useAuth } from '../../context/AuthContext';
import { useBackend } from '../../context/BackendContext';
import { resolveMediaUri } from '../../lib/mediaUri';
import { pickAndUploadJobImage, removeJobImageUrl } from '../../services/listingImageStorage';
import { BananiSwipeHire } from '../../theme/bananiSwipeHire';

type Props = {
  jobId: string | null;
};

export function JobPostingFormScreen({ jobId }: Props) {
  const insets = useSafeAreaInsets();
  const router = useRouter();
  const { user } = useAuth();
  const { loadJobForm, saveJobPosting } = useBackend();

  const [loading, setLoading] = useState(true);
  const [saving, setSaving] = useState(false);
  const [uploading, setUploading] = useState(false);
  const [id, setId] = useState('');
  const [title, setTitle] = useState('');
  const [role, setRole] = useState('');
  const [pay, setPay] = useState('');
  const [schedule, setSchedule] = useState('');
  const [location, setLocation] = useState('');
  const [description, setDescription] = useState('');
  const [requiredSkills, setRequiredSkills] = useState('');
  const [imageUrl, setImageUrl] = useState('');

  useEffect(() => {
    let cancelled = false;
    (async () => {
      setLoading(true);
      const form = await loadJobForm(jobId);
      if (cancelled) return;
      setId(form.id);
      setTitle(form.title);
      setRole(form.role);
      setPay(form.pay);
      setSchedule(form.schedule);
      setLocation(form.location);
      setDescription(form.description);
      setRequiredSkills(form.requiredSkills);
      setImageUrl(form.imageUrl ?? '');
      setLoading(false);
    })();
    return () => {
      cancelled = true;
    };
  }, [jobId, loadJobForm]);

  const onPickImage = useCallback(async () => {
    if (!user?.uid || !id) return;
    try {
      setUploading(true);
      const url = await pickAndUploadJobImage({
        employerUid: user.uid,
        jobId: id,
      });
      const prev = imageUrl;
      setImageUrl(url);
      if (prev && prev !== url) await removeJobImageUrl(prev);
    } catch (e) {
      if (String(e).includes('cancelled')) return;
      Alert.alert('Upload failed', 'Job photo upload failed. Please try again.');
    } finally {
      setUploading(false);
    }
  }, [user?.uid, id, imageUrl]);

  const onSave = async () => {
    if (!title.trim() || !role.trim() || !pay.trim() || !schedule.trim() || !location.trim()) {
      Alert.alert('Missing fields', 'Title, role, pay, schedule, and location are required.');
      return;
    }
    setSaving(true);
    try {
      await saveJobPosting({
        id,
        title,
        role,
        pay,
        schedule,
        location,
        description,
        requiredSkills,
        sector: null,
        imageUrl: imageUrl.trim() || null,
      });
      router.back();
    } catch {
      Alert.alert('Save failed', 'Could not save job posting. Try again.');
    } finally {
      setSaving(false);
    }
  };

  if (loading) {
    return (
      <View style={[styles.center, { paddingTop: insets.top }]}>
        <ActivityIndicator color={BananiSwipeHire.green} />
      </View>
    );
  }

  return (
    <View style={[styles.root, { paddingTop: insets.top }]}>
      <View style={styles.topBar}>
        <Pressable onPress={() => router.back()}>
          <Text style={styles.close}>Close</Text>
        </Pressable>
        <Text style={styles.topTitle}>{jobId ? 'Edit job' : 'Create job'}</Text>
        <View style={{ width: 48 }} />
      </View>
      <ScrollView contentContainerStyle={[styles.scroll, { paddingBottom: insets.bottom + 32 }]}>
        <Pressable style={styles.imageBox} onPress={onPickImage} disabled={uploading}>
          <BananiImage uri={resolveMediaUri(imageUrl, 'swipeJob')} style={StyleSheet.absoluteFill} />
          {uploading ? (
            <View style={styles.uploadOverlay}>
              <ActivityIndicator color="#fff" />
            </View>
          ) : (
            <Text style={styles.imageHint}>Tap to add job photo</Text>
          )}
        </Pressable>
        <Text style={styles.section}>Job details</Text>
        <BananiInputField label="Job title" value={title} onChangeText={setTitle} />
        <BananiInputField label="Role" value={role} onChangeText={setRole} />
        <BananiInputField label="Pay" value={pay} onChangeText={setPay} placeholder="e.g. $24/hr" />
        <BananiInputField label="Schedule" value={schedule} onChangeText={setSchedule} />
        <BananiInputField label="Location" value={location} onChangeText={setLocation} />
        <BananiInputField
          label="Description"
          value={description}
          onChangeText={setDescription}
          multiline
        />
        <BananiInputField
          label="Required skills"
          value={requiredSkills}
          onChangeText={setRequiredSkills}
          placeholder="Comma-separated"
        />
        <BananiButton label={saving ? 'Saving…' : 'Save job'} onPress={onSave} />
      </ScrollView>
    </View>
  );
}

const styles = StyleSheet.create({
  root: { flex: 1, backgroundColor: BananiSwipeHire.background },
  center: { flex: 1, alignItems: 'center', justifyContent: 'center', backgroundColor: BananiSwipeHire.background },
  topBar: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    paddingHorizontal: 16,
    paddingVertical: 12,
    borderBottomWidth: 1,
    borderBottomColor: BananiSwipeHire.border,
  },
  close: { color: BananiSwipeHire.mutedForeground, fontSize: 14, fontWeight: '600' },
  topTitle: { fontSize: 16, fontWeight: '800', color: BananiSwipeHire.foreground },
  scroll: { padding: 20, gap: 12 },
  imageBox: {
    height: 180,
    borderRadius: 16,
    overflow: 'hidden',
    backgroundColor: BananiSwipeHire.card,
    borderWidth: 1,
    borderColor: BananiSwipeHire.border,
    alignItems: 'center',
    justifyContent: 'center',
  },
  imageHint: {
    position: 'absolute',
    bottom: 12,
    fontSize: 12,
    fontWeight: '700',
    color: '#fff',
    backgroundColor: 'rgba(0,0,0,0.5)',
    paddingHorizontal: 10,
    paddingVertical: 4,
    borderRadius: 8,
  },
  uploadOverlay: {
    ...StyleSheet.absoluteFill,
    backgroundColor: 'rgba(0,0,0,0.45)',
    alignItems: 'center',
    justifyContent: 'center',
  },
  section: {
    fontSize: 14,
    fontWeight: '800',
    color: BananiSwipeHire.foreground,
    marginTop: 8,
  },
});
