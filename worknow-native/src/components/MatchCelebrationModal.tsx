import { LinearGradient } from 'expo-linear-gradient';
import { Heart } from 'lucide-react-native';
import { Modal, Pressable, StyleSheet, Text, View } from 'react-native';
import { BananiOnboarding } from '../theme/bananiOnboarding';

type Props = {
  visible: boolean;
  onClose: () => void;
  onOpenChat?: () => void;
};

export function MatchCelebrationModal({ visible, onClose, onOpenChat }: Props) {
  return (
    <Modal visible={visible} transparent animationType="fade">
      <View style={styles.backdrop}>
        <View style={styles.card}>
          <LinearGradient colors={[BananiOnboarding.primary, BananiOnboarding.accentTeal]} style={styles.icon}>
            <Heart size={32} color="#fff" fill="#fff" />
          </LinearGradient>
          <Text style={styles.title}>It's a Match!</Text>
          <Text style={styles.sub}>You both liked each other. Chat is now unlocked.</Text>
          {onOpenChat ? (
            <Pressable onPress={onOpenChat}>
              <LinearGradient colors={[BananiOnboarding.primary, BananiOnboarding.primaryEnd]} style={styles.primary}>
                <Text style={styles.primaryText}>Open Chat</Text>
              </LinearGradient>
            </Pressable>
          ) : null}
          <Pressable onPress={onClose} style={styles.secondary}>
            <Text style={styles.secondaryText}>Keep Swiping</Text>
          </Pressable>
        </View>
      </View>
    </Modal>
  );
}

const styles = StyleSheet.create({
  backdrop: {
    flex: 1,
    backgroundColor: 'rgba(0,0,0,0.75)',
    justifyContent: 'center',
    padding: 24,
  },
  card: {
    backgroundColor: BananiOnboarding.carbonCard,
    borderRadius: 20,
    padding: 24,
    alignItems: 'center',
    borderWidth: 1,
    borderColor: BananiOnboarding.border,
  },
  icon: {
    width: 72,
    height: 72,
    borderRadius: 36,
    alignItems: 'center',
    justifyContent: 'center',
    marginBottom: 16,
  },
  title: { fontSize: 24, fontWeight: '900', color: '#fff' },
  sub: { fontSize: 14, color: BananiOnboarding.mutedForeground, textAlign: 'center', marginTop: 8, marginBottom: 20 },
  primary: { paddingHorizontal: 32, paddingVertical: 12, borderRadius: 999, marginBottom: 10 },
  primaryText: { color: '#fff', fontWeight: '800' },
  secondary: { padding: 8 },
  secondaryText: { color: BananiOnboarding.mutedForeground, fontWeight: '600' },
});
