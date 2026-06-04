import { LinearGradient } from 'expo-linear-gradient';
import {
  Briefcase,
  Heart,
  Info,
  MapPin,
  RotateCcw,
  Star,
  X,
  Zap,
} from 'lucide-react-native';
import { Animated, Pressable, StyleSheet, Text, View } from 'react-native';
import { BananiImage } from './BananiImage';
import { useBananiCardEnter, useBananiLivePulse } from '../lib/bananiMotion';
import { BananiSwipeHire } from '../theme/bananiSwipeHire';

type Props = {
  title?: string;
  subtitle?: string;
  location?: string;
  pay?: string;
  tags?: string[];
  isEmployerFlow?: boolean;
  statusInfo?: string;
  onInfoPress?: () => void;
  imageUri?: string;
  onPass?: () => void;
  onLike?: () => void;
  onRewind?: () => void;
  onBoostPress?: () => void;
  ratingLabel?: string | null;
  onReviewsPress?: () => void;
  /** Change when deck advances to replay Banani enter animation. */
  animationKey?: string;
};

/** Banani `SwipeCard` (latest SwipeHire export). */
export function SwipeCard({
  title = 'Senior Barista',
  subtitle = 'Artisanal Coffee Lab • 4.2★',
  location = 'SOMA, San Francisco • 1.5 mi',
  pay = '$25.00/hr',
  tags = ['Immediate Shift', 'Free Meals', 'Tips Shared'],
  isEmployerFlow = false,
  statusInfo = 'Hiring Now',
  onInfoPress,
  imageUri,
  onPass,
  onLike,
  onRewind,
  onBoostPress,
  ratingLabel,
  onReviewsPress,
  animationKey,
}: Props) {
  const accent = isEmployerFlow ? BananiSwipeHire.green : BananiSwipeHire.gold;
  const { opacity, translateY } = useBananiCardEnter(animationKey ?? title);
  const livePulse = useBananiLivePulse();

  return (
    <Animated.View style={[styles.card, { opacity, transform: [{ translateY }] }]}>
      {imageUri ? <BananiImage uri={imageUri} style={StyleSheet.absoluteFill} /> : null}
      <LinearGradient colors={['#1a2035', '#0d1117', '#000']} style={[StyleSheet.absoluteFill, { opacity: imageUri ? 0.55 : 1 }]} />
      <LinearGradient colors={['transparent', 'rgba(0,0,0,0.75)', '#000']} style={styles.overlay} />

      <View style={styles.topRow}>
        <View style={styles.livePill}>
          <Animated.View style={[styles.liveDot, { transform: [{ scale: livePulse }] }]} />
          <Text style={styles.liveText}>{statusInfo}</Text>
        </View>
        <View style={[styles.payPill, { backgroundColor: accent }]}>
          <Text style={[styles.payText, { color: isEmployerFlow ? '#fff' : '#000' }]}>{pay}</Text>
        </View>
      </View>

      <View style={styles.content}>
        <View style={styles.infoBar}>
          <View style={styles.infoText}>
            <Text style={styles.title} numberOfLines={1}>{title}</Text>
            <View style={styles.subRow}>
              <Briefcase size={12} color={accent} />
              <Text style={styles.subtitle} numberOfLines={1}>
                {subtitle}
                {ratingLabel ? ` · ${ratingLabel}★` : ''}
              </Text>
            </View>
            <View style={styles.subRow}>
              <MapPin size={11} color={accent} />
              <Text style={styles.location}>{location}</Text>
            </View>
          </View>
          <Pressable style={styles.infoBtn} onPress={onInfoPress}>
            <Info size={18} color="#fff" />
          </Pressable>
        </View>
        <View style={styles.tags}>
          {tags.slice(0, 3).map((tag) => (
            <View key={tag} style={styles.tag}>
              <Text style={styles.tagText}>{tag}</Text>
            </View>
          ))}
        </View>
        <View style={styles.actions}>
          <ActionIcon Icon={RotateCcw} color="#f59e0b" onPress={onRewind} />
          <ActionIcon Icon={X} color="#ef4444" size={22} large onPress={onPass} />
          <ActionIcon Icon={Zap} color="#a855f7" onPress={onBoostPress ?? onInfoPress} />
          <ActionIcon Icon={Heart} color={accent} size={22} large fill onPress={onLike} />
          <ActionIcon Icon={Star} color="#60a5fa" onPress={onReviewsPress ?? onInfoPress} />
        </View>
      </View>
    </Animated.View>
  );
}

