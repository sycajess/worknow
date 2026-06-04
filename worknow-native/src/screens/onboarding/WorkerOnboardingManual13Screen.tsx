import { useRouter } from 'expo-router';
import { StyleSheet, Text, View } from 'react-native';
import { BananiButton } from '../../components/BananiButton';
import { BananiInputField } from '../../components/BananiInputField';
import { BananiProgressBar } from '../../components/BananiProgressBar';
import { MobileLayout } from '../../components/MobileLayout';
import { useOnboardingDraft } from '../../context/OnboardingDraftContext';
import { ONBOARDING_PROGRESS } from '../../lib/onboardingProgress';
import { BananiOnboarding } from '../../theme/bananiOnboarding';

export function WorkerOnboardingManual13Screen() {
  const router = useRouter();
  const { worker, setWorker, persistWorkerDraft } = useOnboardingDraft();

  return (
    <MobileLayout showBackButton onBack={() => router.back()}>
      <View style={styles.root}>
        <BananiProgressBar percent={ONBOARDING_PROGRESS.workerManual1} />
        <View>
          <Text style={styles.title}>What's your legal name?</Text>
          <Text style={styles.sub}>Pre-filled from your signup information. Feel free to edit.</Text>
        </View>
        <View style={styles.form}>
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
        </View>
        <BananiButton
          label="Next"
          iconRight
          onPress={async () => {
            await persistWorkerDraft();
            router.push('/onboarding/worker-manual-2');
          }}
        />
      </View>
    </MobileLayout>
  );
}

const styles = StyleSheet.create({
  root: { flex: 1, justifyContent: 'space-between', paddingVertical: 8 },
  title: { fontSize: 26, fontWeight: '900', color: '#fff' },
  sub: { fontSize: 12, color: BananiOnboarding.mutedForeground, marginTop: 8 },
  form: { gap: 16 },
});
