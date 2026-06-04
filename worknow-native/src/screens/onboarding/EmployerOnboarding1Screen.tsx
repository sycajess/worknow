import { useRouter } from 'expo-router';
import { useState } from 'react';
import { ActivityIndicator, Alert, Pressable, StyleSheet, Text, TextInput, View } from 'react-native';
import { Upload } from 'lucide-react-native';
import { BananiButton } from '../../components/BananiButton';
import { BananiImage } from '../../components/BananiImage';
import { BananiInputField } from '../../components/BananiInputField';
import { BananiProgressBar } from '../../components/BananiProgressBar';
import { MobileLayout } from '../../components/MobileLayout';
import { useAuth } from '../../context/AuthContext';
import { useOnboardingDraft } from '../../context/OnboardingDraftContext';
import { ONBOARDING_PROGRESS } from '../../lib/onboardingProgress';
import { PLACEHOLDER_IMAGES } from '../../lib/placeholders';
import { pickAndUploadEmployerLogo } from '../../services/employerProfileMediaStorage';
import { BananiOnboarding } from '../../theme/bananiOnboarding';

export function EmployerOnboarding1Screen() {
  const router = useRouter();
  const { user } = useAuth();
  const { employer, setEmployer, persistEmployerDraft } = useOnboardingDraft();
  const [uploading, setUploading] = useState(false);

  const logoUri = employer.logoUrl ?? PLACEHOLDER_IMAGES.company;

  const onUploadLogo = async () => {
    if (!user?.uid) {
      Alert.alert('Sign in required', 'Please sign in before uploading a logo.');
      return;
    }
    setUploading(true);
    try {
      const url = await pickAndUploadEmployerLogo({ uid: user.uid });
      setEmployer({ logoUrl: url });
      await persistEmployerDraft();
    } catch (e) {
      if (e instanceof Error && e.message === 'cancelled') return;
      Alert.alert('Upload failed', 'Please try again.');
    } finally {
      setUploading(false);
    }
  };

  return (
    <MobileLayout showBackButton onBack={() => router.back()}>
      <View style={styles.root}>
        <BananiProgressBar percent={ONBOARDING_PROGRESS.employer1} />
        <View>
          <Text style={styles.title}>Company Profile</Text>
          <Text style={styles.sub}>Let candidates learn about your hospitality establishment.</Text>
        </View>
        <View style={styles.form}>
          <Text style={styles.label}>Company Logo (Optional)</Text>
          <View style={styles.uploadRow}>
            <Pressable style={styles.uploadBox} onPress={() => void onUploadLogo()} disabled={uploading}>
              {employer.logoUrl ? (
                <BananiImage uri={logoUri} style={StyleSheet.absoluteFill} />
              ) : (
                <Upload size={18} color={BananiOnboarding.mutedForeground} />
              )}
              {uploading ? (
                <View style={styles.uploadOverlay}>
                  <ActivityIndicator color="#fff" />
                </View>
              ) : null}
            </Pressable>
            <Text style={styles.uploadHint}>Tap to upload a PNG or JPG logo. It appears on swipe cards.</Text>
          </View>
          <BananiInputField
            label="Company Name (Required)"
            value={employer.companyName}
            onChangeText={(companyName) => setEmployer({ companyName })}
          />
          <BananiInputField
            label="Location / Address (Required)"
            value={employer.location}
            onChangeText={(location) => setEmployer({ location })}
          />
          <Text style={styles.label}>Company Description (Required)</Text>
          <TextInput
            style={styles.textArea}
            multiline
            value={employer.description}
            onChangeText={(description) => setEmployer({ description })}
            placeholder="Describe your venue and culture"
            placeholderTextColor={BananiOnboarding.mutedForeground}
          />
        </View>
        <BananiButton
          label="Next"
          iconRight
          onPress={async () => {
            await persistEmployerDraft();
            router.push('/onboarding/employer-2');
          }}
        />
      </View>
    </MobileLayout>
  );
}

const styles = StyleSheet.create({
  root: { flex: 1, justifyContent: 'space-between', paddingVertical: 8 },
  title: { fontSize: 26, fontWeight: '900', color: '#fff' },
  sub: { fontSize: 12, color: BananiOnboarding.mutedForeground, marginTop: 6 },
  form: { gap: 16 },
  label: {
    fontSize: 12,
    fontWeight: '600',
    color: BananiOnboarding.mutedForeground,
    textTransform: 'uppercase',
    letterSpacing: 1,
  },
  uploadRow: { flexDirection: 'row', gap: 16, alignItems: 'center' },
  uploadBox: {
    width: 56,
    height: 56,
    borderRadius: 12,
    backgroundColor: BananiOnboarding.input,
    borderWidth: 1,
    borderColor: BananiOnboarding.border,
    alignItems: 'center',
    justifyContent: 'center',
    overflow: 'hidden',
  },
  uploadOverlay: {
    ...StyleSheet.absoluteFill,
    backgroundColor: 'rgba(0,0,0,0.45)',
    alignItems: 'center',
    justifyContent: 'center',
  },
  uploadHint: { flex: 1, fontSize: 11, color: BananiOnboarding.mutedForeground, lineHeight: 16 },
  textArea: {
    backgroundColor: BananiOnboarding.input,
    borderWidth: 1,
    borderColor: BananiOnboarding.border,
    borderRadius: BananiOnboarding.radiusMd,
    padding: 14,
    minHeight: 90,
    color: BananiOnboarding.foreground,
    fontSize: 14,
    textAlignVertical: 'top',
  },
});
