import { useEffect, useRef } from 'react';
import { Animated, Easing } from 'react-native';

/** Banani-style card entrance (fade + slide up) when deck index changes. */
export function useBananiCardEnter(triggerKey: string | number | undefined) {
  const opacity = useRef(new Animated.Value(0)).current;
  const translateY = useRef(new Animated.Value(28)).current;

  useEffect(() => {
    opacity.setValue(0);
    translateY.setValue(28);
    Animated.parallel([
      Animated.timing(opacity, {
        toValue: 1,
        duration: 340,
        easing: Easing.out(Easing.cubic),
        useNativeDriver: true,
      }),
      Animated.timing(translateY, {
        toValue: 0,
        duration: 340,
        easing: Easing.out(Easing.cubic),
        useNativeDriver: true,
      }),
    ]).start();
  }, [triggerKey, opacity, translateY]);

  return { opacity, translateY };
}

/** Subtle live-status pulse (Banani swipe card pill). */
export function useBananiLivePulse(active = true) {
  const scale = useRef(new Animated.Value(1)).current;

  useEffect(() => {
    if (!active) return;
    const loop = Animated.loop(
      Animated.sequence([
        Animated.timing(scale, { toValue: 1.12, duration: 700, useNativeDriver: true }),
        Animated.timing(scale, { toValue: 1, duration: 700, useNativeDriver: true }),
      ]),
    );
    loop.start();
    return () => loop.stop();
  }, [active, scale]);

  return scale;
}
