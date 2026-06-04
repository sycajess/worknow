import { LinearGradient } from 'expo-linear-gradient';
import {
  Briefcase,
  Building2,
  CreditCard,
  MessageSquare,
  Sparkles,
  type LucideIcon,
} from 'lucide-react-native';
import { Pressable, StyleSheet, Text, View } from 'react-native';
import { BananiSwipeHire } from '../theme/bananiSwipeHire';

export type EmployerTabId = 'Talent' | 'Chat' | 'Jobs' | 'Payroll' | 'Company';

const TABS: { id: EmployerTabId; label: string; Icon: LucideIcon }[] = [
  { id: 'Talent', label: 'Talent', Icon: Sparkles },
  { id: 'Chat', label: 'Chat', Icon: MessageSquare },
  { id: 'Jobs', label: 'Jobs', Icon: Briefcase },
  { id: 'Payroll', label: 'Payroll', Icon: CreditCard },
  { id: 'Company', label: 'Company', Icon: Building2 },
];

type Props = {
  activeTab: EmployerTabId;
  onTabPress: (tab: EmployerTabId) => void;
};

/** Banani `EmployerNavBar` — white dock, green active notch. */
export function EmployerNavBar({ activeTab, onTabPress }: Props) {
  return (
    <View style={styles.wrap}>
      <View style={styles.bar}>
        {TABS.map((tab) => {
          const isActive = tab.id === activeTab;
          const Icon = tab.Icon;
          return (
            <Pressable key={tab.id} style={styles.tabSlot} onPress={() => onTabPress(tab.id)}>
              {isActive ? (
                <View style={styles.activeWrap}>
                  <View style={styles.activeRing}>
                    <LinearGradient
                      colors={[BananiSwipeHire.green, '#0D9488']}
                      style={styles.activeInner}
                    >
                      <Icon size={20} color="#fff" strokeWidth={2.5} />
                    </LinearGradient>
                  </View>
                  <Text style={styles.activeLabel}>{tab.label}</Text>
                </View>
              ) : (
                <View style={styles.inactiveWrap}>
                  <Icon size={20} color="#6B7280" strokeWidth={2} opacity={0.75} />
                  <Text style={styles.inactiveLabel}>{tab.label}</Text>
                </View>
              )}
            </Pressable>
          );
        })}
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  wrap: { paddingTop: 24, paddingBottom: 16, paddingHorizontal: 16 },
  bar: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-around',
    height: 64,
    borderRadius: BananiSwipeHire.radiusFull,
    backgroundColor: '#FFFFFF',
    borderWidth: 1,
    borderColor: '#E5E7EB',
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 12 },
    shadowOpacity: 0.7,
    shadowRadius: 32,
    elevation: 16,
  },
  tabSlot: { flex: 1, alignItems: 'center', justifyContent: 'center', height: '100%' },
  activeWrap: { position: 'absolute', top: -32, alignItems: 'center' },
  activeRing: {
    width: 56,
    height: 56,
    borderRadius: 28,
    backgroundColor: '#000',
    borderWidth: 2,
    borderColor: BananiSwipeHire.green,
    alignItems: 'center',
    justifyContent: 'center',
    shadowColor: BananiSwipeHire.green,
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
    color: '#0D9488',
    textTransform: 'uppercase',
    letterSpacing: 1,
  },
  inactiveWrap: { alignItems: 'center', justifyContent: 'center', paddingTop: 4 },
  inactiveLabel: { marginTop: 4, fontSize: 10, fontWeight: '600', color: '#6B7280' },
});
