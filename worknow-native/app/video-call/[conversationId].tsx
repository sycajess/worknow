import { useLocalSearchParams } from 'expo-router';
import { VideoCallScreen } from '../../src/screens/video/VideoCallScreen';

export default function VideoCallRoute() {
  const { conversationId, callId, matchId, displayName } = useLocalSearchParams<{
    conversationId: string;
    callId?: string;
    matchId?: string;
    displayName?: string;
  }>();

  if (!conversationId?.trim() || !callId?.trim()) {
    return null;
  }

  return (
    <VideoCallScreen
      conversationId={conversationId}
      callId={callId}
      matchId={matchId ?? ''}
      displayName={displayName?.trim() || 'Call'}
    />
  );
}
