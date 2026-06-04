import { LinearGradient } from 'expo-linear-gradient';
import { Pressable, StyleSheet, Text } from 'react-native';
import { BananiOnboarding } from '../theme/bananiOnboarding';

export function BananiFilledPillButton({ label, onPress }: { label: string; onPress: () => void }) {
  return (
    <Pressable onPress={onPress} style={styles.fillWrap}>
      <LinearGradient colors={[BananiOnboarding.primary, BananiOnboarding.primaryEnd]} style={styles.fill}>
        <Text style={styles.fillText}>{label}</Text>
      </LinearGradient>
    </Pressable>
  );
}

export function BananiOutlinePillButton({ label, onPress }: { label: string; onPress: () => void }) {
  return (
    <Pressable onPress={onPress} style={styles.outline}>
      <Text style={styles.outlineText}>{label}</Text>
    </Pressable>
  );
}

const styles = StyleSheet.create({
  fillWrap: { width: '100%' },
  fill: {
    paddingVertical: 14,
    borderRadius: 999,
    alignItems: 'center',
  },
  fillText: { color: '#fff', fontSize: 16, fontWeight: '700' },
  outline: {
    width: '100%',
    paddingVertical: 14,
    borderRadius: 999,
    borderWidth: 1,
    borderColor: BananiOnboarding.border,
    alignItems: 'center',
    backgroundColor: BananiOnboarding.input,
  },
  outlineText: { color: BananiOnboarding.foreground, fontSize: 16, fontWeight: '700' },
});
