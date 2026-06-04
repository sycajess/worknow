import { ActivityIndicator, Pressable, StyleSheet, Text, View } from 'react-native';
import { BananiOnboarding } from '../theme/bananiOnboarding';

type Props = {
  label: string;
  onPress: () => void;
  loading?: boolean;
};

/** Matches Flutter [BananiGoogleAuthButton]. */
export function BananiGoogleAuthButton({ label, onPress, loading }: Props) {
  return (
    <Pressable
      style={[styles.btn, loading && styles.btnDisabled]}
      onPress={onPress}
      disabled={loading}
    >
      {loading ? (
        <ActivityIndicator color={BananiOnboarding.foreground} size="small" />
      ) : (
        <View style={styles.row}>
          <Text style={styles.gIcon}>G</Text>
          <Text style={styles.label}>{label}</Text>
        </View>
      )}
    </Pressable>
  );
}

const styles = StyleSheet.create({
  btn: {
    backgroundColor: BananiOnboarding.input,
    borderWidth: 1,
    borderColor: BananiOnboarding.border,
    borderRadius: BananiOnboarding.radiusMd,
    paddingVertical: 12,
    alignItems: 'center',
    justifyContent: 'center',
    minHeight: 44,
  },
  btnDisabled: { opacity: 0.7 },
  row: { flexDirection: 'row', alignItems: 'center', gap: 10 },
  gIcon: {
    fontSize: 16,
    fontWeight: '800',
    color: '#EA4335',
  },
  label: { fontSize: 12, fontWeight: '700', color: '#fff' },
});
