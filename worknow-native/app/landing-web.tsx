import { useRouter } from 'expo-router';
import { LandingWebScreen } from '../src/screens/auth/LandingWebScreen';

export default function LandingWebRoute() {
  const router = useRouter();
  return (
    <LandingWebScreen
      onGetStarted={() => router.push('/sign-up')}
      onLogin={() => router.push('/sign-in')}
    />
  );
}
