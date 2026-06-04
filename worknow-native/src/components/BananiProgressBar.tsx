import { StyleSheet, View } from 'react-native';
import { BananiOnboarding } from '../theme/bananiOnboarding';

type Props = {
  /** Fill amount 0–100 for the single onboarding bar. */
  percent: number;
};

/** One continuous bar — fill advances as the user moves through onboarding. */
export function BananiProgressBar({ percent }: Props) {
  const clamped = Math.min(100, Math.max(0, percent));
  return (
    <View style={styles.track}>
      <View style={[styles.fill, { width: `${clamped}%` }]} />
    </View>
  );
}

const styles = StyleSheet.create({
  track: {
    height: 6,
    borderRadius: 3,
    backgroundColor: BananiOnboarding.muted,
    overflow: 'hidden',
    marginBottom: 24,
  },
  fill: {
    height: '100%',
    borderRadius: 3,
    backgroundColor: BananiOnboarding.primary,
  },
});
