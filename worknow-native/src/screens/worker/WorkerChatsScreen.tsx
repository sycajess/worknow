import { useRouter } from 'expo-router';
import { LinearGradient } from 'expo-linear-gradient';
import { Pressable, ScrollView, StyleSheet, Text, View } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { useBackend } from '../../context/BackendContext';
import { BananiSwipeHire } from '../../theme/bananiSwipeHire';

/** Banani `WorkerChats.jsx` */
export function WorkerChatsScreen() {
  const insets = useSafeAreaInsets();
  const router = useRouter();
  const { conversations } = useBackend();

  return (
    <View style={[styles.root, { paddingTop: insets.top }]}>
      <View style={styles.header}>
        <Text style={styles.title}>Chats</Text>
        <Text style={styles.sub}>Matches and hiring conversations with employers</Text>
      </View>
      <ScrollView contentContainerStyle={{ paddingBottom: insets.bottom + 120 }}>
        <View style={styles.matchesSection}>
          <Text style={styles.matchesTitle}>New Matches ({conversations.length})</Text>
          <ScrollView horizontal showsHorizontalScrollIndicator={false} contentContainerStyle={styles.matchesRow}>
            {conversations.map((c) => (
              <Pressable key={c.id} style={styles.matchItem} onPress={() => router.push(`/chat/${c.id}`)}>
                <LinearGradient colors={[BananiSwipeHire.gold, '#b89514']} style={styles.matchRing}>
                  <View style={styles.matchAvatar} />
                </LinearGradient>
                <Text style={styles.matchName} numberOfLines={1}>Match</Text>
              </Pressable>
            ))}
          </ScrollView>
        </View>
        <Text style={styles.recentTitle}>Recent Messages</Text>
        {conversations.map((c, i) => (
          <Pressable key={c.id} style={[styles.conv, i === 0 && styles.convActive]} onPress={() => router.push(`/chat/${c.id}`)}>
            <View style={styles.convAvatar}>
              {i === 0 ? <View style={styles.online} /> : null}
            </View>
            <View style={styles.convBody}>
              <View style={styles.convTop}>
                <Text style={styles.convName}>Conversation</Text>
                <Text style={styles.convTime}>Now</Text>
              </View>
              <Text style={[styles.convMatch, i === 0 && styles.convMatchActive]}>Match</Text>
              <Text style={[styles.convPreview, i === 0 && styles.convPreviewActive]} numberOfLines={1}>
                {c.lastMessageText ?? 'Start chatting'}
              </Text>
            </View>
          </Pressable>
        ))}
        <View style={styles.emptyNote}>
          <Text style={styles.emptyNoteKicker}>Empty State Note</Text>
          <Text style={styles.emptyNoteText}>
            When you and an employer both swipe right on each other in Discover, your match and messages will show up here.
          </Text>
        </View>
      </ScrollView>
    </View>
  );
}

const styles = StyleSheet.create({
  root: { flex: 1, backgroundColor: BananiSwipeHire.background },
  header: {
    paddingHorizontal: 20,
    paddingVertical: 16,
    borderBottomWidth: 1,
    borderBottomColor: 'rgba(33, 38, 45, 0.8)',
  },
  title: { fontSize: 24, fontWeight: '800', color: BananiSwipeHire.foreground },
  sub: { fontSize: 12, color: BananiSwipeHire.mutedForeground, marginTop: 2 },
  matchesSection: { padding: 20, borderBottomWidth: 1, borderBottomColor: 'rgba(33, 38, 45, 0.4)' },
  matchesTitle: {
    fontSize: 12,
    fontWeight: '700',
    color: BananiSwipeHire.gold,
    textTransform: 'uppercase',
    letterSpacing: 1,
    marginBottom: 12,
  },
  matchesRow: { gap: 16 },
  matchItem: { alignItems: 'center', width: 65 },
  matchRing: { padding: 2, borderRadius: 28 },
  matchAvatar: {
    width: 52,
    height: 52,
    borderRadius: 26,
    backgroundColor: BananiSwipeHire.card,
    borderWidth: 2,
    borderColor: BananiSwipeHire.background,
  },
  matchName: { fontSize: 10, fontWeight: '600', color: BananiSwipeHire.foreground, marginTop: 6 },
  recentTitle: {
    fontSize: 12,
    fontWeight: '700',
    color: BananiSwipeHire.mutedForeground,
    textTransform: 'uppercase',
    letterSpacing: 1,
    paddingHorizontal: 20,
    paddingVertical: 12,
  },
  conv: { flexDirection: 'row', gap: 12, padding: 12, marginHorizontal: 8, borderRadius: 16 },
  convActive: {
    backgroundColor: BananiSwipeHire.card,
    borderWidth: 1,
    borderColor: 'rgba(33, 38, 45, 0.4)',
  },
  convAvatar: {
    width: 48,
    height: 48,
    borderRadius: 24,
    backgroundColor: BananiSwipeHire.background,
  },
  online: {
    position: 'absolute',
    bottom: 0,
    right: 0,
    width: 12,
    height: 12,
    borderRadius: 6,
    backgroundColor: BananiSwipeHire.green,
    borderWidth: 2,
    borderColor: BananiSwipeHire.card,
  },
  convBody: { flex: 1 },
  convTop: { flexDirection: 'row', justifyContent: 'space-between' },
  convName: { fontSize: 14, fontWeight: '700', color: BananiSwipeHire.foreground },
  convTime: { fontSize: 10, color: BananiSwipeHire.mutedForeground },
  convMatch: { fontSize: 12, color: BananiSwipeHire.mutedForeground, marginTop: 2 },
  convMatchActive: { color: BananiSwipeHire.gold, fontWeight: '600' },
  convPreview: { fontSize: 12, color: BananiSwipeHire.mutedForeground, marginTop: 4 },
  convPreviewActive: { color: 'rgba(240, 243, 246, 0.8)', fontWeight: '600' },
  emptyNote: {
    marginHorizontal: 20,
    marginTop: 24,
    padding: 20,
    borderRadius: 16,
    backgroundColor: 'rgba(22, 27, 34, 0.2)',
    borderTopWidth: 1,
    borderTopColor: 'rgba(33, 38, 45, 0.3)',
    alignItems: 'center',
  },
  emptyNoteKicker: {
    fontSize: 10,
    fontWeight: '700',
    color: BananiSwipeHire.mutedForeground,
    textTransform: 'uppercase',
    letterSpacing: 2,
    marginBottom: 6,
  },
  emptyNoteText: { fontSize: 12, color: BananiSwipeHire.mutedForeground, textAlign: 'center', lineHeight: 18 },
});
