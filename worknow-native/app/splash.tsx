import { useRouter } from 'expo-router';
import { useEffect } from 'react';
import { ActivityIndicator, View } from 'react-native';
import { SplashScreen } from '../src/screens/auth/SplashScreen';
import { useAuth } from '../src/context/AuthContext';
import { BananiSwipeHire } from '../src/theme/bananiSwipeHire';

export default function SplashRoute() {
  const router = useRouter();
  const { user, initializing, sessionReady, resolvePostAuthRoute } = useAuth();

  useEffect(() => {
    if (initializing || !sessionReady) return;
    let cancelled = false;
    const t = setTimeout(async () => {
      const route = await resolvePostAuthRoute();
      if (!cancelled) router.replace(route);
    }, 2200);
    return () => {
      cancelled = true;
      clearTimeout(t);
    };
  }, [user, initializing, sessionReady, resolvePostAuthRoute, router]);

  if (initializing || !sessionReady) {
    return (
      <View style={{ flex: 1, backgroundColor: BananiSwipeHire.background, alignItems: 'center', justifyContent: 'center' }}>
        <ActivityIndicator color={BananiSwipeHire.gold} />
      </View>
    );
  }

  return <SplashScreen />;
}
