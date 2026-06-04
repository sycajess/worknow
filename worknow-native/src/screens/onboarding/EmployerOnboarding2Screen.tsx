import { useRouter } from 'expo-router';
import { useState } from 'react';
import { ActivityIndicator, Alert, Pressable, StyleSheet, Text, View } from 'react-native';
import { Shield } from 'lucide-react-native';
import { BananiButton } from '../../components/BananiButton';
import { BananiInputField } from '../../components/BananiInputField';
import { BananiProgressBar } from '../../components/BananiProgressBar';
import { MobileLayout } from '../../components/MobileLayout';
import { useAuth } from '../../context/AuthContext';
import { useBackend } from '../../context/BackendContext';
import { useOnboardingDraft } from '../../context/OnboardingDraftContext';
import { ONBOARDING_PROGRESS } from '../../lib/onboardingProgress';
import { pickAndUploadEmployerDocument } from '../../services/employerProfileMediaStorage';
import { BananiOnboarding } from '../../theme/bananiOnboarding';

export function EmployerOnboarding2Screen() {
  const router = useRouter();
  const { completeOnboarding, user } = useAuth();
  const { persistEmployerProfile } = useBackend();
  const { employer, setEmployer, persistEmployerDraft } = useOnboardingDraft();
  const [uploading, setUploading] = useState(false);

  const docName = employer.documents?.[0]?.name;

  const onUploadDoc = async () => {
    if (!user?.uid) {
      Alert.alert('Sign in required', 'Please sign in before uploading documents.');
      return;
    }
    setUploading(true);
    try {
      const docMeta = await pickAndUploadEmployerDocument({ uid: user.uid });
      setEmployer({ documents: [docMeta] });
      await persistEmployerDraft();
    } catch (e) {
      if (e instanceof Error && e.message === 'cancelled') return;
      Alert.alert('Upload failed', 'Please try again.');
    } finally {
      setUploading(false);
    }
  };

  const onFinish = async () => {
    await persistEmployerProfile({
      companyName: employer.companyName.trim(),
      location: employer.location.trim(),
      description: employer.description.trim(),
      contactName: employer.contactName.trim(),
      contactEmail: employer.contactEmail.trim() || (user?.email ?? ''),
      contactPhone: employer.contactPhone.trim(),
      logoUrl: employer.logoUrl ?? null,
      documents: employer.documents ?? [],
    });
    await persistEmployerDraft();
    await completeOnboarding();
    router.replace('/employer/home');
  };

  return (
    <MobileLayout showBackButton onBack={() => router.back()}>
      <View style={styles.root}>
        <BananiProgressBar percent={ONBOARDING_PROGRESS.employerFinish} />
        <View>
          <Text style={styles.title}>Contact & Verification</Text>
          <Text style={styles.sub}>Provide hiring details for scheduling matches and verifying accounts.</Text>
        </View>
        <View style={styles.form}>
          <BananiInputField
            label="Contact Person Name"
            value={employer.contactName}
            onChangeText={(contactName) => setEmployer({ contactName })}
          />
          <BananiInputField
            label="Contact Email"
            value={employer.contactEmail}
            onChangeText={(contactEmail) => setEmployer({ contactEmail })}
            keyboardType="email-address"
            autoCapitalize="none"
          />
          <BananiInputField
            label="Contact Phone Number (Required)"
            value={employer.contactPhone}
            onChangeText={(contactPhone) => setEmployer({ contactPhone })}
            placeholder="+44 7123 456789"
            keyboardType="phone-pad"
          />
          <Text style={styles.label}>Company Documents (Optional)</Text>
          <View style={styles.verify}>
            <Shield size={20} color={BananiOnboarding.mutedForeground} />
            <View style={styles.verifyText}>
              <Text style={styles.verifyTitle}>Account Verification</Text>
              <Text style={styles.verifySub}>
                {docName ?? 'Business license or liability insurance (PDF)'}
              </Text>
            </View>
            <Pressable style={styles.uploadBtn} onPress={() => void onUploadDoc()} disabled={uploading}>
              {uploading ? (
                <ActivityIndicator size="small" color={BananiOnboarding.primary} />
              ) : (
                <Text style={styles.uploadBtnText}>{docName ? 'Replace' : 'Upload'}</Text>
              )}
            </Pressable>
          </View>
        </View>
        <BananiButton label="Finish" onPress={() => void onFinish()} />
      </View>
    </MobileLayout>
  );
}

const styles = StyleSheet.create({
  root: { flex: 1, justifyContent: 'space-between', paddingVertical: 8 },
  title: { fontSize: 26, fontWeight: '900', color: '#fff' },
  sub: { fontSize: 12, color: BananiOnboarding.mutedForeground, marginTop: 6, lineHeight: 18 },
  form: { gap: 18 },
  label: {
    fontSize: 12,
    fontWeight: '600',
    color: BananiOnboarding.mutedForeground,
    textTransform: 'uppercase',
    letterSpacing: 1,
  },
  verify: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 12,
    backgroundColor: 'rgba(21, 23, 30, 0.5)',
    borderWidth: 1,
    borderColor: BananiOnboarding.border,
    borderRadius: BananiOnboarding.radiusMd,
    padding: 14,
  },
  verifyText: { flex: 1 },
  verifyTitle: { fontSize: 12, fontWeight: '700', color: '#fff' },
  verifySub: { fontSize: 10, color: BananiOnboarding.mutedForeground, marginTop: 2 },
  uploadBtn: {
    backgroundColor: 'rgba(255, 65, 108, 0.1)',
    borderWidth: 1,
    borderColor: 'rgba(255, 65, 108, 0.2)',
    paddingHorizontal: 12,
    paddingVertical: 6,
    borderRadius: BananiOnboarding.radiusMd,
    minWidth: 72,
    alignItems: 'center',
  },
  uploadBtnText: { fontSize: 12, fontWeight: '700', color: BananiOnboarding.primary },
});
