import { LinearGradient } from 'expo-linear-gradient';
import { ReactNode } from 'react';
import {
  Pressable,
  StyleSheet,
  Text,
  TextInput,
  TextInputProps,
  View,
} from 'react-native';
import { BananiOnboarding } from '../theme/bananiOnboarding';

export function BananiAuthScaffold({
  children,
  onBack,
}: {
  children: ReactNode;
  onBack?: () => void;
}) {
  return (
    <View style={authStyles.screen}>
      {onBack ? (
        <Pressable onPress={onBack} style={authStyles.back}>
          <Text style={authStyles.backText}>← Back</Text>
        </Pressable>
      ) : null}
      <View style={authStyles.body}>{children}</View>
    </View>
  );
}

export function BananiAuthField({
  label,
  ...inputProps
}: { label: string } & TextInputProps) {
  return (
    <View style={authStyles.fieldWrap}>
      <Text style={authStyles.fieldLabel}>{label.toUpperCase()}</Text>
      <TextInput
        placeholderTextColor={BananiOnboarding.mutedForeground}
        style={authStyles.input}
        {...inputProps}
      />
    </View>
  );
}

export function BananiPrimaryButton({
  label,
  onPress,
  loading,
}: {
  label: string;
  onPress: () => void;
  loading?: boolean;
}) {
  return (
    <Pressable onPress={onPress} disabled={loading} style={authStyles.btnWrap}>
      <LinearGradient
        colors={[BananiOnboarding.primary, BananiOnboarding.primaryEnd]}
        start={{ x: 0, y: 0 }}
        end={{ x: 1, y: 1 }}
        style={authStyles.btn}
      >
        <Text style={authStyles.btnText}>{loading ? 'Please wait…' : label}</Text>
      </LinearGradient>
    </Pressable>
  );
}

const authStyles = StyleSheet.create({
  screen: {
    flex: 1,
    backgroundColor: BananiOnboarding.background,
    paddingHorizontal: 24,
    paddingTop: 56,
  },
  back: { marginBottom: 16 },
  backText: { color: BananiOnboarding.mutedForeground, fontSize: 14 },
  body: { flex: 1, justifyContent: 'center', gap: 20 },
  fieldWrap: { gap: 8 },
  fieldLabel: {
    color: BananiOnboarding.mutedForeground,
    fontSize: 12,
    fontWeight: '600',
    letterSpacing: 1,
  },
  input: {
    backgroundColor: BananiOnboarding.input,
    borderWidth: 1,
    borderColor: BananiOnboarding.border,
    borderRadius: 999,
    paddingHorizontal: 20,
    paddingVertical: 14,
    color: BananiOnboarding.foreground,
    fontSize: 16,
  },
  btnWrap: { marginTop: 8 },
  btn: {
    borderRadius: 999,
    paddingVertical: 16,
    alignItems: 'center',
  },
  btnText: {
    color: BananiOnboarding.foreground,
    fontSize: 16,
    fontWeight: '700',
  },
});
