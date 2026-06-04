import { X } from 'lucide-react-native';
import { useEffect, useRef } from 'react';
import { Animated, Easing, Pressable, StyleSheet, Text, View } from 'react-native';
import { BananiImage } from './BananiImage';
import { BananiSwipeHire } from '../theme/bananiSwipeHire';

type Props = {
  visible: boolean;
  onClose: () => void;
  accent: 'gold' | 'green';
  badge: string;
  title: string;
  galleryTitle: string;
  requirementsTitle: string;
  requirements: string[];
  galleryUris?: string[];
};

/** Banani Discover / Talent detail sheet overlay. */
export function DetailOverlay({
  visible,
  onClose,
  accent,
  badge,
  title,
  galleryTitle,
  requirementsTitle,
  requirements,
  galleryUris = [],
}: Props) {
  const slideY = useRef(new Animated.Value(320)).current;
  const backdropOpacity = useRef(new Animated.Value(0)).current;

  useEffect(() => {
    if (!visible) return;
    slideY.setValue(320);
    backdropOpacity.setValue(0);
    Animated.parallel([
      Animated.timing(backdropOpacity, {
        toValue: 1,
        duration: 220,
        useNativeDriver: true,
      }),
      Animated.timing(slideY, {
        toValue: 0,
        duration: 380,
        easing: Easing.out(Easing.cubic),
        useNativeDriver: true,
      }),
    ]).start();
  }, [visible, slideY, backdropOpacity]);

  if (!visible) return null;

  const accentColor = accent === 'green' ? BananiSwipeHire.green : BananiSwipeHire.gold;
  const badgeText = accent === 'green' ? BananiSwipeHire.greenForeground : '#000';

  return (
    <View style={styles.wrap}>
      <Animated.View style={[styles.backdrop, { opacity: backdropOpacity }]}>
        <Pressable style={StyleSheet.absoluteFill} onPress={onClose} />
      </Animated.View>
      <Animated.View style={[styles.sheet, { transform: [{ translateY: slideY }] }]}>
        <View style={styles.head}>
          <View style={styles.headLeft}>
            <View style={[styles.badge, { backgroundColor: accentColor }]}>
              <Text style={[styles.badgeText, { color: badgeText }]}>{badge}</Text>
            </View>
            <Text style={styles.title}>{title}</Text>
          </View>
          <Pressable onPress={onClose} style={styles.close}>
            <X size={12} color="#9CA3AF" />
          </Pressable>
        </View>
        <Text style={styles.galleryLabel}>{galleryTitle}</Text>
        <View style={styles.gallery}>
          {galleryUris.map((uri, i) => (
            <View key={`${uri}-${i}`} style={styles.thumb}>
              <BananiImage uri={uri} style={StyleSheet.absoluteFill} />
            </View>
          ))}
        </View>
        <View style={styles.reqBox}>
          <Text style={[styles.reqTitle, { color: accentColor }]}>{requirementsTitle}</Text>
          {requirements.map((line) => (
            <Text key={line} style={styles.reqLine}>
              {line}
            </Text>
          ))}
        </View>
      </Animated.View>
    </View>
  );
}

const styles = StyleSheet.create({
  wrap: {
    ...StyleSheet.absoluteFill,
    justifyContent: 'flex-end',
    zIndex: 30,
    paddingHorizontal: 16,
    paddingBottom: 100,
  },
  backdrop: { ...StyleSheet.absoluteFill, backgroundColor: 'rgba(0,0,0,0.4)' },
  sheet: {
    backgroundColor: 'rgba(0,0,0,0.95)',
    borderWidth: 1,
    borderColor: 'rgba(255,255,255,0.1)',
    borderRadius: 24,
    padding: 16,
    gap: 14,
    shadowColor: '#000',
    shadowOffset: { width: 0, height: -8 },
    shadowOpacity: 0.9,
    shadowRadius: 32,
    elevation: 20,
  },
  head: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    paddingBottom: 8,
    borderBottomWidth: 1,
    borderBottomColor: 'rgba(255,255,255,0.1)',
  },
  headLeft: { flexDirection: 'row', alignItems: 'center', gap: 8, flex: 1 },
  badge: { paddingHorizontal: 8, paddingVertical: 2, borderRadius: 6 },
  badgeText: { fontSize: 12, fontWeight: '800', textTransform: 'uppercase' },
  title: { fontSize: 14, fontWeight: '700', color: '#fff' },
  close: {
    padding: 6,
    borderRadius: 999,
    backgroundColor: 'rgba(255,255,255,0.1)',
  },
  galleryLabel: {
    fontSize: 10,
    fontWeight: '700',
    color: BananiSwipeHire.mutedForeground,
    textTransform: 'uppercase',
    letterSpacing: 1,
  },
  gallery: { flexDirection: 'row', gap: 6 },
  thumb: {
    flex: 1,
    aspectRatio: 1,
    borderRadius: 8,
    overflow: 'hidden',
    backgroundColor: BananiSwipeHire.card,
  },
  reqBox: {
    backgroundColor: 'rgba(255,255,255,0.05)',
    borderWidth: 1,
    borderColor: 'rgba(255,255,255,0.1)',
    borderRadius: 12,
    padding: 10,
    gap: 4,
  },
  reqTitle: { fontSize: 12, fontWeight: '800' },
  reqLine: { fontSize: 12, color: '#D1D5DB', lineHeight: 16 },
});
