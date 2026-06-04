import { LinearGradient } from 'expo-linear-gradient';
import { ArrowRight, CheckCircle, Eye, MessageSquare, Sparkles, Zap } from 'lucide-react-native';
import { Pressable, ScrollView, StyleSheet, Text, View } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { SwipeCard } from '../../components/SwipeCard';
import { BananiOnboarding } from '../../theme/bananiOnboarding';

type Props = { onGetStarted: () => void; onLogin: () => void };

/** Banani `Landing.jsx` — scrollable marketing page for RN. */
export function LandingWebScreen({ onGetStarted, onLogin }: Props) {
  const insets = useSafeAreaInsets();

  return (
    <ScrollView
      style={[styles.root, { paddingTop: insets.top }]}
      contentContainerStyle={{ paddingBottom: insets.bottom + 24 }}
    >
      <View style={styles.nav}>
        <LinearGradient colors={[BananiOnboarding.primary, BananiOnboarding.accentTeal]} style={styles.navLogo}>
          <Sparkles size={20} color="#fff" />
        </LinearGradient>
        <View>
          <Text style={styles.navTitle}>WorkNow</Text>
          <Text style={styles.navTag}>Swipe. Match. Work.</Text>
        </View>
        <View style={styles.navActions}>
          <Pressable onPress={onLogin}>
            <Text style={styles.navLogin}>Log In</Text>
          </Pressable>
          <Pressable onPress={onGetStarted}>
            <LinearGradient colors={[BananiOnboarding.primary, BananiOnboarding.primaryEnd]} style={styles.navCta}>
              <Text style={styles.navCtaText}>Get Started</Text>
            </LinearGradient>
          </Pressable>
        </View>
      </View>

      <View style={styles.hero}>
        <View style={styles.heroText}>
          <View style={styles.pill}>
            <View style={styles.pillDot} />
            <Text style={styles.pillText}>The Tinder for Recruitment is Here</Text>
          </View>
          <Text style={styles.heroTitle}>Job Hunting & Hiring{'\n'}Made Instantly Simple</Text>
          <Text style={styles.heroSub}>
            Ditch endless applications and silent rejection. Workers swipe for jobs. Employers swipe for talent. Mutual like? It's a match.
          </Text>
          <View style={styles.heroBtns}>
            <Pressable onPress={onGetStarted}>
              <LinearGradient colors={[BananiOnboarding.primary, BananiOnboarding.primaryEnd]} style={styles.heroPrimary}>
                <Text style={styles.heroPrimaryText}>Start Swiping Now</Text>
                <ArrowRight size={16} color="#fff" />
              </LinearGradient>
            </Pressable>
          </View>
          <View style={styles.metrics}>
            {[
              { v: '< 5 mins', l: 'Profile setup time' },
              { v: '< 10 swipes', l: 'Average to first Match', accent: true },
              { v: '< 10 mins', l: 'Shift or interview scheduled' },
            ].map((m) => (
              <View key={m.l} style={styles.metric}>
                <Text style={[styles.metricVal, m.accent && styles.metricTeal]}>{m.v}</Text>
                <Text style={styles.metricLabel}>{m.l}</Text>
              </View>
            ))}
          </View>
        </View>
        <View style={styles.heroCard}>
          <SwipeCard
            title="Sienna Davis"
            subtitle="Premium Event Mixologist"
            location="1.2 miles away"
            pay="$32 / hr"
            tags={['Flair', 'VIP Banquets', 'Mixology']}
            statusInfo="Live now"
          />
        </View>
      </View>

      <View style={styles.section}>
        <Text style={styles.sectionKicker}>Core Principles</Text>
        <Text style={styles.sectionTitle}>Eliminating Traditional Hiring Friction</Text>
        <View style={styles.bento}>
          <Feature icon={Zap} color={BananiOnboarding.primary} title="Speed Over Process" text="No cover letters or ghosting. Direct swipes lead to mutual decisions in minutes." />
          <Feature icon={Eye} color={BananiOnboarding.accentTeal} title="Radical Transparency" text="Pay rates, hours, and distances are mandatory on all job cards." />
          <Feature icon={MessageSquare} color="#f97316" title="Direct Chat Post-Match" text="When both swipe right, chat opens to coordinate interviews and shifts." />
        </View>
      </View>

      <View style={styles.dual}>
        <DualCard
          badge="FOR THE WORKER"
          badgeColor={BananiOnboarding.primary}
          title="Find Shifts Near You, Instantly Paid"
          items={[
            'Build a profile under 5 minutes with photo intros.',
            'Toggle Ready to Work Now for 48-hour priority visibility.',
            'See guaranteed hourly pay and distances before swiping.',
          ]}
          cta="Register as Worker"
          onPress={onGetStarted}
        />
        <DualCard
          badge="FOR THE EMPLOYER"
          badgeColor={BananiOnboarding.accentTeal}
          title="Staff Your Shift In Ten Minutes"
          items={[
            'Post shifts with transparent schedule definitions.',
            'Swipe through candidates by skills and availability.',
            'Talk to premium candidates immediately after the match.',
          ]}
          cta="Post a Job Role"
          onPress={onGetStarted}
        />
      </View>

      <View style={styles.footer}>
        <Sparkles size={16} color={BananiOnboarding.primary} />
        <Text style={styles.footerText}>© 2025 WorkNow Inc. Fast-track recruitment for modern workforces.</Text>
      </View>
    </ScrollView>
  );
}

