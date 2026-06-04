import 'package:flutter_riverpod/flutter_riverpod.dart';



import '../../../../features/auth/presentation/providers/auth_providers.dart';

import '../../data/agora_token_service.dart';

import '../../data/video_call_repository.dart';

import '../../domain/models/video_call_session.dart';



final videoCallRepositoryProvider = Provider<VideoCallRepository>(

  (ref) => VideoCallRepository(ref.watch(firebaseFirestoreProvider)),

);



/// Immediate UI when ending/cancelling before the next poll sees Firestore.

final videoCallLocalOverrideProvider = StateProvider.autoDispose

    .family<VideoCallSession?, String>((ref, conversationId) => null);



VideoCallSession? mergeVideoCallWithLocalOverride({

  required VideoCallSession? streamCall,

  required VideoCallSession? localOverride,

}) {

  if (localOverride == null) return streamCall;

  if (streamCall == null || streamCall.id != localOverride.id) {

    return streamCall;

  }

  if (localOverride.isTerminal) return localOverride;

  return streamCall;

}



void setLocalVideoCallOverride(

  WidgetRef ref, {

  required String conversationId,

  required VideoCallSession call,

}) {

  ref.read(videoCallLocalOverrideProvider(conversationId).notifier).state =

      call;

}



void clearLocalVideoCallOverride(WidgetRef ref, String conversationId) {

  ref.read(videoCallLocalOverrideProvider(conversationId).notifier).state =

      null;

}



final latestConversationCallProvider = StreamProvider.autoDispose

    .family<VideoCallSession?, String>((ref, conversationId) {

      final requesterUid = ref.watch(authStateChangesProvider).valueOrNull?.uid;

      if (conversationId.trim().isEmpty || requesterUid == null) {

        return Stream<VideoCallSession?>.value(null);

      }

      return ref.watch(videoCallRepositoryProvider).watchLatestForConversation(

            conversationId: conversationId,

            requesterUid: requesterUid,

          );

    });



final agoraTokenServiceProvider = Provider<AgoraTokenService>((ref) {

  return AgoraTokenService();

});


