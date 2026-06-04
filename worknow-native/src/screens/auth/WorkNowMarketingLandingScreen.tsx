import { useRouter } from 'expo-router';
import { useEffect, useRef, useState } from 'react';
import { Animated, Image, StyleSheet, View } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { BananiFilledPillButton, BananiOutlinePillButton } from '../../components/BananiPillButtons';
import { BananiLandingBrand } from '../../components/BananiLandingBrand';
import { SwipeToStartControl } from '../../components/SwipeToStartControl';
import { LANDING_HERO_IMAGE } from '../../lib/landingAssets';
import { BananiOnboarding } from '../../theme/bananiOnboarding';

type Phase = 'swipe' | 'unfolding';

export function WorkNowMarketingLandingScreen({ launchReady = true }: { launchReady?: boolean }) {
  const router = useRouter();
  const insets = useSafeAreaInsets();
  const [phase, setPhase] = useState<Phase>('swipe');
  const unfold = useRef(new Animated.Value(0)).current;
  const entrance = useRef(new Animated.Value(0)).current;

  useEffect(() => {
    Animated.timing(entrance, { toValue: 1, duration: 520, useNativeDriver: true }).start();
  }, [entrance]);

  const onSwipeComplete = () => {
    if (phase !== 'swipe') return;
    setPhase('unfolding');
    Animated.timing(unfold, { toValue: 1, duration: 1000, useNativeDriver: true }).start();
  };

  const swipeBrandOpacity =
    phase === 'swipe'
      ? entrance
      : unfold.interpolate({ inputRange: [0, 0.35], outputRange: [1, 0], extrapolate: 'clamp' });

  const heroOpacity = unfold.interpolate({ inputRange: [0.12, 0.72], outputRange: [0, 1], extrapolate: 'clamp' });
  const heroScale = unfold.interpolate({ inputRange: [0.12, 0.72], outputRange: [0.76, 1], extrapolate: 'clamp' });
  const headerOpacity = unfold.interpolate({ inputRange: [0.32, 0.58], outputRange: [0, 1], extrapolate: 'clamp' });
  const footerOpacity = unfold.interpolate({ inputRange: [0.35, 1], outputRange: [0, 1], extrapolate: 'clamp' });
  const footerSlide = footerOpacity.interpolate({ inputRange: [0, 1], outputRange: [48, 0] });

  return (
    <View style={[styles.root, { paddingTop: insets.top }]}>
      {phase === 'unfolding' ? (
        <Animated.View style={[styles.compactHeader, { opacity: headerOpacity }]}>
          <BananiLandingBrand compact />
        </Animated.View>
      ) : null}

      <View style={styles.heroArea}>
        {phase === 'swipe' ? (
          <Animated.View style={[styles.brandCenter, { opacity: swipeBrandOpacity }]}>
            <BananiLandingBrand />
          </Animated.View>
        ) : null}
        {phase === 'unfolding' ? (
          <Animated.View style={[styles.heroImageWrap, { opacity: heroOpacity, transform: [{ scale: heroScale }] }]}>
            <Image source={{ uri: LANDING_HERO_IMAGE }} style={styles.heroImage} resizeMode="contain" />
          </Animated.View>
        ) : null}
      </View>

      {phase === 'unfolding' ? (
        <Animated.View
          style={[
            styles.footer,
            { paddingBottom: insets.bottom + 12, opacity: footerOpacity, transform: [{ translateY: footerSlide }] },
          ]}
        >
          <BananiFilledPillButton label="Create Account" onPress={() => router.push('/sign-up')} />
          <View style={{ height: 12 }} />
          <BananiOutlinePillButton label="Login" onPress={() => router.push('/sign-in')} />
          <Animated.Text style={[styles.terms, { opacity: footerOpacity }]}>
            By signing in you agree with our Terms of Service
          </Animated.Text>
        </Animated.View>
      ) : (
        <Animated.View style={{ opacity: entrance, paddingBottom: insets.bottom }}>
          <SwipeToStartControl enabled={launchReady} onComplete={onSwipeComplete} />
        </Animated.View>
      )}
    </View>
  );
}

const styles = StyleSheet.create({
  root: { flex: 1, backgroundColor: BananiOnboarding.background },
  compactHeader: { paddingHorizontal: 20, paddingTop: 8, paddingBottom: 4 },
  heroArea: { flex: 1, justifyContent: 'center', alignItems: 'center', overflow: 'hidden' },
  brandCenter: { alignItems: 'center' },
  heroImageWrap: { width: '100%', flex: 1, justifyContent: 'center', paddingHorizontal: 8 },
  heroImage: { width: '100%', height: '100%' },
  footer: { paddingHorizontal: 20 },
  terms: {
    marginTop: 18,
    textAlign: 'center',
    fontSize: 13,
    lineHeight: 18,
    color: BananiOnboarding.mutedForeground,
    paddingHorizontal: 8,
  },
});
