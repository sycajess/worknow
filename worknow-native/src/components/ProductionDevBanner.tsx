import { Pressable, StyleSheet, Text, View } from 'react-native';
import { useState } from 'react';
import { productionConfigSummary, isExpoGo, nativeFeatureHint } from '../config/runtimeCapabilities';
import { BananiSwipeHire } from '../theme/bananiSwipeHire';

/**
 * Compact banner for Expo Go / mock-data dev sessions.
 * Explains what needs a dev build or live env flags.
 */
export function ProductionDevBanner() {
  const [dismissed, setDismissed] = useState(false);
  const { mockData, expoGo, liveFirestore } = productionConfigSummary();

  if (dismissed || (!mockData && !expoGo)) return null;

  const lines: string[] = [];
  if (mockData) {
    lines.push('Mock data is ON. Set EXPO_PUBLIC_USE_MOCK_DATA=false for live Firestore.');
  }
  if (expoGo) {
    lines.push(nativeFeatureHint('google_sign_in'));
    lines.push(nativeFeatureHint('agora_rtc'));
  }

  return (
    <View style={styles.wrap}>
      <Text style={styles.title}>Development mode</Text>
      {lines.map((line) => (
        <Text key={line} style={styles.line}>
          • {line}
        </Text>
      ))}
      <Pressable onPress={() => setDismissed(true)}>
        <Text style={styles.dismiss}>Dismiss</Text>
      </Pressable>
    </View>
  );
}

const styles = StyleSheet.create({
  wrap: {
    marginHorizontal: 12,
    marginTop: 8,
    padding: 10,
    borderRadius: 10,
    backgroundColor: 'rgba(245, 158, 11, 0.12)',
    borderWidth: 1,
    borderColor: 'rgba(245, 158, 11, 0.35)',
    gap: 4,
  },
  title: { fontSize: 11, fontWeight: '800', color: '#fbbf24', textTransform: 'uppercase' },
  line: { fontSize: 10, color: BananiSwipeHire.mutedForeground, lineHeight: 14 },
  dismiss: { fontSize: 10, fontWeight: '700', color: BananiSwipeHire.foreground, marginTop: 4 },
});
