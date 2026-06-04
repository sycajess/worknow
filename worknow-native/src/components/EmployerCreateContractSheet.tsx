import { useEffect, useState } from 'react';
import {
  ActivityIndicator,
  Alert,
  Modal,
  Pressable,
  ScrollView,
  StyleSheet,
  Text,
  TextInput,
  View,
} from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import type {
  ContractCreationSourceData,
  ContractJobChoice,
  ContractMatchChoice,
} from '../data/contractsPayroll';
import { useBackend } from '../context/BackendContext';
import { BananiSwipeHire } from '../theme/bananiSwipeHire';

type Props = {
  visible: boolean;
  onClose: () => void;
};

export function EmployerCreateContractSheet({ visible, onClose }: Props) {
  const insets = useSafeAreaInsets();
  const { fetchContractCreationSource, sendEmployerShift } = useBackend();

  const [loading, setLoading] = useState(true);
  const [sending, setSending] = useState(false);
  const [data, setData] = useState<ContractCreationSourceData | null>(null);
  const [matchId, setMatchId] = useState<string | null>(null);
  const [jobId, setJobId] = useState<string | null>(null);
  const [conversationId, setConversationId] = useState<string | null>(null);
  const [jobTitle, setJobTitle] = useState('');
  const [companyName, setCompanyName] = useState('');
  const [payRateLabel, setPayRateLabel] = useState('');
  const [scheduleLabel, setScheduleLabel] = useState('');
  const [jobLocation, setJobLocation] = useState('');
  const [hourlyRate, setHourlyRate] = useState('20');

  useEffect(() => {
    if (!visible) return;
    setLoading(true);
    void fetchContractCreationSource()
      .then((source) => {
        setData(source);
        const match = source.matches[0] ?? null;
        const job =
          source.jobs.find((j) => j.id === match?.jobId) ?? source.jobs[0] ?? null;
        const conversation =
          source.conversations.find((c) => c.matchId === match?.id) ??
          source.conversations[0] ??
          null;
        setMatchId(match?.id ?? null);
        setJobId(job?.id ?? null);
        setConversationId(conversation?.id ?? null);
        setCompanyName(source.companyName);
        if (job) applyJob(job, source.companyName);
      })
      .finally(() => setLoading(false));
  }, [visible, fetchContractCreationSource]);

  const applyJob = (job: ContractJobChoice, company: string) => {
    setJobTitle(job.title);
    setCompanyName(company);
    setPayRateLabel(job.pay);
    setScheduleLabel(job.schedule);
    setJobLocation(job.location);
  };

  const onSelectMatch = (match: ContractMatchChoice) => {
    setMatchId(match.id);
    const job = data?.jobs.find((j) => j.id === match.jobId) ?? data?.jobs[0];
    if (job) {
      setJobId(job.id);
      applyJob(job, data?.companyName ?? companyName);
    }
    const conv = data?.conversations.find((c) => c.matchId === match.id);
    if (conv) setConversationId(conv.id);
  };

  const onSelectJob = (job: ContractJobChoice) => {
    setJobId(job.id);
    applyJob(job, data?.companyName ?? companyName);
  };

  const onSend = async () => {
    const match = data?.matches.find((m) => m.id === matchId);
    const job = data?.jobs.find((j) => j.id === jobId);
    const conversation = data?.conversations.find((c) => c.id === conversationId);
    if (!match?.workerUid || !job || !conversation) {
      Alert.alert('Missing data', 'Select a match, job, and chat thread before sending.');
      return;
    }
    const rate = Number.parseFloat(hourlyRate.trim());
    if (!Number.isFinite(rate) || rate <= 0) {
      Alert.alert('Hourly rate', 'Enter a valid hourly rate.');
      return;
    }
    setSending(true);
    try {
      await sendEmployerShift({
        matchId: match.id,
        jobId: job.id,
        conversationId: conversation.id,
        workerUid: match.workerUid,
        jobTitle: jobTitle.trim(),
        companyName: companyName.trim(),
        payRateLabel: payRateLabel.trim(),
        scheduleLabel: scheduleLabel.trim(),
        jobLocation: jobLocation.trim(),
        hourlyRate: rate,
      });
      Alert.alert('Shift sent', 'The worker will see this shift in the app.');
      onClose();
    } catch {
      Alert.alert('Failed', 'Could not send shift. Try again.');
    } finally {
      setSending(false);
    }
  };

  return (
    <Modal visible={visible} transparent animationType="slide" onRequestClose={onClose}>
      <Pressable style={styles.backdrop} onPress={onClose}>
        <Pressable
          style={[styles.sheet, { paddingBottom: insets.bottom + 16 }]}
          onPress={(e) => e.stopPropagation()}
        >
          <Text style={styles.sheetTitle}>Send shift</Text>
          <Text style={styles.sheetSub}>Log a shift for a matched worker</Text>
          {loading ? (
            <ActivityIndicator color={BananiSwipeHire.green} style={{ marginVertical: 24 }} />
          ) : (
            <ScrollView style={styles.scroll} keyboardShouldPersistTaps="handled">
              <Text style={styles.step}>1 — Match & job</Text>
              <PickerSection
                label="Match"
                items={(data?.matches ?? []).map((m) => ({
                  id: m.id,
                  title: `Worker ${m.workerUid.slice(0, 8)}…`,
                  selected: m.id === matchId,
                  onPress: () => onSelectMatch(m),
                }))}
              />
              <PickerSection
                label="Job posting"
                items={(data?.jobs ?? []).map((j) => ({
                  id: j.id,
                  title: j.title,
                  selected: j.id === jobId,
                  onPress: () => onSelectJob(j),
                }))}
              />
              <PickerSection
                label="Chat thread"
                items={(data?.conversations ?? []).map((c) => ({
                  id: c.id,
                  title: `Match ${c.matchId}`,
                  selected: c.id === conversationId,
                  onPress: () => setConversationId(c.id),
                }))}
              />
              <Text style={styles.step}>2 — Shift details</Text>
              <Field label="Job title" value={jobTitle} onChangeText={setJobTitle} />
              <Field label="Company name" value={companyName} onChangeText={setCompanyName} />
              <Field
                label="Hourly rate ($)"
                value={hourlyRate}
                onChangeText={setHourlyRate}
              />
              <Field label="Pay label" value={payRateLabel} onChangeText={setPayRateLabel} />
              <Field label="Schedule" value={scheduleLabel} onChangeText={setScheduleLabel} />
              <Field label="Location" value={jobLocation} onChangeText={setJobLocation} />
              <Pressable
                style={[styles.sendBtn, sending && styles.sendBtnDisabled]}
                onPress={() => void onSend()}
                disabled={sending}
              >
                <Text style={styles.sendBtnText}>{sending ? 'Sending…' : 'Send shift'}</Text>
              </Pressable>
            </ScrollView>
          )}
        </Pressable>
      </Pressable>
    </Modal>
  );
}

