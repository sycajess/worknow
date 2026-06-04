import { LinearGradient } from 'expo-linear-gradient';
import { ArrowRight, ChevronsRight, Sparkles } from 'lucide-react-native';
import { useRef } from 'react';
import { Animated, PanResponder, Pressable, StyleSheet, Text, View } from 'react-native';
import { MobileLayout } from '../../components/MobileLayout';
import { BananiOnboarding } from '../../theme/bananiOnboarding';

type Props = { onGetStarted: () => void };

/** Banani `MobileLandingSwipe.jsx` (UlzpRvXrPS_g) */
export function MobileLandingSwipeScreen({ onGetStarted }: Props) {
  const dragX = useRef(new Animated.Value(0)).current;
  const maxDrag = 200;

  const pan = useRef(
    PanResponder.create({
      onMoveShouldSetPanResponder: (_, g) => Math.abs(g.dx) > 8,
      onPanResponderMove: (_, g) => {
        dragX.setValue(Math.max(0, Math.min(g.dx, maxDrag)));
      },
      onPanResponderRelease: (_, g) => {
        if (g.dx > maxDrag * 0.65) {
          onGetStarted();
          dragX.setValue(0);
        } else {
          Animated.spring(dragX, { toValue: 0, useNativeDriver: true }).start();
        }
      },
    }),
  ).current;

  return (
    <MobileLayout>
      <View style={styles.root}>
        <View />
        <View style={styles.brand}>
          <LinearGradient
            colors={[BananiOnboarding.primary, BananiOnboarding.accentTeal]}
            start={{ x: 0, y: 1 }}
            end={{ x: 1, y: 0 }}
            style={styles.logo}
          >
            <Sparkles size={32} color="#fff" />
          </LinearGradient>
          <Text style={styles.title}>WorkNow</Text>
          <Text style={styles.tagline}>Swipe. Match. Work.</Text>
        </View>

        <View style={styles.track} {...pan.panHandlers}>
          <Text style={styles.trackLabel}>Swipe to Get Started</Text>
          <Animated.View style={[styles.thumb, { transform: [{ translateX: dragX }] }]}>
            <LinearGradient
              colors={['#2563eb', BananiOnboarding.accentTeal]}
              start={{ x: 0, y: 0.5 }}
              end={{ x: 1, y: 0.5 }}
              style={styles.thumbInner}
            >
              <ChevronsRight size={24} color="#fff" />
            </LinearGradient>
          </Animated.View>
          <Pressable style={styles.trackEnd} onPress={onGetStarted}>
            <ArrowRight size={20} color="rgba(0, 240, 255, 0.4)" />
          </Pressable>
        </View>
      </View>
    </MobileLayout>
  );
}

const styles = StyleSheet.create({
  root: { flex: 1, justifyContent: 'space-between', alignItems: 'center', paddingVertical: 24 },
  brand: { alignItems: 'center' },
  logo: {
    width: 64,
    height: 64,
    borderRadius: 16,
    alignItems: 'center',
    justifyContent: 'center',
    marginBottom: 16,
    borderWidth: 1,
    borderColor: 'rgba(255,255,255,0.1)',
  },
  title: { fontSize: 36, fontWeight: '900', color: '#fff' },
  tagline: {
    fontSize: 12,
    fontWeight: '700',
    color: BananiOnboarding.primary,
    textTransform: 'uppercase',
    letterSpacing: 2,
    marginTop: 4,
  },
  track: {
    width: '100%',
    maxWidth: 320,
    height: 72,
    borderRadius: 999,
    backgroundColor: 'rgba(255,255,255,0.05)',
    borderWidth: 1,
    borderColor: 'rgba(255,255,255,0.2)',
    flexDirection: 'row',
    alignItems: 'center',
    padding: 6,
    overflow: 'hidden',
  },
  trackLabel: {
    position: 'absolute',
    alignSelf: 'center',
    left: 0,
    right: 0,
    textAlign: 'center',
    fontSize: 12,
    fontWeight: '800',
    color: 'rgba(255,255,255,0.4)',
    textTransform: 'uppercase',
    letterSpacing: 2,
    paddingLeft: 48,
  },
  thumb: { zIndex: 2 },
  thumbInner: {
    width: 60,
    height: 60,
    borderRadius: 30,
    alignItems: 'center',
    justifyContent: 'center',
  },
  trackEnd: {
    position: 'absolute',
    right: 8,
    width: 60,
    height: 60,
    alignItems: 'center',
    justifyContent: 'center',
  },
});
