import { useState, type ComponentType } from 'react';
import { StyleSheet, View } from 'react-native';
import { WorkerNavBar, type WorkerTabId } from '../../src/components/WorkerNavBar';
import { WorkerChatsScreen } from '../../src/screens/worker/WorkerChatsScreen';
import { WorkerDiscoverScreen } from '../../src/screens/worker/WorkerDiscoverScreen';
import { WorkerLikesScreen } from '../../src/screens/worker/WorkerLikesScreen';
import { WorkerProfileScreen } from '../../src/screens/worker/WorkerProfileScreen';
import { WorkerWorkScreen } from '../../src/screens/worker/WorkerWorkScreen';
import { BananiSwipeHire } from '../../src/theme/bananiSwipeHire';

const SCREENS: Record<WorkerTabId, ComponentType> = {
  Likes: WorkerLikesScreen,
  Work: WorkerWorkScreen,
  Discover: WorkerDiscoverScreen,
  Chats: WorkerChatsScreen,
  Profile: WorkerProfileScreen,
};

/** Worker shell — Banani tabs: Likes | Work | Discover | Chats | Profile */
export default function WorkerHomeScreen() {
  const [tab, setTab] = useState<WorkerTabId>('Discover');
  const Screen = SCREENS[tab];

  return (
    <View style={styles.root}>
      <View style={styles.body}>
        <Screen />
      </View>
      <View style={styles.nav}>
        <WorkerNavBar activeTab={tab} onTabPress={setTab} />
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  root: { flex: 1, backgroundColor: BananiSwipeHire.background },
  body: { flex: 1 },
  nav: { position: 'absolute', left: 0, right: 0, bottom: 0 },
});
