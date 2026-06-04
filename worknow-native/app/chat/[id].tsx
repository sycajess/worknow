import { useLocalSearchParams } from 'expo-router';
import { ChatThreadScreen } from '../../src/screens/chat/ChatThreadScreen';

export default function ChatThreadRoute() {
  const { id } = useLocalSearchParams<{ id: string }>();
  if (!id) return null;
  return <ChatThreadScreen conversationId={id} />;
}
