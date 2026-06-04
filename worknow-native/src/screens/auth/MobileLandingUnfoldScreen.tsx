import { LinearGradient } from 'expo-linear-gradient';
import { Heart, Sparkles, Star, X } from 'lucide-react-native';
import { Pressable, StyleSheet, Text, View } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { SwipeCard } from '../../components/SwipeCard';
import { BananiOnboarding } from '../../theme/bananiOnboarding';

type Props = {
  onCreateAccount: () => void;
  onLogin: () => void;
};

/** Banani `MobileLandingUnfold.jsx` */
export function MobileLandingUnfoldScreen({ onCreateAccount, onLogin }: Props) {
  const insets = useSafeAreaInsets();

  return (
    <View style={[styles.root, { paddingTop: insets.top, paddingBottom: insets.bottom }]}>
      <LinearGradient
        colors={['rgba(255, 65, 108, 0.15)', 'rgba(0, 240, 255, 0.1)', BananiOnboarding.background]}
        style={styles.waveBg}
      />
      <View style={styles.content}>
        <View style={styles.brandSmall}>
          <LinearGradient
            colors={[BananiOnboarding.primary, BananiOnboarding.accentTeal]}
            style={styles.logoSm}
          >
            <Sparkles size={18} color="#fff" />
          </LinearGradient>
          <Text style={styles.brandName}>WorkNow</Text>
          <Text style={styles.brandTag}>Swipe • Match • Work</Text>
        </View>

        <View style={styles.cardArea}>
          <View style={styles.glow} />
          <View style={styles.cardScale}>
            <SwipeCard
              title="Sienna Davis"
              subtitle="Premium Event Mixologist"
              location="1.2 miles away"
              pay="$32 / hr"
              tags={['Flair', 'VIP Banquets', 'Mixology']}
              statusInfo="Live now"
            />
          </View>
          <View style={styles.miniActions}>
            <Pressable style={styles.miniBtn}>
              <X size={14} color="#ef4444" />
            </Pressable>
            <Pressable style={styles.likeBtn}>
              <LinearGradient colors={[BananiOnboarding.primary, BananiOnboarding.primaryEnd]} style={styles.likeInner}>
                <Heart size={18} color="#fff" fill="#fff" />
              </LinearGradient>
            </Pressable>
            <Pressable style={styles.miniBtn}>
              <Star size={14} color={BananiOnboarding.accentTeal} />
            </Pressable>
          </View>
        </View>

        <View style={styles.cta}>
          <Text style={styles.welcome}>Welcome!</Text>
          <Text style={styles.welcomeSub}>Connecting hospitality talent with opportunity.</Text>
          <Pressable onPress={onCreateAccount}>
            <LinearGradient
              colors={[BananiOnboarding.primary, BananiOnboarding.primaryEnd]}
              style={styles.createBtn}
            >
              <Text style={styles.createText}>Create Account</Text>
            </LinearGradient>
          </Pressable>
          <Pressable style={styles.loginBtn} onPress={onLogin}>
            <Text style={styles.loginText}>Login</Text>
          </Pressable>
          <Text style={styles.terms}>By signing in you agree with our Terms of Service</Text>
        </View>
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  root: { flex: 1, backgroundColor: BananiOnboarding.background },
  waveBg: { position: 'absolute', top: 0, left: 0, right: 0, height: '58%' },
  content: { flex: 1, justifyContent: 'space-between', paddingHorizontal: 20, zIndex: 1 },
  brandSmall: { alignItems: 'center', marginTop: 8 },
  logoSm: {
    width: 36,
    height: 36,
    borderRadius: 12,
    alignItems: 'center',
    justifyContent: 'center',
    marginBottom: 4,
  },
  brandName: { fontSize: 18, fontWeight: '900', color: '#fff' },
  brandTag: {
    fontSize: 10,
    fontWeight: '800',
    color: BananiOnboarding.accentTeal,
    textTransform: 'uppercase',
    letterSpacing: 2,
  },
  cardArea: { alignItems: 'center', justifyContent: 'center' },
  glow: {
    position: 'absolute',
    width: 300,
    height: 400,
    borderRadius: 32,
    backgroundColor: 'rgba(255, 65, 108, 0.15)',
  },
  cardScale: { width: 275, transform: [{ scale: 0.88 }] },
  miniActions: {
    flexDirection: 'row',
    gap: 14,
    marginTop: -20,
    zIndex: 20,
  },
  miniBtn: {
    width: 36,
    height: 36,
    borderRadius: 18,
    backgroundColor: 'rgba(0,0,0,0.9)',
    borderWidth: 1,
    borderColor: 'rgba(255,255,255,0.1)',
    alignItems: 'center',
    justifyContent: 'center',
  },
  likeBtn: { width: 44, height: 44, borderRadius: 22, overflow: 'hidden' },
  likeInner: { flex: 1, alignItems: 'center', justifyContent: 'center' },
  cta: { gap: 12, paddingBottom: 8 },
  welcome: { fontSize: 14, fontWeight: '800', color: '#fff', textAlign: 'center' },
  welcomeSub: { fontSize: 10, color: BananiOnboarding.mutedForeground, textAlign: 'center', marginBottom: 4 },
  createBtn: { paddingVertical: 14, borderRadius: 999, alignItems: 'center' },
  createText: {
    color: '#fff',
    fontSize: 12,
    fontWeight: '800',
    textTransform: 'uppercase',
    letterSpacing: 1,
  },
  loginBtn: {
    paddingVertical: 12,
    borderRadius: 999,
    borderWidth: 2,
    borderColor: BananiOnboarding.primary,
    alignItems: 'center',
  },
  loginText: {
    color: BananiOnboarding.primary,
    fontSize: 12,
    fontWeight: '800',
    textTransform: 'uppercase',
    letterSpacing: 1,
  },
  terms: { fontSize: 9, color: BananiOnboarding.mutedForeground, textAlign: 'center' },
});
