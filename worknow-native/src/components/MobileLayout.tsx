import { LinearGradient } from 'expo-linear-gradient';
import { ChevronLeft } from 'lucide-react-native';
import { ReactNode } from 'react';
import { Pressable, StyleSheet, Text, View } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { BananiOnboarding } from '../theme/bananiOnboarding';

type Props = {
  children: ReactNode;
  showBackButton?: boolean;
  onBack?: () => void;
};

/** Banani `MobileLayout` — gradient shell with optional back. */
export function MobileLayout({ children, showBackButton = false, onBack }: Props) {
  const insets = useSafeAreaInsets();

  return (
    <LinearGradient
      colors={[BananiOnboarding.background, BananiOnboarding.carbonCard]}
      style={[styles.root, { paddingTop: insets.top }]}
    >
      {showBackButton && onBack ? (
        <Pressable onPress={onBack} style={styles.back} hitSlop={12}>
          <ChevronLeft size={22} color={BananiOnboarding.mutedForeground} />
        </Pressable>
      ) : (
        <View style={styles.backSpacer} />
      )}
      <View style={[styles.content, { paddingBottom: insets.bottom + 16 }]}>{children}</View>
      <View style={styles.homeIndicator}>
        <View style={styles.pill} />
      </View>
    </LinearGradient>
  );
}

const styles = StyleSheet.create({
  root: { flex: 1 },
  back: { paddingHorizontal: 20, paddingVertical: 8 },
  backSpacer: { height: 8 },
  content: { flex: 1, paddingHorizontal: 20 },
  homeIndicator: { alignItems: 'center', paddingVertical: 8 },
  pill: {
    width: 128,
    height: 4,
    borderRadius: 2,
    backgroundColor: 'rgba(138, 143, 159, 0.3)',
  },
});
