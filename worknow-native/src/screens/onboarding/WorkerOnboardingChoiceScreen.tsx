import { useRouter } from 'expo-router';
import { FileText, Edit } from 'lucide-react-native';
import { LinearGradient } from 'expo-linear-gradient';
import { Pressable, StyleSheet, Text, View } from 'react-native';
import { BananiProgressBar } from '../../components/BananiProgressBar';
import { MobileLayout } from '../../components/MobileLayout';
import { ONBOARDING_PROGRESS } from '../../lib/onboardingProgress';
import { BananiOnboarding } from '../../theme/bananiOnboarding';

export function WorkerOnboardingChoiceScreen() {
  const router = useRouter();

  return (
    <MobileLayout showBackButton onBack={() => router.back()}>
      <View style={styles.root}>
        <BananiProgressBar percent={ONBOARDING_PROGRESS.workerChoice} />
        <View>
          <Text style={styles.title}>How would you like to set up?</Text>
          <Text style={styles.sub}>Choose a path to configure your swipe-ready hospitality card.</Text>
        </View>
        <View style={styles.cards}>
          <Pressable onPress={() => router.push('/onboarding/worker-cv')}>
            <LinearGradient
              colors={[BananiOnboarding.carbonCard, 'rgba(255, 65, 108, 0.1)']}
              style={[styles.card, styles.cardPrimary]}
            >
              <Text style={styles.rec}>Recommended</Text>
              <View style={styles.cardRow}>
                <View style={styles.iconPrimary}>
                  <FileText size={24} color={BananiOnboarding.primary} />
                </View>
                <View style={styles.cardText}>
                  <Text style={styles.cardTitle}>Upload CV / Resume</Text>
                  <Text style={styles.cardSub}>
                    Upload your PDF, DOCX, or TXT file. We will automatically extract and pre-fill your location, availability, and skills instantly.
                  </Text>
                </View>
              </View>
            </LinearGradient>
          </Pressable>
          <Pressable onPress={() => router.push('/onboarding/worker-manual-1')}>
            <LinearGradient
              colors={[BananiOnboarding.carbonCard, BananiOnboarding.background]}
              style={styles.card}
            >
              <View style={styles.cardRow}>
                <View style={styles.iconMuted}>
                  <Edit size={24} color={BananiOnboarding.mutedForeground} />
                </View>
                <View style={styles.cardText}>
                  <Text style={styles.cardTitle}>Fill Details Manually</Text>
                  <Text style={styles.cardSub}>
                    Enter your details step-by-step through our modern guides. It takes less than 3 minutes to start.
                  </Text>
                </View>
              </View>
            </LinearGradient>
          </Pressable>
        </View>
        <Text style={styles.hint}>All information can be edited before your card goes live.</Text>
      </View>
    </MobileLayout>
  );
}

const styles = StyleSheet.create({
  root: { flex: 1, justifyContent: 'space-between', paddingVertical: 8 },
  title: { fontSize: 26, fontWeight: '900', color: '#fff' },
  sub: { fontSize: 12, color: BananiOnboarding.mutedForeground, marginTop: 8, lineHeight: 18 },
  cards: { gap: 16 },
  card: { borderRadius: BananiOnboarding.radiusLg, padding: 24, borderWidth: 1, borderColor: BananiOnboarding.border },
  cardPrimary: { borderWidth: 2, borderColor: BananiOnboarding.primary },
  rec: {
    position: 'absolute',
    top: 16,
    right: 16,
    fontSize: 9,
    fontWeight: '700',
    color: '#fff',
    backgroundColor: BananiOnboarding.primary,
    paddingHorizontal: 8,
    paddingVertical: 2,
    borderRadius: 999,
    textTransform: 'uppercase',
    overflow: 'hidden',
  },
  cardRow: { flexDirection: 'row', gap: 16 },
  iconPrimary: {
    width: 48,
    height: 48,
    borderRadius: 12,
    backgroundColor: 'rgba(255, 65, 108, 0.2)',
    alignItems: 'center',
    justifyContent: 'center',
  },
  iconMuted: {
    width: 48,
    height: 48,
    borderRadius: 12,
    backgroundColor: BananiOnboarding.muted,
    alignItems: 'center',
    justifyContent: 'center',
  },
  cardText: { flex: 1 },
  cardTitle: { fontSize: 16, fontWeight: '800', color: '#fff' },
  cardSub: { fontSize: 12, color: BananiOnboarding.mutedForeground, marginTop: 6, lineHeight: 18 },
  hint: { fontSize: 10, color: BananiOnboarding.mutedForeground, textAlign: 'center', marginTop: 8 },
});
