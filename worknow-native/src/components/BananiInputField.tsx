import { LucideIcon, Mail, Lock, User, Eye } from 'lucide-react-native';
import { StyleSheet, Text, TextInput, TextInputProps, View } from 'react-native';
import { BananiOnboarding } from '../theme/bananiOnboarding';

const ICONS: Record<string, LucideIcon> = {
  mail: Mail,
  lock: Lock,
  user: User,
};

type Props = {
  label: string;
  icon?: keyof typeof ICONS;
  rightIcon?: 'eye';
} & TextInputProps;

export function BananiInputField({ label, icon, rightIcon, ...inputProps }: Props) {
  const Icon = icon ? ICONS[icon] : null;

  return (
    <View style={styles.wrap}>
      <Text style={styles.label}>{label.toUpperCase()}</Text>
      <View style={styles.field}>
        {Icon ? <Icon size={16} color={BananiOnboarding.mutedForeground} /> : null}
        <TextInput
          placeholderTextColor={BananiOnboarding.mutedForeground}
          style={styles.input}
          {...inputProps}
        />
        {rightIcon === 'eye' ? <Eye size={16} color={BananiOnboarding.mutedForeground} /> : null}
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  wrap: { gap: 6 },
  label: {
    fontSize: 12,
    fontWeight: '600',
    color: BananiOnboarding.mutedForeground,
    letterSpacing: 1,
  },
  field: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 12,
    backgroundColor: BananiOnboarding.input,
    borderWidth: 1,
    borderColor: BananiOnboarding.border,
    borderRadius: BananiOnboarding.radiusMd,
    paddingHorizontal: 14,
    paddingVertical: 12,
  },
  input: { flex: 1, color: BananiOnboarding.foreground, fontSize: 14 },
});
