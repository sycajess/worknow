import { SearchX } from 'lucide-react-native';
import { ActivityIndicator, StyleSheet, Text, View } from 'react-native';
import { BananiSwipeHire } from '../theme/bananiSwipeHire';

type Props = {
  loading?: boolean;
  title?: string;
  subtitle?: string;
};

/** Shown when the swipe deck is empty after an automatic refresh cycle. */
export function DiscoveryCaughtUp({
  loading = false,
  title = "You're all caught up!",
  subtitle = 'Check back later for new profiles. Use the refresh control above when you want to look again.',
}: Props) {
  if (loading) {
    return (
      <View style={styles.root}>
        <ActivityIndicator color={BananiSwipeHire.gold} />
        <Text style={styles.loadingText}>Looking for new profiles…</Text>
      </View>
    );
  }

  return (
    <View style={styles.root}>
      <View style={styles.iconWrap}>
        <SearchX size={44} color={BananiSwipeHire.gold} />
      </View>
      <Text style={styles.title}>{title}</Text>
      <Text style={styles.subtitle}>{subtitle}</Text>
    </View>
  );
}

const styles = StyleSheet.create({
  root: {
    flex: 1,
    justifyContent: 'center',
    alignItems: 'center',
    paddingHorizontal: 28,
    gap: 10,
  },
  iconWrap: {
    width: 100,
    height: 100,
    borderRadius: 50,
    backgroundColor: 'rgba(245, 197, 66, 0.1)',
    borderWidth: 1,
    borderColor: 'rgba(245, 197, 66, 0.2)',
    alignItems: 'center',
    justifyContent: 'center',
    marginBottom: 8,
  },
  title: {
    fontSize: 22,
    fontWeight: '800',
    color: BananiSwipeHire.foreground,
    textAlign: 'center',
  },
  subtitle: {
    fontSize: 14,
    color: BananiSwipeHire.mutedForeground,
    textAlign: 'center',
    lineHeight: 20,
  },
  loadingText: {
    fontSize: 14,
    color: BananiSwipeHire.mutedForeground,
    marginTop: 8,
  },
});
