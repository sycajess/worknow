import { Redirect } from 'expo-router';
import { Platform } from 'react-native';
import { AdminDashboardScreen } from '../src/screens/admin/AdminDashboardScreen';

/** Flutter parity: /admin is web-only (NavigationRail desktop layout). */
export default function AdminRoute() {
  if (Platform.OS !== 'web') {
    return <Redirect href="/landing" />;
  }
  return <AdminDashboardScreen />;
}
