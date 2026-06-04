import { LinearGradient } from 'expo-linear-gradient';
import { useRouter } from 'expo-router';
import { useEffect, useState } from 'react';
import { Pressable, StyleSheet, Text, View } from 'react-native';
import { BananiButton } from '../src/components/BananiButton';
import { BananiProgressBar } from '../src/components/BananiProgressBar';
import { MobileLayout } from '../src/components/MobileLayout';
import { ONBOARDING_PROGRESS } from '../src/lib/onboardingProgress';
import { BananiOnboarding } from '../src/theme/bananiOnboarding';
import { Building2, Sparkles } from 'lucide-react-native';
import { useAuth } from '../src/context/AuthContext';

export default function RoleSelectionScreen() {
  const router = useRouter();
  const { saveRole, user, resolvePostAuthRoute } = useAuth();
  const [role, setRole] = useState<'worker' | 'employer'>('worker');
  const [saving, setSaving] = useState(false);

  useEffect(() => {
    if (!user) return;
    void resolvePostAuthRoute().then((route) => {
      if (route !== '/role-selection') router.replace(route);
    });
  }, [user, resolvePostAuthRoute, router]);

  return (
    <MobileLayout showBackButton onBack={() => router.back()}>
      <View style={styles.root}>
        <BananiProgressBar percent={ONBOARDING_PROGRESS.roleSelection} />
        <View>
          <Text style={styles.kicker}>Let's get you set up</Text>
          <Text style={styles.title}>What are you here for?</Text>
          <Text style={styles.sub}>
            Connecting hospitality talent with opportunity — select your path.
          </Text>
        </View>
        <View style={styles.cards}>
          <Pressable onPress={() => setRole('worker')}>
            <LinearGradient
              colors={[BananiOnboarding.carbonCard, 'rgba(255, 65, 108, 0.1)']}
              style={[styles.card, role === 'worker' && styles.cardSelected]}
            >
              <View style={styles.badge}>
                <Text style={styles.badgeText}>Talent</Text>
              </View>
              <View style={styles.cardRow}>
                <View style={styles.iconWrapPrimary}>
                  <Sparkles size={20} color={BananiOnboarding.primary} />
                </View>
                <View style={styles.cardText}>
                  <Text style={styles.cardTitle}>Job Seeker / Worker</Text>
                  <Text style={styles.cardSub}>Discover hospitality jobs that match your skills</Text>
                </View>
              </View>
            </LinearGradient>
          </Pressable>
          <Pressable onPress={() => setRole('employer')}>
            <LinearGradient
              colors={[BananiOnboarding.carbonCard, BananiOnboarding.background]}
              style={[styles.card, styles.cardEmployer, role === 'employer' && styles.cardSelectedEmployer]}
            >
              <View style={styles.cardRow}>
                <View style={styles.iconWrapMuted}>
                  <Building2 size={20} color={BananiOnboarding.mutedForeground} />
                </View>
                <View style={styles.cardText}>
                  <Text style={styles.cardTitle}>Employer</Text>
                  <Text style={styles.cardSub}>Find and hire trusted hospitality professionals</Text>
                </View>
              </View>
            </LinearGradient>
          </Pressable>
        </View>
        <View>
          <BananiButton
            label="Next Step"
            iconRight
            onPress={async () => {
              setSaving(true);
              try {
                await saveRole(role);
                router.replace(role === 'employer' ? '/onboarding/employer-1' : '/onboarding/worker-choice');
              } finally {
                setSaving(false);
              }
            }}
          />
          <Text style={styles.hint}>You can change this profile mode at any time.</Text>
        </View>
      </View>
    </MobileLayout>
  );
}

const styles = StyleSheet.create({
  root: { flex: 1, justifyContent: 'space-between', paddingVertical: 8 },
  progress: { flexDirection: 'row', gap: 6, marginBottom: 8 },
  bar: { flex: 1, height: 6, borderRadius: 3, backgroundColor: BananiOnboarding.muted },
  barActive: { backgroundColor: BananiOnboarding.primary },
  kicker: { fontSize: 12, fontWeight: '700', color: BananiOnboarding.primary, textTransform: 'uppercase', letterSpacing: 2 },
  title: { fontSize: 26, fontWeight: '900', color: '#fff' },
  sub: { fontSize: 12, color: BananiOnboarding.mutedForeground, marginTop: 8, lineHeight: 18 },
  cards: { gap: 16 },
  card: { borderRadius: BananiOnboarding.radiusLg, padding: 20, borderWidth: 2, borderColor: BananiOnboarding.primary, overflow: 'hidden' },
  cardSelected: { borderColor: BananiOnboarding.primary },
  cardEmployer: { borderWidth: 1, borderColor: BananiOnboarding.border },
  cardSelectedEmployer: { borderWidth: 2, borderColor: BananiOnboarding.mutedForeground },
  badge: {
    position: 'absolute',
    top: 16,
    right: 16,
    backgroundColor: BananiOnboarding.primary,
    paddingHorizontal: 8,
    paddingVertical: 2,
    borderRadius: 999,
  },
  badgeText: { fontSize: 9, fontWeight: '700', color: '#fff', textTransform: 'uppercase' },
  cardRow: { flexDirection: 'row', gap: 12 },
  iconWrapPrimary: {
    width: 40,
    height: 40,
    borderRadius: 8,
    backgroundColor: 'rgba(255, 65, 108, 0.2)',
    alignItems: 'center',
    justifyContent: 'center',
  },
  iconWrapMuted: {
    width: 40,
    height: 40,
    borderRadius: 8,
    backgroundColor: BananiOnboarding.muted,
    alignItems: 'center',
    justifyContent: 'center',
  },
  cardText: { flex: 1 },
  cardTitle: { fontSize: 14, fontWeight: '800', color: '#fff' },
  cardSub: { fontSize: 12, color: BananiOnboarding.mutedForeground, marginTop: 6 },
  hint: { fontSize: 10, color: BananiOnboarding.mutedForeground, textAlign: 'center', marginTop: 8 },
});
