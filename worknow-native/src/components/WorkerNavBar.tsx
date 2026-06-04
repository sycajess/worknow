import { LinearGradient } from 'expo-linear-gradient';
import {
  Briefcase,
  Compass,
  Heart,
  MessageSquare,
  User,
  type LucideIcon,
} from 'lucide-react-native';
import { Pressable, StyleSheet, Text, View } from 'react-native';
import { BananiSwipeHire } from '../theme/bananiSwipeHire';

export type WorkerTabId = 'Likes' | 'Work' | 'Discover' | 'Chats' | 'Profile';

const TABS: { id: WorkerTabId; label: string; Icon: LucideIcon }[] = [
  { id: 'Likes', label: 'Likes', Icon: Heart },
  { id: 'Work', label: 'Work', Icon: Briefcase },
  { id: 'Discover', label: 'Discover', Icon: Compass },
  { id: 'Chats', label: 'Chats', Icon: MessageSquare },
  { id: 'Profile', label: 'Profile', Icon: User },
];

type Props = {
  activeTab: WorkerTabId;
  onTabPress: (tab: WorkerTabId) => void;
};

/** Banani `WorkerNavBar` — gold active tab with raised notch button. */
export function WorkerNavBar({ activeTab, onTabPress }: Props) {
  return (
    <View style={styles.wrap}>
      <LinearGradient
        colors={[BananiSwipeHire.card, BananiSwipeHire.background]}
        start={{ x: 0, y: 0.5 }}
        end={{ x: 1, y: 0.5 }}
        style={styles.bar}
      >
        {TABS.map((tab) => {
          const isActive = tab.id === activeTab;
          const Icon = tab.Icon;
          return (
            <Pressable
              key={tab.id}
              style={styles.tabSlot}
              onPress={() => onTabPress(tab.id)}
              accessibilityRole="button"
              accessibilityLabel={tab.label}
            >
              {isActive ? (
                <View style={styles.activeWrap}>
                  <View style={styles.activeRing}>
                    <LinearGradient
                      colors={[BananiSwipeHire.gold, BananiSwipeHire.goldDark]}
                      style={styles.activeInner}
                    >
                      <Icon size={20} color={BananiSwipeHire.goldForeground} strokeWidth={2.5} />
                    </LinearGradient>
                  </View>
                  <Text style={styles.activeLabel}>{tab.label}</Text>
                </View>
              ) : (
                <View style={styles.inactiveWrap}>
                  <Icon size={20} color={BananiSwipeHire.mutedForeground} strokeWidth={2} opacity={0.75} />
                  <Text style={styles.inactiveLabel}>{tab.label}</Text>
                </View>
              )}
            </Pressable>
          );
        })}
      </LinearGradient>
    </View>
  );
}

const styles = StyleSheet.create({
  wrap: {
    paddingTop: 24,
    paddingBottom: 16,
    paddingHorizontal: 16,
    backgroundColor: 'transparent',
  },
  bar: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-around',
    height: 64,
    borderRadius: BananiSwipeHire.radiusFull,
    borderWidth: 1,
    borderColor: 'rgba(33, 38, 45, 0.85)',
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 12 },
    shadowOpacity: 0.9,
    shadowRadius: 32,
    elevation: 16,
  },
  tabSlot: {
    flex: 1,
    alignItems: 'center',
    justifyContent: 'center',
    height: '100%',
  },
  activeWrap: {
    position: 'absolute',
    top: -32,
    alignItems: 'center',
  },
  activeRing: {
    width: 56,
    height: 56,
    borderRadius: 28,
    backgroundColor: '#000',
    borderWidth: 2,
    borderColor: BananiSwipeHire.gold,
    alignItems: 'center',
    justifyContent: 'center',
    shadowColor: BananiSwipeHire.gold,
    shadowOffset: { width: 0, height: 6 },
    shadowOpacity: 0.45,
    shadowRadius: 20,
    elevation: 12,
  },
  activeInner: {
    width: 44,
    height: 44,
    borderRadius: 22,
    alignItems: 'center',
    justifyContent: 'center',
    borderWidth: 1,
    borderColor: '#000',
  },
  activeLabel: {
    marginTop: 4,
    fontSize: 10,
    fontWeight: '800',
    color: BananiSwipeHire.gold,
    textTransform: 'uppercase',
    letterSpacing: 1,
  },
  inactiveWrap: {
    alignItems: 'center',
    justifyContent: 'center',
    paddingTop: 4,
  },
  inactiveLabel: {
    marginTop: 4,
    fontSize: 10,
    fontWeight: '600',
    color: 'rgba(139, 148, 158, 0.8)',
  },
});
