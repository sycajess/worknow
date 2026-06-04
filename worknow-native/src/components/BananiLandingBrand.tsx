import { LinearGradient } from 'expo-linear-gradient';
import { Sparkles } from 'lucide-react-native';
import { StyleSheet, Text, View } from 'react-native';
import { BananiOnboarding } from '../theme/bananiOnboarding';

export function BananiLandingBrand({ compact = false }: { compact?: boolean }) {
  const mark = compact ? 36 : 64;
  const icon = compact ? 18 : 32;
  const radius = compact ? 10 : 16;

  return (
    <View style={styles.wrap}>
      <LinearGradient
        colors={[BananiOnboarding.primary, BananiOnboarding.accentTeal]}
        start={{ x: 0, y: 1 }}
        end={{ x: 1, y: 0 }}
        style={[styles.mark, { width: mark, height: mark, borderRadius: radius }]}
      >
        <Sparkles size={icon} color="#fff" />
      </LinearGradient>
      <Text style={[styles.title, compact && styles.titleCompact]}>WorkNow</Text>
      <Text style={[styles.tag, compact && styles.tagCompact]}>SWIPE. MATCH. WORK.</Text>
    </View>
  );
}

const styles = StyleSheet.create({
  wrap: { alignItems: 'center' },
  mark: {
    alignItems: 'center',
    justifyContent: 'center',
    borderWidth: 1,
    borderColor: 'rgba(255,255,255,0.1)',
    marginBottom: 16,
  },
  title: { fontSize: 36, fontWeight: '900', color: '#fff', letterSpacing: -0.5 },
  titleCompact: { fontSize: 18 },
  tag: {
    fontSize: 12,
    fontWeight: '800',
    color: BananiOnboarding.accentTeal,
    letterSpacing: 3,
    marginTop: 4,
    textTransform: 'uppercase',
  },
  tagCompact: { fontSize: 10, letterSpacing: 2 },
});
