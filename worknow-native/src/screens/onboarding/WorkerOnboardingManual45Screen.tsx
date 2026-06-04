import { useRouter } from 'expo-router';
import { Check, Navigation } from 'lucide-react-native';
import { Pressable, StyleSheet, Text, View } from 'react-native';
import { BananiButton } from '../../components/BananiButton';
import { BananiInputField } from '../../components/BananiInputField';
import { BananiProgressBar } from '../../components/BananiProgressBar';
import { MobileLayout } from '../../components/MobileLayout';
import { useOnboardingDraft } from '../../context/OnboardingDraftContext';
import { WORKER_AVAILABILITY_TYPES } from '../../lib/onboardingAvailability';
import { ONBOARDING_PROGRESS } from '../../lib/onboardingProgress';
import { BananiOnboarding } from '../../theme/bananiOnboarding';

export function WorkerOnboardingManual45Screen() {
  const router = useRouter();
  const { worker, setWorker, toggleWorkerAvailability, persistWorkerDraft } = useOnboardingDraft();

  return (
    <MobileLayout showBackButton onBack={() => router.back()}>
      <View style={styles.root}>
        <BananiProgressBar percent={ONBOARDING_PROGRESS.workerManual2} />
        <View>
          <Text style={styles.title}>Location & Availability</Text>
          <Text style={styles.sub}>We use this to surface nearby opportunities instantly.</Text>
        </View>
        <View style={styles.form}>
          <BananiInputField
            label="Your Location"
            value={worker.location}
            onChangeText={(location) => setWorker({ location })}
            placeholder="City or neighborhood"
          />
          <Pressable style={styles.detect}>
            <Navigation size={14} color={BananiOnboarding.accentTeal} />
            <Text style={styles.detectText}>Detect My Current Location</Text>
          </Pressable>
          <Text style={styles.label}>Available Contract Types (Select multiple)</Text>
          {WORKER_AVAILABILITY_TYPES.map((type) => {
            const on = worker.availabilityTypes.includes(type);
            return (
              <Pressable
                key={type}
                style={[styles.opt, on && styles.optOn]}
                onPress={() => toggleWorkerAvailability(type)}
              >
                <Text style={[styles.optText, on && styles.optTextOn]}>{type}</Text>
                {on ? (
                  <View style={styles.optCheck}>
                    <Check size={12} color="#fff" />
                  </View>
                ) : (
                  <View style={styles.optBox} />
                )}
              </Pressable>
            );
          })}
        </View>
        <BananiButton
          label="Next"
          iconRight
          onPress={async () => {
            await persistWorkerDraft();
            router.push('/onboarding/worker-manual-3');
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
  form: { gap: 12 },
  detect: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'center',
    gap: 8,
    backgroundColor: BananiOnboarding.input,
    borderWidth: 1,
    borderColor: BananiOnboarding.border,
    borderRadius: BananiOnboarding.radiusMd,
    paddingVertical: 10,
  },
  detectText: { fontSize: 12, fontWeight: '700', color: BananiOnboarding.accentTeal },
  label: {
    fontSize: 12,
    fontWeight: '600',
    color: BananiOnboarding.mutedForeground,
    textTransform: 'uppercase',
    letterSpacing: 1,
    marginTop: 8,
  },
  opt: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    backgroundColor: BananiOnboarding.input,
    borderWidth: 1,
    borderColor: BananiOnboarding.border,
    borderRadius: BananiOnboarding.radiusMd,
    paddingHorizontal: 16,
    paddingVertical: 12,
  },
  optOn: { backgroundColor: 'rgba(255, 65, 108, 0.1)', borderWidth: 2, borderColor: BananiOnboarding.primary },
  optText: { fontSize: 14, fontWeight: '700', color: '#fff' },
  optTextOn: { color: BananiOnboarding.primary },
  optBox: { width: 20, height: 20, borderRadius: 4, borderWidth: 1, borderColor: BananiOnboarding.mutedForeground },
  optCheck: {
    width: 20,
    height: 20,
    borderRadius: 4,
    backgroundColor: BananiOnboarding.primary,
    alignItems: 'center',
    justifyContent: 'center',
  },
});
