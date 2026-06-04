import "package:flutter_riverpod/flutter_riverpod.dart";

import "../../../auth/presentation/providers/auth_providers.dart";
import "../../data/repositories/firebase_schedule_proposal_repository.dart";
import "../../domain/repositories/schedule_proposal_repository.dart";

final scheduleProposalRepositoryProvider = Provider<ScheduleProposalRepository>(
  (ref) => FirebaseScheduleProposalRepository(ref.watch(firebaseFirestoreProvider)),
);

