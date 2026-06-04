import { ChevronsRight } from 'lucide-react-native';
import { useEffect, useRef, useState } from 'react';
import { Animated, PanResponder, Pressable, StyleSheet, Text, View } from 'react-native';
import { BananiOnboarding } from '../theme/bananiOnboarding';

const TRACK_H = 72;
const THUMB = 60;
const MAX_W = 320;

type Props = { enabled?: boolean; onComplete: () => void };

/** Flutter `SwipeToStartControl` — swipe pill to unfold landing. */
export function SwipeToStartControl({ enabled = true, onComplete }: Props) {
  const dragX = useRef(new Animated.Value(0)).current;
  const pulse = useRef(new Animated.Value(0.65)).current;
  const [maxDrag, setMaxDrag] = useState(200);
  const completed = useRef(false);

  useEffect(() => {
    const loop = Animated.loop(
      Animated.sequence([
        Animated.timing(pulse, { toValue: 1, duration: 500, useNativeDriver: true }),
        Animated.timing(pulse, { toValue: 0.65, duration: 500, useNativeDriver: true }),
      ]),
    );
    loop.start();
    return () => loop.stop();
  }, [pulse]);

  const pan = useRef(
    PanResponder.create({
      onMoveShouldSetPanResponder: (_, g) => enabled && Math.abs(g.dx) > 6,
      onPanResponderMove: (_, g) => {
        if (!enabled || completed.current) return;
        dragX.setValue(Math.max(0, Math.min(g.dx, maxDrag)));
      },
      onPanResponderRelease: (_, g) => {
        if (!enabled || completed.current) return;
        const progress = maxDrag > 0 ? g.dx / maxDrag : 0;
        if (progress >= 0.86 || (g.vx > 0.75 && progress > 0.5)) {
          completed.current = true;
          Animated.timing(dragX, { toValue: maxDrag, duration: 160, useNativeDriver: true }).start(
            onComplete,
          );
        } else {
          Animated.spring(dragX, { toValue: 0, useNativeDriver: true }).start();
        }
      },
    }),
  ).current;

  return (
    <View
      style={styles.wrap}
      onLayout={(e) => setMaxDrag(Math.max(0, e.nativeEvent.layout.width - THUMB - 12))}
    >
      <View style={styles.track} {...pan.panHandlers}>
        <Text style={styles.label}>SWIPE TO GET STARTED</Text>
        <Animated.View style={[styles.thumb, { transform: [{ translateX: dragX }], opacity: pulse }]}>
          <View style={styles.thumbInner}>
            <ChevronsRight size={24} color="#fff" />
          </View>
        </Animated.View>
        <Pressable style={styles.endIcon} onPress={enabled ? onComplete : undefined}>
          <ChevronsRight size={20} color="rgba(0, 240, 255, 0.4)" />
        </Pressable>
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  wrap: { width: '100%', maxWidth: MAX_W, alignSelf: 'center' },
  track: {
    height: TRACK_H,
    borderRadius: 999,
    backgroundColor: 'rgba(255,255,255,0.05)',
    borderWidth: 1,
    borderColor: 'rgba(255,255,255,0.2)',
    padding: 6,
    justifyContent: 'center',
  },
  label: {
    position: 'absolute',
    alignSelf: 'center',
    width: '100%',
    textAlign: 'center',
    fontSize: 12,
    fontWeight: '800',
    color: 'rgba(255,255,255,0.4)',
    letterSpacing: 2,
    paddingLeft: 40,
  },
  thumb: { zIndex: 2 },
  thumbInner: {
    width: THUMB,
    height: THUMB,
    borderRadius: THUMB / 2,
    backgroundColor: '#000',
    borderWidth: 1.5,
    borderColor: '#38bdf8',
    alignItems: 'center',
    justifyContent: 'center',
  },
  endIcon: {
    position: 'absolute',
    right: 6,
    width: THUMB,
    height: THUMB,
    alignItems: 'center',
    justifyContent: 'center',
  },
});
