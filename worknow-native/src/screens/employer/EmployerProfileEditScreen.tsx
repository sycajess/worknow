import { useRouter } from 'expo-router';
import { useEffect, useState } from 'react';
import {
  ActivityIndicator,
  Alert,
  Pressable,
  ScrollView,
  StyleSheet,
  Text,
  TextInput,
  View,
} from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { BananiButton } from '../../components/BananiButton';
import { BananiImage } from '../../components/BananiImage';
import { BananiInputField } from '../../components/BananiInputField';
import { useBackend } from '../../context/BackendContext';
import { PLACEHOLDER_IMAGES } from '../../lib/placeholders';
import { BananiSwipeHire } from '../../theme/bananiSwipeHire';

export function EmployerProfileEditScreen() {
  const router = useRouter();
  const insets = useSafeAreaInsets();
  const {
    employerProfile,
    persistEmployerProfile,
    uploadEmployerLogo,
    uploadEmployerDocument,
    removeEmployerDocument,
  } = useBackend();

  const [companyName, setCompanyName] = useState('');
  const [location, setLocation] = useState('');
  const [description, setDescription] = useState('');
  const [contactName, setContactName] = useState('');
  const [contactEmail, setContactEmail] = useState('');
  const [contactPhone, setContactPhone] = useState('');
  const [saving, setSaving] = useState(false);
  const [uploading, setUploading] = useState(false);

  useEffect(() => {
    if (!employerProfile) return;
    setCompanyName(employerProfile.companyName);
    setLocation(employerProfile.location);
    setDescription(employerProfile.description);
    setContactName(employerProfile.contactName);
    setContactEmail(employerProfile.contactEmail);
    setContactPhone(employerProfile.contactPhone);
  }, [employerProfile]);

  const logoUri = employerProfile?.logoUrl ?? PLACEHOLDER_IMAGES.company;

  const onSave = async () => {
    if (!companyName.trim() || !location.trim() || !description.trim()) {
      Alert.alert('Required', 'Company name, location, and description are required.');
      return;
    }
    setSaving(true);
    try {
      await persistEmployerProfile({
        companyName: companyName.trim(),
        location: location.trim(),
        description: description.trim(),
        contactName: contactName.trim(),
        contactEmail: contactEmail.trim(),
        contactPhone: contactPhone.trim(),
      });
      router.back();
    } catch {
      Alert.alert('Save failed', 'Check your connection and try again.');
    } finally {
      setSaving(false);
    }
  };

  return (
    <View style={[styles.root, { paddingTop: insets.top }]}>
      <View style={styles.header}>
        <Pressable onPress={() => router.back()}>
          <Text style={styles.back}>← Cancel</Text>
        </Pressable>
        <Text style={styles.title}>Edit company profile</Text>
        <View style={{ width: 64 }} />
      </View>
      <ScrollView contentContainerStyle={{ padding: 20, paddingBottom: insets.bottom + 120, gap: 16 }}>
        <Text style={styles.sectionLabel}>Company</Text>
        <Pressable
          style={styles.logoBox}
          onPress={async () => {
            setUploading(true);
            try {
              await uploadEmployerLogo();
            } catch {
              Alert.alert('Upload failed', 'Please try again.');
            } finally {
              setUploading(false);
            }
          }}
          disabled={uploading}
        >
          <BananiImage uri={logoUri} style={StyleSheet.absoluteFill} />
          {uploading ? (
            <View style={styles.uploadOverlay}>
              <ActivityIndicator color="#fff" />
            </View>
          ) : (
            <Text style={styles.logoHint}>Tap to change logo</Text>
          )}
        </Pressable>
        <BananiInputField label="Company name" value={companyName} onChangeText={setCompanyName} />
        <BananiInputField label="Location" value={location} onChangeText={setLocation} />
        <Text style={styles.fieldLabel}>Description</Text>
        <TextInput
          style={styles.textArea}
          multiline
          value={description}
          onChangeText={setDescription}
          placeholder="Describe your venue and culture"
          placeholderTextColor={BananiSwipeHire.mutedForeground}
        />

        <Text style={styles.sectionLabel}>Contact</Text>
        <BananiInputField label="Contact name" value={contactName} onChangeText={setContactName} />
        <BananiInputField
          label="Contact email"
          value={contactEmail}
          onChangeText={setContactEmail}
          keyboardType="email-address"
          autoCapitalize="none"
        />
        <BananiInputField
          label="Contact phone"
          value={contactPhone}
          onChangeText={setContactPhone}
          keyboardType="phone-pad"
        />

        <Text style={styles.sectionLabel}>Documents</Text>
        {(employerProfile?.documents ?? []).map((doc, index) => (
          <View key={`${doc.url}-${index}`} style={styles.docRow}>
            <Text style={styles.docName} numberOfLines={1}>
              {doc.name}
            </Text>
            <Pressable onPress={() => void removeEmployerDocument(index)}>
              <Text style={styles.docRemove}>Remove</Text>
            </Pressable>
          </View>
        ))}
        <Pressable
          style={styles.addDocBtn}
          onPress={async () => {
            setUploading(true);
            try {
              await uploadEmployerDocument();
            } catch {
              Alert.alert('Upload failed', 'Please try again.');
            } finally {
              setUploading(false);
            }
          }}
          disabled={uploading}
        >
          <Text style={styles.addDocText}>+ Upload document</Text>
        </Pressable>
      </ScrollView>
      <View style={[styles.footer, { paddingBottom: insets.bottom + 12 }]}>
        <BananiButton label={saving ? 'Saving…' : 'Update profile'} onPress={() => void onSave()} />
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  root: { flex: 1, backgroundColor: BananiSwipeHire.background },
  header: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    paddingHorizontal: 16,
    paddingVertical: 12,
    borderBottomWidth: 1,
    borderBottomColor: BananiSwipeHire.border,
  },
  back: { color: BananiSwipeHire.mutedForeground, fontSize: 14 },
  title: { fontSize: 18, fontWeight: '800', color: BananiSwipeHire.foreground },
  sectionLabel: {
    fontSize: 12,
    fontWeight: '700',
    color: BananiSwipeHire.green,
    textTransform: 'uppercase',
    letterSpacing: 1,
    marginTop: 8,
  },
  logoBox: {
    width: 120,
    height: 120,
    borderRadius: 16,
    overflow: 'hidden',
    borderWidth: 1,
    borderColor: BananiSwipeHire.border,
    alignSelf: 'center',
    justifyContent: 'flex-end',
  },
  logoHint: {
    fontSize: 10,
    fontWeight: '700',
    color: '#fff',
    textAlign: 'center',
    backgroundColor: 'rgba(0,0,0,0.55)',
    paddingVertical: 6,
  },
  uploadOverlay: {
    ...StyleSheet.absoluteFill,
    backgroundColor: 'rgba(0,0,0,0.45)',
    alignItems: 'center',
    justifyContent: 'center',
  },
  fieldLabel: {
    fontSize: 12,
    fontWeight: '600',
    color: BananiSwipeHire.mutedForeground,
    textTransform: 'uppercase',
    letterSpacing: 1,
  },
  textArea: {
    backgroundColor: BananiSwipeHire.card,
    borderWidth: 1,
    borderColor: BananiSwipeHire.border,
    borderRadius: 12,
    padding: 14,
    minHeight: 100,
    color: BananiSwipeHire.foreground,
    fontSize: 14,
    textAlignVertical: 'top',
  },
  docRow: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    backgroundColor: BananiSwipeHire.card,
    borderWidth: 1,
    borderColor: BananiSwipeHire.border,
    borderRadius: 12,
    padding: 12,
  },
  docName: { flex: 1, fontSize: 12, color: BananiSwipeHire.foreground, marginRight: 8 },
  docRemove: { fontSize: 12, fontWeight: '700', color: '#f87171' },
  addDocBtn: {
    borderWidth: 1,
    borderColor: BananiSwipeHire.border,
    borderRadius: 12,
    padding: 12,
    alignItems: 'center',
  },
  addDocText: { fontSize: 12, fontWeight: '700', color: BananiSwipeHire.green },
  footer: {
    paddingHorizontal: 20,
    paddingTop: 12,
    borderTopWidth: 1,
    borderTopColor: BananiSwipeHire.border,
    backgroundColor: BananiSwipeHire.cardDark,
  },
});