function Feature({
  icon: Icon,
  color,
  title,
  text,
}: {
  icon: typeof Zap;
  color: string;
  title: string;
  text: string;
}) {
  return (
    <View style={styles.feature}>
      <View style={[styles.featureIcon, { backgroundColor: `${color}20` }]}>
        <Icon size={24} color={color} />
      </View>
      <Text style={styles.featureTitle}>{title}</Text>
      <Text style={styles.featureText}>{text}</Text>
    </View>
  );
}

function DualCard({
  badge,
  badgeColor,
  title,
  items,
  cta,
  onPress,
}: {
  badge: string;
  badgeColor: string;
  title: string;
  items: string[];
  cta: string;
  onPress: () => void;
}) {
  return (
    <View style={styles.dualCard}>
      <Text style={[styles.dualBadge, { color: badgeColor, backgroundColor: `${badgeColor}20` }]}>{badge}</Text>
      <Text style={styles.dualTitle}>{title}</Text>
      {items.map((item) => (
        <View key={item} style={styles.dualRow}>
          <CheckCircle size={16} color={badgeColor} />
          <Text style={styles.dualItem}>{item}</Text>
        </View>
      ))}
      <Pressable onPress={onPress} style={styles.dualCta}>
        <Text style={[styles.dualCtaText, { color: badgeColor }]}>{cta}</Text>
        <ArrowRight size={14} color={badgeColor} />
      </Pressable>
    </View>
  );
}

