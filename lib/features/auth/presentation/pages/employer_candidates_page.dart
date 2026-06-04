import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/employer_ui_theme.dart';
import '../../../../core/firestore/firestore_snapshot_watch.dart';
import '../../../../core/errors/user_safe_error.dart';
import '../../../../core/ui/app_async_state.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../worker_profile/data/mappers/worker_profile_mapper.dart';
import '../../../worker_profile/domain/models/worker_profile.dart';

final _employerCandidatePoolProvider = StreamProvider<List<WorkerProfile>>((ref) {
  final firestore = ref.watch(firebaseFirestoreProvider);
  return firestoreMapQuery<List<WorkerProfile>>(
    query: firestore
        .collection('worker_profiles')
        .orderBy('updatedAt', descending: true)
        .limit(50),
    mapper: (snapshot) => snapshot.docs
        .map((doc) => WorkerProfileMapper.fromMap(doc.data()))
        .toList(growable: false),
  );
});

class EmployerCandidatesPage extends ConsumerWidget {
  const EmployerCandidatesPage({super.key});

  static const String routeName = 'employer-candidates';
  static const String routePath = '/employer/candidates';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final candidatesAsync = ref.watch(_employerCandidatePoolProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Candidates')),
      body: candidatesAsync.when(
        loading: () => const AppLoadingState(),
        error: (error, stackTrace) => AppErrorState(
          message: userSafeErrorMessage(
            fallbackMessage: 'Unable to load candidates right now.',
            context: 'employer_candidates_load',
            error: error,
            stackTrace: stackTrace,
          ),
          onRetry: () => ref.invalidate(_employerCandidatePoolProvider),
        ),
        data: (candidates) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: EmployerUiTheme.primaryButton,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Candidate shortlist',
                    style: TextStyle(
                      color: EmployerUiTheme.onAccent,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Review profiles and prioritize based on fit and availability.',
                    style: TextStyle(color: Colors.white, height: 1.4),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (candidates.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: AppEmptyState(
                  message: 'No candidate profiles yet.',
                ),
              )
            else
              ...candidates.map(
                (candidate) => Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundImage:
                          (candidate.photoUrl ?? '').isNotEmpty
                              ? NetworkImage(candidate.photoUrl!)
                              : null,
                      child: (candidate.photoUrl ?? '').isEmpty
                          ? const Icon(Icons.person_outline)
                          : null,
                    ),
                    title: Text(
                      candidate.displayName.isEmpty ? 'Unnamed worker' : candidate.displayName,
                    ),
                    subtitle: Text(
                      [
                        if (candidate.roleInterests.isNotEmpty)
                          candidate.roleInterests.first,
                        if (candidate.availability.isNotEmpty)
                          candidate.availability,
                      ].join(' • '),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

