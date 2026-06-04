import { useRouter } from 'expo-router';
import { useEffect, useState } from 'react';
import { Alert, Pressable, ScrollView, StyleSheet, Text, View } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { BananiButton } from '../../components/BananiButton';
import { BananiInputField } from '../../components/BananiInputField';
import { HospitalitySkillChips } from '../../components/HospitalitySkillChips';
import { useBackend } from '../../context/BackendContext';
import { BananiSwipeHire } from '../../theme/bananiSwipeHire';

export function WorkerProfileEditScreen() {
  const router = useRouter();
  const insets = useSafeAreaInsets();
  const { workerProfile, persistWorkerProfile } = useBackend();

  const [firstName, setFirstName] = useState('');
  const [middleName, setMiddleName] = useState('');
  const [lastName, setLastName] = useState('');
  const [location, setLocation] = useState('');
  const [availability, setAvailability] = useState('');
  const [roleInterests, setRoleInterests] = useState('');
  const [selectedSkills, setSelectedSkills] = useState<Set<string>>(new Set());
  const [saving, setSaving] = useState(false);

  useEffect(() => {
    if (!workerProfile) return;
    setFirstName(workerProfile.firstName);
    setMiddleName(workerProfile.middleName);
    setLastName(workerProfile.lastName);
    setLocation(workerProfile.location);
    setAvailability(workerProfile.availability);
    setRoleInterests(workerProfile.roleInterests.join(', '));
    setSelectedSkills(new Set(workerProfile.skills));
  }, [workerProfile]);

  const onSave = async () => {
    if (!firstName.trim() || !lastName.trim()) {
      Alert.alert('Required', 'First and last name are required.');
      return;
    }
    setSaving(true);
    try {
      await persistWorkerProfile({
        firstName: firstName.trim(),
        middleName: middleName.trim(),
        lastName: lastName.trim(),
        location: location.trim(),
        availability: availability.trim(),
        roleInterests: roleInterests
          .split(',')
          .map((s) => s.trim())
          .filter(Boolean),
        skills: [...selectedSkills],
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
        <Text style={styles.title}>Edit Profile</Text>
        <View style={{ width: 64 }} />
      </View>
      <ScrollView contentContainerStyle={{ padding: 20, paddingBottom: insets.bottom + 100, gap: 16 }}>
        <BananiInputField label="First Name" value={firstName} onChangeText={setFirstName} />
        <BananiInputField label="Middle Name (Optional)" value={middleName} onChangeText={setMiddleName} />
        <BananiInputField label="Last Name" value={lastName} onChangeText={setLastName} />
        <BananiInputField label="Location" value={location} onChangeText={setLocation} />
        <BananiInputField label="Availability" value={availability} onChangeText={setAvailability} />
        <BananiInputField
          label="Role interests (comma-separated)"
          value={roleInterests}
          onChangeText={setRoleInterests}
        />
        <Text style={styles.label}>Hospitality skills</Text>
        <HospitalitySkillChips
          accent="profile"
          selected={selectedSkills}
          onToggle={(label) => {
            setSelectedSkills((prev) => {
              const next = new Set(prev);
              if (next.has(label)) next.delete(label);
              else next.add(label);
              return next;
            });
          }}
        />
      </ScrollView>
      <View style={[styles.footer, { paddingBottom: insets.bottom + 12 }]}>
        <BananiButton label={saving ? 'Saving…' : 'Save'} onPress={() => void onSave()} />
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
  label: {
    fontSize: 12,
    fontWeight: '600',
    color: BananiSwipeHire.mutedForeground,
    textTransform: 'uppercase',
    letterSpacing: 1,
  },
  footer: {
    paddingHorizontal: 20,
    paddingTop: 12,
    borderTopWidth: 1,
    borderTopColor: BananiSwipeHire.border,
    backgroundColor: BananiSwipeHire.cardDark,
  },
});
