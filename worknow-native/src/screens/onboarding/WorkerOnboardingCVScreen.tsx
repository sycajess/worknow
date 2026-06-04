import { useRouter } from 'expo-router';
import { useState } from 'react';
import { FileText, RefreshCw } from 'lucide-react-native';
import { HospitalitySkillChips } from '../../components/HospitalitySkillChips';
import { LinearGradient } from 'expo-linear-gradient';
import { ActivityIndicator, Alert, Pressable, ScrollView, StyleSheet, Text, View } from 'react-native';
import { BananiButton } from '../../components/BananiButton';
import { BananiInputField } from '../../components/BananiInputField';
import { BananiProgressBar } from '../../components/BananiProgressBar';
import { MobileLayout } from '../../components/MobileLayout';
import { useAuth } from '../../context/AuthContext';
import { useBackend } from '../../context/BackendContext';
import { useHospitalitySkills } from '../../context/HospitalitySkillsContext';
import { useOnboardingDraft } from '../../context/OnboardingDraftContext';
import {
  applyCvAutofillToWorkerDraft,
  countParsedCvFields,
} from '../../lib/applyCvAutofillToWorkerDraft';
import { parseCvResumeAutofill } from '../../lib/cvResumeAutofillParser';
import {
  CV_RESUME_MAX_EXTRACT_BYTES,
  cvExtractUnsupportedMessage,
  extractCvResumePlainText,
} from '../../lib/cvResumeTextExtractor';
import { workerProfileFromOnboardingDraft } from '../../lib/finishWorkerOnboarding';
import { WORKER_AVAILABILITY_TYPES } from '../../lib/onboardingAvailability';
import { ONBOARDING_PROGRESS } from '../../lib/onboardingProgress';
import { pickResumeFile, uploadResumeBytes } from '../../services/workerProfileMediaStorage';
import { BananiOnboarding } from '../../theme/bananiOnboarding';

export function WorkerOnboardingCVScreen() {
  const router = useRouter();
  const { user, completeOnboarding } = useAuth();
  const { workerProfile, persistWorkerProfile } = useBackend();
  const hospitalitySkills = useHospitalitySkills();
  const { worker, setWorker, toggleWorkerSkill, toggleWorkerAvailability, persistWorkerDraft } =
    useOnboardingDraft();
  const [resumeName, setResumeName] = useState(
    workerProfile?.documents?.[0]?.name ?? 'Resume.pdf',
  );
  const [uploading, setUploading] = useState(false);
  const [parsedFieldCount, setParsedFieldCount] = useState<number | null>(null);
  const selectedSkills = new Set(worker.skills);

  const pickParseAndUploadCv = async () => {
    setUploading(true);
    try {
      const picked = await pickResumeFile();
      if (picked.bytes.length > CV_RESUME_MAX_EXTRACT_BYTES) {
        Alert.alert('File too large', 'Maximum size is 8 MB.');
        return;
      }
      const text = await extractCvResumePlainText({
        bytes: picked.bytes,
        fileName: picked.name,
      });
      if (!text?.trim()) {
        Alert.alert(
          'Could not read file',
          cvExtractUnsupportedMessage(picked.name),
        );
        return;
      }
      const suggested = hospitalitySkills.map((s) => s.label);
      const parsed = parseCvResumeAutofill(text, suggested);
      const patch = applyCvAutofillToWorkerDraft(worker, parsed);
      setWorker(patch);
      setParsedFieldCount(countParsedCvFields(parsed));
      setResumeName(picked.name);
      if (user?.uid) {
        const docMeta = await uploadResumeBytes({
          uid: user.uid,
          bytes: picked.bytes,
          name: picked.name,
        });
        const docs = [...(workerProfile?.documents ?? []), docMeta];
        await persistWorkerProfile({ documents: docs });
      }
    } catch (e) {
      if (e instanceof Error && e.message === 'cancelled') return;
      Alert.alert(
        'Could not process file',
        'Try again or enter details manually.',
      );
    } finally {
      setUploading(false);
    }
  };

  const onFinish = async () => {
    if (!user?.uid) return;
    const profile = workerProfileFromOnboardingDraft(user.uid, worker, workerProfile);
    await persistWorkerProfile({
      firstName: profile.firstName,
      middleName: profile.middleName,
      lastName: profile.lastName,
      roleInterests: profile.roleInterests,
      skills: profile.skills,
      availability: profile.availability,
      location: profile.location,
    });
    await persistWorkerDraft();
    await completeOnboarding();
    router.replace('/worker/home');
  };

  return (
    <MobileLayout showBackButton onBack={() => router.back()}>
      <ScrollView contentContainerStyle={styles.root}>
        <BananiProgressBar percent={ONBOARDING_PROGRESS.workerCv} />
        <LinearGradient
          colors={['rgba(255, 65, 108, 0.1)', 'rgba(0, 240, 255, 0.1)']}
          style={styles.docCard}
        >
          <View style={styles.docRow}>
            <View style={styles.docIcon}>
              <FileText size={16} color={BananiOnboarding.primary} />
            </View>
            <View style={styles.docText}>
              <Text style={styles.docName}>{resumeName}</Text>
              <Text style={styles.docMeta}>
                {uploading
                  ? 'Reading CV…'
                  : parsedFieldCount != null
                    ? `${parsedFieldCount} fields filled — review below`
                    : 'Upload a PDF, DOCX, or TXT to autofill'}
              </Text>
            </View>
          </View>
          <Pressable
            style={styles.changeBtn}
            disabled={uploading}
            onPress={() => void pickParseAndUploadCv()}
          >
            {uploading ? (
              <ActivityIndicator size="small" color={BananiOnboarding.primary} />
            ) : (
              <RefreshCw size={10} color={BananiOnboarding.primary} />
            )}
            <Text style={styles.changeText}>Change</Text>
          </Pressable>
        </LinearGradient>
        <Text style={styles.title}>Review Extracted Details</Text>
        <Text style={styles.sub}>Verify or edit the extracted details from your resume below.</Text>
        <BananiInputField
          label="First Name"
          value={worker.firstName}
          onChangeText={(firstName) => setWorker({ firstName })}
        />
        <BananiInputField
          label="Middle Name (Optional)"
          value={worker.middleName}
          onChangeText={(middleName) => setWorker({ middleName })}
          placeholder="Enter middle name"
        />
        <BananiInputField
          label="Last Name"
          value={worker.lastName}
          onChangeText={(lastName) => setWorker({ lastName })}
        />
        <BananiInputField
          label="Location"
          value={worker.location}
          onChangeText={(location) => setWorker({ location })}
        />
        <Text style={styles.label}>Availability</Text>
        <View style={styles.availRow}>
          {WORKER_AVAILABILITY_TYPES.map((type) => {
            const on = worker.availabilityTypes.includes(type);
            return (
              <Pressable key={type} onPress={() => toggleWorkerAvailability(type)}>
                <Text style={[styles.availChip, on && styles.availOn]}>{type}</Text>
              </Pressable>
            );
          })}
        </View>
        <Text style={styles.label}>Hospitality Skills</Text>
        <HospitalitySkillChips selected={selectedSkills} onToggle={toggleWorkerSkill} />
        <BananiInputField
          label="Matching Preferences"
          value={worker.roleInterests}
          onChangeText={(roleInterests) => setWorker({ roleInterests })}
          placeholder="e.g. Cocktail Bars & Boutique Hotels"
        />
        <BananiButton label="Finish" onPress={() => void onFinish()} />
      </ScrollView>
    </MobileLayout>
  );
}

