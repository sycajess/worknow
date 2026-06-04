import { Pressable, StyleSheet, Text, View } from 'react-native';
import { useHospitalitySkills } from '../context/HospitalitySkillsContext';
import { displaySkillLabel, type HospitalitySkill } from '../domain/hospitalitySkill';
import { BananiOnboarding } from '../theme/bananiOnboarding';

type Props = {
  selected: Set<string>;
  onToggle: (label: string) => void;
  accent?: 'onboarding' | 'profile';
};

export function HospitalitySkillChips({ selected, onToggle, accent = 'onboarding' }: Props) {
  const skills = useHospitalitySkills();
  const primary = accent === 'profile' ? '#FF416C' : BananiOnboarding.primary;

  return (
    <View style={styles.wrap}>
      {skills.map((skill) => (
        <SkillChip
          key={skill.label}
          skill={skill}
          selected={selected.has(skill.label)}
          primary={primary}
          onPress={() => onToggle(skill.label)}
        />
      ))}
    </View>
  );
}

function SkillChip({
  skill,
  selected,
  primary,
  onPress,
}: {
  skill: HospitalitySkill;
  selected: boolean;
  primary: string;
  onPress: () => void;
}) {
  return (
    <Pressable
      onPress={onPress}
      style={[
        styles.chip,
        selected && { backgroundColor: `${primary}33`, borderColor: primary, borderWidth: 2 },
      ]}
    >
      <Text style={[styles.chipText, selected && { color: primary, fontWeight: '700' }]}>
        {displaySkillLabel(skill)}
      </Text>
    </Pressable>
  );
}

const styles = StyleSheet.create({
  wrap: { flexDirection: 'row', flexWrap: 'wrap', gap: 8 },
  chip: {
    backgroundColor: BananiOnboarding.input,
    borderWidth: 1,
    borderColor: BananiOnboarding.border,
    paddingHorizontal: 12,
    paddingVertical: 6,
    borderRadius: 999,
  },
  chipText: { fontSize: 12, color: '#fff' },
});
