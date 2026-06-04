import { LinearGradient } from 'expo-linear-gradient';
import { ArrowRight, type LucideIcon } from 'lucide-react-native';
import { Pressable, StyleSheet, Text, View } from 'react-native';
import { BananiOnboarding } from '../theme/bananiOnboarding';

type Props = {
  label: string;
  onPress?: () => void;
  iconRight?: boolean;
};

export function BananiButton({ label, onPress, iconRight }: Props) {
  return (
    <Pressable onPress={onPress} style={styles.wrap}>
      <LinearGradient
        colors={[BananiOnboarding.primary, BananiOnboarding.primaryEnd]}
        start={{ x: 0, y: 0.5 }}
        end={{ x: 1, y: 0.5 }}
        style={styles.btn}
      >
        <Text style={styles.text}>{label}</Text>
        {iconRight ? <ArrowRight size={16} color="#fff" /> : null}
      </LinearGradient>
    </Pressable>
  );
}

const styles = StyleSheet.create({
  wrap: { width: '100%' },
  btn: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'center',
    gap: 8,
    paddingVertical: 14,
    paddingHorizontal: 20,
    borderRadius: BananiOnboarding.radiusMd,
    shadowColor: BananiOnboarding.primary,
    shadowOpacity: 0.2,
    shadowRadius: 8,
    elevation: 4,
  },
  text: { color: '#fff', fontSize: 14, fontWeight: '700' },
});
