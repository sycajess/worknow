import { createContext, useContext, useEffect, useState, type ReactNode } from 'react';
import { getHospitalitySkillsCatalog, warmHospitalitySkillsCatalog } from '../data/hospitalitySkillsCatalog';
import { BUNDLED_HOSPITALITY_SKILLS, type HospitalitySkill } from '../domain/hospitalitySkill';

type Ctx = {
  skills: HospitalitySkill[];
};

const HospitalitySkillsContext = createContext<Ctx>({
  skills: BUNDLED_HOSPITALITY_SKILLS,
});

export function HospitalitySkillsProvider({ children }: { children: ReactNode }) {
  const [skills, setSkills] = useState<HospitalitySkill[]>(getHospitalitySkillsCatalog());

  useEffect(() => {
    void warmHospitalitySkillsCatalog().then(() => {
      setSkills(getHospitalitySkillsCatalog());
    });
  }, []);

  return (
    <HospitalitySkillsContext.Provider value={{ skills }}>{children}</HospitalitySkillsContext.Provider>
  );
}

export function useHospitalitySkills(): HospitalitySkill[] {
  return useContext(HospitalitySkillsContext).skills;
}
