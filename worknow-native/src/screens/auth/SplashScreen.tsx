import { LinearGradient } from 'expo-linear-gradient';
import { Sparkles } from 'lucide-react-native';
import { useEffect, useRef } from 'react';
import { Animated, Easing, StyleSheet, Text, View } from 'react-native';
import { BananiImage } from '../../components/BananiImage';
import { MobileLayout } from '../../components/MobileLayout';
import { PLACEHOLDER_IMAGES } from '../../lib/placeholders';
import { BananiOnboarding } from '../../theme/bananiOnboarding';

/** Banani `Splash.jsx` — pulse glow + bouncing dots */
export function SplashScreen() {
  const pulse1 = useRef(new Animated.Value(0.6)).current;
  const pulse2 = useRef(new Animated.Value(0.5)).current;
  const dot1 = useRef(new Animated.Value(0)).current;
  const dot2 = useRef(new Animated.Value(0)).current;
  const dot3 = useRef(new Animated.Value(0)).current;

  useEffect(() => {
    const pulse = (v: Animated.Value, delay: number) =>
      Animated.loop(
        Animated.sequence([
          Animated.delay(delay),
          Animated.timing(v, { toValue: 1, duration: 900, easing: Easing.inOut(Easing.ease), useNativeDriver: true }),
          Animated.timing(v, { toValue: 0.5, duration: 900, easing: Easing.inOut(Easing.ease), useNativeDriver: true }),
        ]),
      );
    pulse(pulse1, 0).start();
    pulse(pulse2, 200).start();

    const bounce = (v: Animated.Value, delay: number) =>
      Animated.loop(
        Animated.sequence([
          Animated.delay(delay),
          Animated.timing(v, { toValue: -6, duration: 280, useNativeDriver: true }),
          Animated.timing(v, { toValue: 0, duration: 280, useNativeDriver: true }),
        ]),
      );
    bounce(dot1, 0).start();
    bounce(dot2, 150).start();
    bounce(dot3, 300).start();
  }, [pulse1, pulse2, dot1, dot2, dot3]);

  return (
    <MobileLayout>
      <BananiImage uri={PLACEHOLDER_IMAGES.splash} style={StyleSheet.absoluteFill} />
      <View style={styles.dim} />
      <View style={styles.root}>
        <View />
        <View style={styles.brand}>
          <View style={styles.logoWrap}>
            <Animated.View style={[styles.glowPrimary, { opacity: pulse1, transform: [{ scale: 1.25 }] }]} />
            <Animated.View style={[styles.glowTeal, { opacity: pulse2, transform: [{ scale: 1.35 }] }]} />
            <LinearGradient colors={[BananiOnboarding.primary, BananiOnboarding.accentTeal]} start={{ x: 0, y: 1 }} end={{ x: 1, y: 0 }} style={styles.logo}>
              <Sparkles size={40} color="#fff" />
            </LinearGradient>
          </View>
          <Text style={styles.title}>WorkNow</Text>
          <Text style={styles.tagline}>Swipe • Match • Work</Text>
        </View>
        <View style={styles.loading}>
          <View style={styles.dots}>
            <Animated.View style={[styles.dot, styles.dotPrimary, { transform: [{ translateY: dot1 }] }]} />
            <Animated.View style={[styles.dot, styles.dotTeal, { transform: [{ translateY: dot2 }] }]} />
            <Animated.View style={[styles.dot, styles.dotPrimary, { transform: [{ translateY: dot3 }] }]} />
          </View>
          <Text style={styles.loadingText}>Initializing secure connection...</Text>
        </View>
      </View>
    </MobileLayout>
  );
}

const styles = StyleSheet.create({
  dim: { ...StyleSheet.absoluteFill, backgroundColor: 'rgba(9, 9, 11, 0.88)' },
  root: { flex: 1, justifyContent: 'space-between', alignItems: 'center', paddingVertical: 48 },
  brand: { alignItems: 'center' },
  logoWrap: { marginBottom: 24, width: 80, height: 80, alignItems: 'center', justifyContent: 'center' },
  glowPrimary: {
    position: 'absolute',
    width: 96,
    height: 96,
    borderRadius: 24,
    backgroundColor: 'rgba(255, 65, 108, 0.35)',
  },
  glowTeal: {
    position: 'absolute',
    width: 110,
    height: 110,
    borderRadius: 28,
    backgroundColor: 'rgba(0, 240, 255, 0.2)',
  },
  logo: {
    width: 80,
    height: 80,
    borderRadius: 24,
    alignItems: 'center',
    justifyContent: 'center',
    borderWidth: 1,
    borderColor: 'rgba(255,255,255,0.2)',
  },
  title: { fontSize: 36, fontWeight: '900', color: '#fff', letterSpacing: -0.5 },
  tagline: { fontSize: 12, fontWeight: '800', color: BananiOnboarding.accentTeal, textTransform: 'uppercase', letterSpacing: 3, marginTop: 8 },
  loading: { alignItems: 'center', gap: 12 },
  dots: { flexDirection: 'row', gap: 6 },
  dot: { width: 10, height: 10, borderRadius: 5 },
  dotPrimary: { backgroundColor: BananiOnboarding.primary },
  dotTeal: { backgroundColor: BananiOnboarding.accentTeal },
  loadingText: { fontSize: 12, fontWeight: '600', color: BananiOnboarding.mutedForeground, textTransform: 'uppercase', letterSpacing: 1 },
});
