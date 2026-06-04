import { useRouter } from 'expo-router';
import { useState } from 'react';
import { Alert, Pressable, StyleSheet, Text, View } from 'react-native';
import { BananiButton } from '../src/components/BananiButton';
import { BananiGoogleAuthButton } from '../src/components/BananiGoogleAuthButton';
import { BananiInputField } from '../src/components/BananiInputField';
import { MobileLayout } from '../src/components/MobileLayout';
import { useAuth } from '../src/context/AuthContext';
import { BananiOnboarding } from '../src/theme/bananiOnboarding';
import { Check } from 'lucide-react-native';

export default function SignInScreen() {
  const router = useRouter();
  const { signIn, signInWithGoogle, resolvePostAuthRoute } = useAuth();
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [loading, setLoading] = useState(false);
  const [googleLoading, setGoogleLoading] = useState(false);

  const onSubmit = async () => {
    setLoading(true);
    try {
      await signIn(email, password);
      router.replace(await resolvePostAuthRoute());
    } catch (e) {
      Alert.alert('Sign in failed', e instanceof Error ? e.message : 'Try again.');
    } finally {
      setLoading(false);
    }
  };

  const onGoogle = async () => {
    setGoogleLoading(true);
    try {
      await signInWithGoogle();
      router.replace(await resolvePostAuthRoute());
    } catch (e) {
      const msg = e instanceof Error ? e.message : 'Try again.';
      if (!msg.toLowerCase().includes('cancel')) {
        Alert.alert('Google sign in failed', msg);
      }
    } finally {
      setGoogleLoading(false);
    }
  };

  return (
    <MobileLayout showBackButton onBack={() => router.back()}>
      <View style={styles.root}>
        <View>
          <Text style={styles.title}>Welcome Back</Text>
          <Text style={styles.sub}>
            Sign in to resume swiping for hospitality roles or matching candidates.
          </Text>
        </View>
        <View style={styles.form}>
          <BananiInputField label="Email Address" icon="mail" value={email} onChangeText={setEmail} autoCapitalize="none" keyboardType="email-address" placeholder="yourname@hospitality.com" />
          <BananiInputField label="Password" icon="lock" value={password} onChangeText={setPassword} secureTextEntry rightIcon="eye" placeholder="••••••••••••" />
          <View style={styles.row}>
            <View style={styles.checkRow}>
              <View style={styles.check}>
                <Check size={10} color={BananiOnboarding.primary} />
              </View>
              <Text style={styles.muted}>Remember me</Text>
            </View>
            <Text style={styles.muted}>Forgot password?</Text>
          </View>
        </View>
        <View style={styles.actions}>
          <BananiButton label={loading ? 'Please wait…' : 'Sign In'} onPress={onSubmit} />
          <View style={styles.divider}>
            <View style={styles.line} />
            <Text style={styles.dividerText}>or sign in with</Text>
            <View style={styles.line} />
          </View>
          <BananiGoogleAuthButton label="Continue with Google" onPress={onGoogle} loading={googleLoading} />
          <Pressable onPress={() => router.push('/sign-up')}>
            <Text style={styles.footer}>
              Don't have an account? <Text style={styles.link}>Create Account</Text>
            </Text>
          </Pressable>
        </View>
      </View>
    </MobileLayout>
  );
}

const styles = StyleSheet.create({
  root: { flex: 1, justifyContent: 'space-between', paddingVertical: 8 },
  title: { fontSize: 28, fontWeight: '900', color: '#fff' },
  sub: { fontSize: 12, color: BananiOnboarding.mutedForeground, marginTop: 6, lineHeight: 18 },
  form: { gap: 16 },
  row: { flexDirection: 'row', justifyContent: 'space-between', alignItems: 'center' },
  checkRow: { flexDirection: 'row', alignItems: 'center', gap: 8 },
  check: {
    width: 16,
    height: 16,
    borderRadius: 4,
    borderWidth: 1,
    borderColor: BananiOnboarding.primary,
    backgroundColor: 'rgba(255, 65, 108, 0.1)',
    alignItems: 'center',
    justifyContent: 'center',
  },
  muted: { fontSize: 12, color: BananiOnboarding.mutedForeground, fontWeight: '600' },
  actions: { gap: 12 },
  divider: { flexDirection: 'row', alignItems: 'center', gap: 12 },
  line: { flex: 1, height: 1, backgroundColor: BananiOnboarding.border },
  dividerText: { fontSize: 10, color: BananiOnboarding.mutedForeground, fontWeight: '700', textTransform: 'uppercase' },
  footer: { textAlign: 'center', fontSize: 12, color: BananiOnboarding.mutedForeground },
  link: { color: BananiOnboarding.primary, fontWeight: '700', textDecorationLine: 'underline' },
});
