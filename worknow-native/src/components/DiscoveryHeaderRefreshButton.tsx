import { RefreshCw } from 'lucide-react-native';
import { ActivityIndicator, Pressable, StyleSheet } from 'react-native';
import { BananiSwipeHire } from '../theme/bananiSwipeHire';

type Props = {
  onPress: () => void;
  refreshing?: boolean;
};

export function DiscoveryHeaderRefreshButton({ onPress, refreshing = false }: Props) {
  return (
    <Pressable
      style={styles.btn}
      onPress={onPress}
      disabled={refreshing}
      accessibilityRole="button"
      accessibilityLabel="Refresh discovery feed"
    >
      {refreshing ? (
        <ActivityIndicator size="small" color={BananiSwipeHire.foreground} />
      ) : (
        <RefreshCw size={20} color={BananiSwipeHire.foreground} />
      )}
    </Pressable>
  );
}

const styles = StyleSheet.create({
  btn: {
    width: 40,
    height: 40,
    borderRadius: 20,
    backgroundColor: BananiSwipeHire.card,
    borderWidth: 1,
    borderColor: 'rgba(33, 38, 45, 0.8)',
    alignItems: 'center',
    justifyContent: 'center',
  },
});
