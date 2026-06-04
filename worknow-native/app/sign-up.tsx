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

export default function SignUpScreen() {
  const router = useRouter();
  const { signUp, signInWithGoogle, resolvePostAuthRoute } = useAuth();
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [loading, setLoading] = useState(false);
  const [googleLoading, setGoogleLoading] = useState(false);

  const onSubmit = async () => {
    setLoading(true);
    try {
      await signUp(email, password);
      router.replace(await resolvePostAuthRoute());
    } catch (e) {
      Alert.alert('Sign up failed', e instanceof Error ? e.message : 'Try again.');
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
        Alert.alert('Google sign up failed', msg);
      }
    } finally {
      setGoogleLoading(false);
    }
  };

  return (
    <MobileLayout showBackButton onBack={() => router.back()}>
      <View style={styles.root}>
        <View>
          <Text style={styles.kicker}>Get Started</Text>
          <Text style={styles.title}>Create Your Profile</Text>
          <Text style={styles.sub}>Join the fastest matching hospitality platform today.</Text>
        </View>
        <View style={styles.form}>
          <View style={styles.grid}>
            <View style={styles.gridCell}>
              <BananiInputField label="First Name" icon="user" placeholder="Alex" />
            </View>
            <View style={styles.gridCell}>
              <BananiInputField label="Middle Name (Optional)" icon="user" placeholder="Lee" />
            </View>
          </View>
          <BananiInputField label="Last Name" icon="user" placeholder="Johnson" />
          <BananiInputField label="Email address" icon="mail" value={email} onChangeText={setEmail} autoCapitalize="none" keyboardType="email-address" placeholder="alex@example.com" />
          <BananiInputField label="Password" icon="lock" value={password} onChangeText={setPassword} secureTextEntry rightIcon="eye" placeholder="Min 8 characters" />
          <View style={styles.terms}>
            <View style={styles.check}>
              <Check size={10} color={BananiOnboarding.primary} />
            </View>
            <Text style={styles.termsText}>
              I agree to the WorkNow terms of service, cookies policies, and mandatory pay transparent disclosures.
            </Text>
          </View>
        </View>
        <View style={styles.actions}>
          <BananiButton label={loading ? 'Please wait…' : 'Create Account'} onPress={onSubmit} iconRight />
          <View style={styles.divider}>
            <View style={styles.line} />
            <Text style={styles.dividerText}>or register with</Text>
            <View style={styles.line} />
          </View>
          <BananiGoogleAuthButton label="Sign Up with Google" onPress={onGoogle} loading={googleLoading} />
          <Pressable onPress={() => router.push('/sign-in')}>
            <Text style={styles.footer}>
              Already registered? <Text style={styles.link}>Log In</Text>
            </Text>
          </Pressable>
        </View>
      </View>
    </MobileLayout>
  );
}

const styles = StyleSheet.create({
  root: { flex: 1, justifyContent: 'space-between', paddingVertical: 8 },
  kicker: { fontSize: 12, fontWeight: '700', color: BananiOnboarding.accentTeal, textTransform: 'uppercase', letterSpacing: 2 },
  title: { fontSize: 26, fontWeight: '900', color: '#fff', marginTop: 2 },
  sub: { fontSize: 12, color: BananiOnboarding.mutedForeground, marginTop: 4 },
  form: { gap: 14 },
  grid: { flexDirection: 'row', gap: 12 },
  gridCell: { flex: 1 },
  terms: {
    flexDirection: 'row',
    gap: 10,
    backgroundColor: 'rgba(21, 23, 30, 0.3)',
    padding: 10,
    borderRadius: BananiOnboarding.radiusMd,
    borderWidth: 1,
    borderColor: 'rgba(31, 33, 42, 0.4)',
  },
  check: {
    width: 16,
    height: 16,
    borderRadius: 4,
    borderWidth: 1,
    borderColor: BananiOnboarding.primary,
    backgroundColor: 'rgba(255, 65, 108, 0.1)',
    alignItems: 'center',
    justifyContent: 'center',
    marginTop: 2,
  },
  termsText: { flex: 1, fontSize: 10, color: BananiOnboarding.mutedForeground, lineHeight: 15 },
  actions: { gap: 12 },
  divider: { flexDirection: 'row', alignItems: 'center', gap: 12 },
  line: { flex: 1, height: 1, backgroundColor: BananiOnboarding.border },
  dividerText: { fontSize: 10, color: BananiOnboarding.mutedForeground, fontWeight: '700', textTransform: 'uppercase' },
  google: {
    backgroundColor: BananiOnboarding.input,
    borderWidth: 1,
    borderColor: BananiOnboarding.border,
    borderRadius: BananiOnboarding.radiusMd,
    paddingVertical: 10,
    alignItems: 'center',
  },
  googleText: { color: '#fff', fontSize: 12, fontWeight: '600' },
  footer: { textAlign: 'center', fontSize: 12, color: BananiOnboarding.mutedForeground },
  link: { color: BananiOnboarding.primary, fontWeight: '700', textDecorationLine: 'underline' },
});