function PickerSection({
  label,
  items,
}: {
  label: string;
  items: { id: string; title: string; selected: boolean; onPress: () => void }[];
}) {
  if (items.length === 0) {
    return (
      <View style={styles.pickerBlock}>
        <Text style={styles.pickerLabel}>{label}</Text>
        <Text style={styles.emptyPicker}>None available</Text>
      </View>
    );
  }
  return (
    <View style={styles.pickerBlock}>
      <Text style={styles.pickerLabel}>{label}</Text>
      {items.map((item) => (
        <Pressable
          key={item.id}
          style={[styles.pickerItem, item.selected && styles.pickerItemSelected]}
          onPress={item.onPress}
        >
          <Text style={styles.pickerItemText}>{item.title}</Text>
        </Pressable>
      ))}
    </View>
  );
}

function Field({
  label,
  value,
  onChangeText,
  multiline,
}: {
  label: string;
  value: string;
  onChangeText: (v: string) => void;
  multiline?: boolean;
}) {
  return (
    <View style={styles.field}>
      <Text style={styles.fieldLabel}>{label}</Text>
      <TextInput
        style={[styles.input, multiline && styles.inputMulti]}
        value={value}
        onChangeText={onChangeText}
        placeholderTextColor={BananiSwipeHire.mutedForeground}
        multiline={multiline}
      />
    </View>
  );
}

const styles = StyleSheet.create({
  backdrop: {
    flex: 1,
    backgroundColor: 'rgba(0,0,0,0.55)',
    justifyContent: 'flex-end',
  },
  sheet: {
    backgroundColor: BananiSwipeHire.cardDark,
    borderTopLeftRadius: 20,
    borderTopRightRadius: 20,
    paddingHorizontal: 20,
    paddingTop: 16,
    maxHeight: '92%',
  },
  sheetTitle: { fontSize: 18, fontWeight: '800', color: BananiSwipeHire.foreground },
  sheetSub: { fontSize: 12, color: BananiSwipeHire.mutedForeground, marginBottom: 12 },
  scroll: { maxHeight: 520 },
  step: {
    fontSize: 11,
    fontWeight: '800',
    color: BananiSwipeHire.green,
    textTransform: 'uppercase',
    letterSpacing: 1,
    marginTop: 8,
    marginBottom: 8,
  },
  pickerBlock: { marginBottom: 12, gap: 6 },
  pickerLabel: { fontSize: 11, fontWeight: '600', color: BananiSwipeHire.mutedForeground },
  pickerItem: {
    padding: 10,
    borderRadius: 10,
    borderWidth: 1,
    borderColor: BananiSwipeHire.border,
    backgroundColor: BananiSwipeHire.background,
  },
  pickerItemSelected: {
    borderColor: 'rgba(16, 185, 129, 0.5)',
    backgroundColor: 'rgba(16, 185, 129, 0.08)',
  },
  pickerItemText: { fontSize: 13, color: BananiSwipeHire.foreground },
  emptyPicker: { fontSize: 12, color: BananiSwipeHire.mutedForeground },
  field: { marginBottom: 10 },
  fieldLabel: { fontSize: 11, color: BananiSwipeHire.mutedForeground, marginBottom: 4 },
  input: {
    backgroundColor: BananiSwipeHire.background,
    borderWidth: 1,
    borderColor: BananiSwipeHire.border,
    borderRadius: 10,
    padding: 10,
    color: BananiSwipeHire.foreground,
    fontSize: 14,
  },
  inputMulti: { minHeight: 72, textAlignVertical: 'top' },
  sendBtn: {
    backgroundColor: BananiSwipeHire.green,
    borderRadius: 12,
    paddingVertical: 14,
    alignItems: 'center',
    marginTop: 8,
    marginBottom: 16,
  },
  sendBtnDisabled: { opacity: 0.6 },
  sendBtnText: { fontSize: 14, fontWeight: '800', color: BananiSwipeHire.greenForeground },
});
