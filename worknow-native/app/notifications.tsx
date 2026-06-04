import { useRouter, type Href } from 'expo-router';
import { useEffect, useState } from 'react';
import { FlatList, Pressable, StyleSheet, Text, View } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { useAuth } from '../src/context/AuthContext';
import { subscribeInAppNotifications } from '../src/data/notifications';
import type { InAppNotification } from '../src/domain/types';
import { routeFromInAppNotification } from '../src/services/pushDeepLink';
import { BananiSwipeHire } from '../src/theme/bananiSwipeHire';

export default function NotificationsScreen() {
  const router = useRouter();
  const insets = useSafeAreaInsets();
  const { user } = useAuth();
  const [items, setItems] = useState<InAppNotification[]>([]);

  useEffect(() => {
    if (!user?.uid) return;
    return subscribeInAppNotifications(user.uid, setItems);
  }, [user?.uid]);

  const openNotification = (item: InAppNotification) => {
    const path = routeFromInAppNotification(item);
    router.push(path as Href);
  };

  return (
    <View style={[styles.root, { paddingTop: insets.top }]}>
      <View style={styles.header}>
        <Pressable onPress={() => router.back()}>
          <Text style={styles.back}>← Back</Text>
        </Pressable>
        <Text style={styles.title}>Notifications</Text>
      </View>
      <FlatList
        data={items}
        keyExtractor={(n) => n.id}
        contentContainerStyle={{ padding: 16, paddingBottom: insets.bottom + 24 }}
        renderItem={({ item }) => (
          <Pressable
            style={[styles.card, !item.read && styles.unread]}
            onPress={() => openNotification(item)}
          >
            <Text style={styles.cardTitle}>{item.title}</Text>
            <Text style={styles.cardBody}>{item.body}</Text>
          </Pressable>
        )}
        ListEmptyComponent={<Text style={styles.empty}>No notifications yet</Text>}
      />
    </View>
  );
}

const styles = StyleSheet.create({
  root: { flex: 1, backgroundColor: BananiSwipeHire.background },
  header: { padding: 16, borderBottomWidth: 1, borderBottomColor: BananiSwipeHire.border, gap: 8 },
  back: { color: BananiSwipeHire.mutedForeground },
  title: { fontSize: 22, fontWeight: '800', color: BananiSwipeHire.foreground },
  card: {
    backgroundColor: BananiSwipeHire.card,
    borderRadius: 12,
    padding: 14,
    marginBottom: 10,
    borderWidth: 1,
    borderColor: BananiSwipeHire.border,
  },
  unread: { borderColor: BananiSwipeHire.gold },
  cardTitle: { fontWeight: '700', color: BananiSwipeHire.foreground, fontSize: 14 },
  cardBody: { color: BananiSwipeHire.mutedForeground, fontSize: 12, marginTop: 4 },
  empty: { textAlign: 'center', color: BananiSwipeHire.mutedForeground, marginTop: 40 },
});
