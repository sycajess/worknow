import { Redirect } from 'expo-router';

/** Legacy route — Flutter uses single marketing landing with unfold animation. */
export default function LandingUnfoldRoute() {
  return <Redirect href="/landing" />;
}
