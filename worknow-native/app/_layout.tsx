import { Inter_400Regular, Inter_600SemiBold, Inter_800ExtraBold, useFonts } from '@expo-google-fonts/inter';
import { Stack } from 'expo-router';
import * as SplashScreen from 'expo-splash-screen';
import { useEffect } from 'react';
import { ActivityIndicator, StyleSheet, View } from 'react-native';
import { SafeAreaProvider } from 'react-native-safe-area-context';
import { StatusBar } from 'expo-status-bar';
import { AuthProvider } from '../src/context/AuthContext';
import { BackendProvider } from '../src/context/BackendContext';
import { HospitalitySkillsProvider } from '../src/context/HospitalitySkillsContext';
import { OnboardingDraftProvider } from '../src/context/OnboardingDraftContext';
import { ProductionDevBanner } from '../src/components/ProductionDevBanner';
import { PushNotificationRouter } from '../src/components/PushNotificationRouter';
import { logProductionBackendMode } from '../src/config/productionCheck';
import { BananiSwipeHire } from '../src/theme/bananiSwipeHire';

logProductionBackendMode();
SplashScreen.preventAutoHideAsync();

export default function RootLayout() {
  const [fontsLoaded] = useFonts({
    Inter_400Regular,
    Inter_600SemiBold,
    Inter_800ExtraBold,
  });

  useEffect(() => {
    if (fontsLoaded) SplashScreen.hideAsync();
  }, [fontsLoaded]);

  if (!fontsLoaded) {
    return (
      <View style={{ flex: 1, backgroundColor: BananiSwipeHire.background, alignItems: 'center', justifyContent: 'center' }}>
        <ActivityIndicator color={BananiSwipeHire.gold} />
      </View>
    );
  }

  return (
    <SafeAreaProvider>
      <AuthProvider>
        <HospitalitySkillsProvider>
          <OnboardingDraftProvider>
            <BackendProvider>
              <PushNotificationRouter />
              <View style={styles.appShell}>
                <Stack
                  screenOptions={{
                    headerShown: false,
                    contentStyle: { backgroundColor: BananiSwipeHire.background },
                    animation: 'fade',
                  }}
                />
                <View style={styles.devBanner} pointerEvents="box-none">
                  <ProductionDevBanner />
                </View>
              </View>
              <StatusBar style="light" />
            </BackendProvider>
          </OnboardingDraftProvider>
        </HospitalitySkillsProvider>
      </AuthProvider>
    </SafeAreaProvider>
  );
}

const styles = StyleSheet.create({
  appShell: { flex: 1 },
  devBanner: {
    position: 'absolute',
    top: 48,
    left: 0,
    right: 0,
    zIndex: 50,
  },
});