const styles = StyleSheet.create({
  root: { flex: 1, backgroundColor: BananiOnboarding.background },
  nav: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 12,
    padding: 16,
    borderBottomWidth: 1,
    borderBottomColor: BananiOnboarding.border,
  },
  navLogo: { width: 40, height: 40, borderRadius: 12, alignItems: 'center', justifyContent: 'center' },
  navTitle: { fontSize: 18, fontWeight: '800', color: '#fff' },
  navTag: { fontSize: 10, fontWeight: '800', color: BananiOnboarding.accentTeal, letterSpacing: 1 },
  navActions: { marginLeft: 'auto', flexDirection: 'row', alignItems: 'center', gap: 12 },
  navLogin: { fontSize: 14, fontWeight: '700', color: '#fff' },
  navCta: { paddingHorizontal: 14, paddingVertical: 8, borderRadius: 8 },
  navCtaText: { fontSize: 11, fontWeight: '800', color: '#fff', textTransform: 'uppercase' },
  hero: { padding: 20, gap: 24 },
  heroText: { gap: 12 },
  pill: { flexDirection: 'row', alignItems: 'center', gap: 8, alignSelf: 'flex-start', backgroundColor: 'rgba(42, 46, 61, 0.6)', paddingHorizontal: 12, paddingVertical: 6, borderRadius: 999, borderWidth: 1, borderColor: BananiOnboarding.carbonBorder },
  pillDot: { width: 8, height: 8, borderRadius: 4, backgroundColor: BananiOnboarding.primary },
  pillText: { fontSize: 12, fontWeight: '600', color: BananiOnboarding.mutedForeground },
  heroTitle: { fontSize: 32, fontWeight: '900', color: '#fff', lineHeight: 38 },
  heroSub: { fontSize: 16, color: BananiOnboarding.mutedForeground, lineHeight: 24 },
  heroBtns: { marginTop: 8 },
  heroPrimary: { flexDirection: 'row', alignItems: 'center', gap: 8, paddingVertical: 14, paddingHorizontal: 24, borderRadius: 8, alignSelf: 'flex-start' },
  heroPrimaryText: { color: '#fff', fontSize: 16, fontWeight: '700' },
  metrics: { flexDirection: 'row', gap: 16, marginTop: 16, paddingTop: 16, borderTopWidth: 1, borderTopColor: BananiOnboarding.carbonBorder },
  metric: { flex: 1 },
  metricVal: { fontSize: 20, fontWeight: '900', color: '#fff' },
  metricTeal: { color: BananiOnboarding.accentTeal },
  metricLabel: { fontSize: 11, color: BananiOnboarding.mutedForeground, marginTop: 2 },
  heroCard: { minHeight: 400 },
  section: { padding: 24, backgroundColor: 'rgba(20, 22, 31, 0.5)', borderTopWidth: 1, borderBottomWidth: 1, borderColor: BananiOnboarding.border },
  sectionKicker: { fontSize: 12, fontWeight: '700', color: BananiOnboarding.primary, textTransform: 'uppercase', letterSpacing: 2, textAlign: 'center' },
  sectionTitle: { fontSize: 24, fontWeight: '800', color: '#fff', textAlign: 'center', marginTop: 8, marginBottom: 20 },
  bento: { gap: 16 },
  feature: { backgroundColor: BananiOnboarding.carbonCard, borderWidth: 1, borderColor: BananiOnboarding.border, borderRadius: 12, padding: 20, gap: 8 },
  featureIcon: { width: 48, height: 48, borderRadius: 8, alignItems: 'center', justifyContent: 'center' },
  featureTitle: { fontSize: 18, fontWeight: '700', color: '#fff' },
  featureText: { fontSize: 14, color: BananiOnboarding.mutedForeground, lineHeight: 20 },
  dual: { padding: 20, gap: 16 },
  dualCard: {
    backgroundColor: BananiOnboarding.carbonCard,
    borderWidth: 1,
    borderColor: BananiOnboarding.border,
    borderRadius: 16,
    padding: 24,
    gap: 12,
  },
  dualBadge: { alignSelf: 'flex-start', fontSize: 11, fontWeight: '700', paddingHorizontal: 10, paddingVertical: 4, borderRadius: 999, textTransform: 'uppercase', overflow: 'hidden' },
  dualTitle: { fontSize: 22, fontWeight: '800', color: '#fff' },
  dualRow: { flexDirection: 'row', gap: 10, alignItems: 'flex-start' },
  dualItem: { flex: 1, fontSize: 14, color: BananiOnboarding.mutedForeground, lineHeight: 20 },
  dualCta: { flexDirection: 'row', alignItems: 'center', gap: 6, marginTop: 8, paddingTop: 12, borderTopWidth: 1, borderTopColor: BananiOnboarding.border },
  dualCtaText: { fontSize: 14, fontWeight: '700' },
  footer: { flexDirection: 'row', alignItems: 'center', gap: 10, justifyContent: 'center', padding: 24 },
  footerText: { fontSize: 12, color: BananiOnboarding.mutedForeground },
});