const styles = StyleSheet.create({
  root: { paddingVertical: 8, gap: 14, paddingBottom: 32 },
  docCard: {
    borderWidth: 1,
    borderColor: 'rgba(255, 65, 108, 0.2)',
    borderRadius: 12,
    padding: 12,
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
  },
  docRow: { flexDirection: 'row', alignItems: 'center', gap: 10, flex: 1 },
  docIcon: {
    width: 32,
    height: 32,
    borderRadius: 8,
    backgroundColor: 'rgba(255, 65, 108, 0.15)',
    alignItems: 'center',
    justifyContent: 'center',
  },
  docText: { flex: 1 },
  docName: { fontSize: 12, fontWeight: '700', color: '#fff' },
  docMeta: { fontSize: 10, color: BananiOnboarding.mutedForeground, marginTop: 2 },
  changeBtn: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 4,
    paddingHorizontal: 8,
    paddingVertical: 4,
    borderRadius: 6,
    borderWidth: 1,
    borderColor: 'rgba(255, 65, 108, 0.3)',
  },
  changeText: { fontSize: 10, fontWeight: '700', color: BananiOnboarding.primary },
  title: { fontSize: 20, fontWeight: '900', color: '#fff' },
  sub: { fontSize: 12, color: BananiOnboarding.mutedForeground, lineHeight: 18 },
  label: {
    fontSize: 12,
    fontWeight: '600',
    color: BananiOnboarding.mutedForeground,
    textTransform: 'uppercase',
    letterSpacing: 1,
  },
  availRow: { flexDirection: 'row', flexWrap: 'wrap', gap: 8 },
  availChip: {
    fontSize: 11,
    fontWeight: '700',
    color: '#fff',
    backgroundColor: BananiOnboarding.input,
    borderWidth: 1,
    borderColor: BananiOnboarding.border,
    paddingHorizontal: 10,
    paddingVertical: 6,
    borderRadius: 999,
  },
  availOn: {
    backgroundColor: 'rgba(255, 65, 108, 0.15)',
    borderColor: BananiOnboarding.primary,
    color: BananiOnboarding.primary,
  },
});
