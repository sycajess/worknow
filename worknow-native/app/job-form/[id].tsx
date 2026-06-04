import { useLocalSearchParams } from 'expo-router';
import { JobPostingFormScreen } from '../../src/screens/employer/JobPostingFormScreen';

export default function JobFormRoute() {
  const { id } = useLocalSearchParams<{ id: string }>();
  const jobId = id === 'new' ? null : id ?? null;
  return <JobPostingFormScreen jobId={jobId} />;
}