function ActionIcon({
  Icon,
  color,
  size = 16,
  large,
  fill,
  onPress,
}: {
  Icon: typeof Heart;
  color: string;
  size?: number;
  large?: boolean;
  fill?: boolean;
  onPress?: () => void;
}) {
  const dim = large ? 48 : 36;
  return (
    <Pressable onPress={onPress} style={[styles.actionBtn, { width: dim, height: dim, borderColor: color }]}>
      <Icon size={size} color={color} fill={fill ? color : 'transparent'} />
    </Pressable>
  );
}

const styles = StyleSheet.create({
  card: {
    flex: 1,
    maxHeight: 530,
    borderRadius: 24,
    overflow: 'hidden',
    borderWidth: 1,
    borderColor: 'rgba(255,255,255,0.1)',
  },
  overlay: { ...StyleSheet.absoluteFill },
  topRow: {
    position: 'absolute',
    top: 16,
    left: 16,
    right: 16,
    flexDirection: 'row',
    justifyContent: 'space-between',
    zIndex: 2,
  },
  livePill: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 6,
    backgroundColor: 'rgba(0,0,0,0.6)',
    paddingHorizontal: 10,
    paddingVertical: 4,
    borderRadius: 999,
    borderWidth: 1,
    borderColor: 'rgba(255,255,255,0.1)',
  },
  liveDot: { width: 8, height: 8, borderRadius: 4, backgroundColor: BananiSwipeHire.green },
  liveText: { fontSize: 10, fontWeight: '800', color: '#D1D5DB' },
  payPill: { paddingHorizontal: 10, paddingVertical: 4, borderRadius: 6 },
  payText: { fontSize: 11, fontWeight: '800' },
  content: { flex: 1, justifyContent: 'flex-end', padding: 20, gap: 12, zIndex: 1 },
  infoBar: {
    flexDirection: 'row',
    alignItems: 'flex-end',
    backgroundColor: 'rgba(0,0,0,0.6)',
    padding: 14,
    borderRadius: 16,
    borderWidth: 1,
    borderColor: 'rgba(255,255,255,0.1)',
    gap: 8,
  },
  infoText: { flex: 1, gap: 4 },
  title: { fontSize: 18, fontWeight: '800', color: '#fff' },
  subRow: { flexDirection: 'row', alignItems: 'center', gap: 6 },
  subtitle: { fontSize: 12, color: '#D1D5DB', fontWeight: '700', flex: 1 },
  location: { fontSize: 11, color: '#9CA3AF' },
  infoBtn: {
    width: 36,
    height: 36,
    borderRadius: 18,
    backgroundColor: 'rgba(255,255,255,0.1)',
    borderWidth: 1,
    borderColor: 'rgba(255,255,255,0.2)',
    alignItems: 'center',
    justifyContent: 'center',
  },
  tags: { flexDirection: 'row', flexWrap: 'wrap', gap: 6 },
  tag: {
    backgroundColor: 'rgba(0,0,0,0.8)',
    paddingHorizontal: 10,
    paddingVertical: 4,
    borderRadius: 999,
    borderWidth: 1,
    borderColor: 'rgba(255,255,255,0.1)',
  },
  tagText: { fontSize: 10, fontWeight: '700', color: '#fff' },
  actions: {
    flexDirection: 'row',
    justifyContent: 'center',
    alignItems: 'center',
    gap: 12,
    paddingTop: 4,
  },
  actionBtn: {
    borderRadius: 999,
    backgroundColor: 'rgba(0,0,0,0.85)',
    borderWidth: 1.5,
    alignItems: 'center',
    justifyContent: 'center',
  },
});
