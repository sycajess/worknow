import { useState } from 'react';
import { Modal, Pressable, StyleSheet, Text, View } from 'react-native';
import { BananiSwipeHire } from '../theme/bananiSwipeHire';

type Props = {
  visible: boolean;
  onClose: () => void;
  onSubmit: (draft: { proposedAt: Date; scheduleType: string }) => void;
};

const SLOTS = [
  { label: 'Today 2:00 PM', hoursFromNow: 2 },
  { label: 'Tomorrow 10:00 AM', hoursFromNow: 24 },
  { label: 'Tomorrow 3:00 PM', hoursFromNow: 27 },
] as const;

export function ScheduleSheet({ visible, onClose, onSubmit }: Props) {
  const [scheduleType, setScheduleType] = useState<'interview' | 'trial_shift'>('interview');
  const [slotIndex, setSlotIndex] = useState(0);

  if (!visible) return null;

  return (
    <Modal transparent animationType="slide" visible={visible} onRequestClose={onClose}>
      <Pressable style={styles.backdrop} onPress={onClose} />
      <View style={styles.sheet}>
        <Text style={styles.title}>Schedule interview / trial shift</Text>
        <Text style={styles.label}>Type</Text>
        <View style={styles.row}>
          {(['interview', 'trial_shift'] as const).map((t) => (
            <Pressable
              key={t}
              style={[styles.chip, scheduleType === t && styles.chipOn]}
              onPress={() => setScheduleType(t)}
            >
              <Text style={[styles.chipText, scheduleType === t && styles.chipTextOn]}>
                {t === 'interview' ? 'Interview' : 'Trial shift'}
              </Text>
            </Pressable>
          ))}
        </View>
        <Text style={styles.label}>Proposed time</Text>
        {SLOTS.map((slot, i) => (
          <Pressable
            key={slot.label}
            style={[styles.slot, slotIndex === i && styles.slotOn]}
            onPress={() => setSlotIndex(i)}
          >
            <Text style={styles.slotText}>{slot.label}</Text>
          </Pressable>
        ))}
        <Pressable
          style={styles.submit}
          onPress={() => {
            const proposedAt = new Date(Date.now() + SLOTS[slotIndex].hoursFromNow * 60 * 60 * 1000);
            onSubmit({ proposedAt, scheduleType });
            onClose();
          }}
        >
          <Text style={styles.submitText}>Send proposal</Text>
        </Pressable>
      </View>
    </Modal>
  );
}

const styles = StyleSheet.create({
  backdrop: { flex: 1, backgroundColor: 'rgba(0,0,0,0.5)' },
  sheet: {
    backgroundColor: BananiSwipeHire.card,
    borderTopLeftRadius: 24,
    borderTopRightRadius: 24,
    padding: 20,
    gap: 12,
    borderWidth: 1,
    borderColor: BananiSwipeHire.border,
  },
  title: { fontSize: 18, fontWeight: '800', color: BananiSwipeHire.foreground },
  label: { fontSize: 12, fontWeight: '700', color: BananiSwipeHire.mutedForeground, textTransform: 'uppercase' },
  row: { flexDirection: 'row', gap: 8 },
  chip: {
    paddingHorizontal: 14,
    paddingVertical: 8,
    borderRadius: 10,
    borderWidth: 1,
    borderColor: BananiSwipeHire.border,
  },
  chipOn: { backgroundColor: BananiSwipeHire.green, borderColor: BananiSwipeHire.green },
  chipText: { fontSize: 13, fontWeight: '600', color: BananiSwipeHire.mutedForeground },
  chipTextOn: { color: '#fff' },
  slot: {
    padding: 12,
    borderRadius: 10,
    borderWidth: 1,
    borderColor: BananiSwipeHire.border,
  },
  slotOn: { borderColor: BananiSwipeHire.green, backgroundColor: 'rgba(16, 185, 129, 0.1)' },
  slotText: { color: BananiSwipeHire.foreground, fontWeight: '600' },
  submit: {
    backgroundColor: BananiSwipeHire.green,
    paddingVertical: 14,
    borderRadius: 12,
    alignItems: 'center',
    marginTop: 8,
  },
  submitText: { fontWeight: '800', color: BananiSwipeHire.greenForeground },
});
