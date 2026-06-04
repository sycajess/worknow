import { useState, type ComponentType } from 'react';
import { StyleSheet, View } from 'react-native';
import { EmployerNavBar, type EmployerTabId } from '../../src/components/EmployerNavBar';
import { EmployerChatScreen } from '../../src/screens/employer/EmployerChatScreen';
import { EmployerCompanyScreen } from '../../src/screens/employer/EmployerCompanyScreen';
import { EmployerJobsScreen } from '../../src/screens/employer/EmployerJobsScreen';
import { EmployerPayrollScreen } from '../../src/screens/employer/EmployerPayrollScreen';
import { EmployerTalentScreen } from '../../src/screens/employer/EmployerTalentScreen';
import { BananiSwipeHire } from '../../src/theme/bananiSwipeHire';

const SCREENS: Record<EmployerTabId, ComponentType> = {
  Talent: EmployerTalentScreen,
  Chat: EmployerChatScreen,
  Jobs: EmployerJobsScreen,
  Payroll: EmployerPayrollScreen,
  Company: EmployerCompanyScreen,
};

export default function EmployerHomeScreen() {
  const [tab, setTab] = useState<EmployerTabId>('Talent');
  const Screen = SCREENS[tab];

  return (
    <View style={styles.root}>
      <View style={styles.body}>
        <Screen />
      </View>
      <View style={styles.nav}>
        <EmployerNavBar activeTab={tab} onTabPress={setTab} />
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  root: { flex: 1, backgroundColor: BananiSwipeHire.background },
  body: { flex: 1 },
  nav: { position: 'absolute', left: 0, right: 0, bottom: 0 },
});
