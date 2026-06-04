import { useRouter } from 'expo-router';
import { StyleSheet, Text, View } from 'react-native';
import { HospitalitySkillChips } from '../../components/HospitalitySkillChips';
import { BananiButton } from '../../components/BananiButton';
import { BananiInputField } from '../../components/BananiInputField';
import { BananiProgressBar } from '../../components/BananiProgressBar';
import { MobileLayout } from '../../components/MobileLayout';
import { useAuth } from '../../context/AuthContext';
import { useBackend } from '../../context/BackendContext';
import { useOnboardingDraft } from '../../context/OnboardingDraftContext';
import { workerProfileFromOnboardingDraft } from '../../lib/finishWorkerOnboarding';
import { ONBOARDING_PROGRESS } from '../../lib/onboardingProgress';
import { BananiOnboarding } from '../../theme/bananiOnboarding';

export function WorkerOnboardingManual67Screen() {
  const router = useRouter();
  const { user, completeOnboarding } = useAuth();
  const { workerProfile, persistWorkerProfile } = useBackend();
  const { worker, setWorker, toggleWorkerSkill, persistWorkerDraft } = useOnboardingDraft();
  const selectedSkills = new Set(worker.skills);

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
      <View style={styles.root}>
        <BananiProgressBar percent={ONBOARDING_PROGRESS.workerManual3} />
        <View>
          <Text style={styles.title}>Hospitality Skills</Text>
          <Text style={styles.sub}>Choose matching roles. Add your own custom skills below if not listed.</Text>
        </View>
        <View style={styles.form}>
          <Text style={styles.label}>Select Hospitality Specialties</Text>
          <HospitalitySkillChips
            selected={selectedSkills}
            onToggle={toggleWorkerSkill}
          />
          <BananiInputField
            label="Role interests (comma-separated)"
            value={worker.roleInterests}
            onChangeText={(roleInterests) => setWorker({ roleInterests })}
            placeholder="e.g. Cocktail Bars, Boutique Hotels"
          />
        </View>
        <BananiButton label="Finish" onPress={() => void onFinish()} />
      </View>
    </MobileLayout>
  );
}

const styles = StyleSheet.create({
  root: { flex: 1, justifyContent: 'space-between', paddingVertical: 8 },
  title: { fontSize: 26, fontWeight: '900', color: '#fff' },
  sub: { fontSize: 12, color: BananiOnboarding.mutedForeground, marginTop: 8, lineHeight: 18 },
  form: { gap: 16 },
  label: {
    fontSize: 12,
    fontWeight: '600',
    color: BananiOnboarding.mutedForeground,
    textTransform: 'uppercase',
    letterSpacing: 1,
  },
});
