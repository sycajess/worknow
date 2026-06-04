import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/repositories/firebase_employer_profile_repository.dart';
import '../../domain/models/employer_profile.dart';
import '../../domain/repositories/employer_profile_repository.dart';

final employerProfileRepositoryProvider = Provider<EmployerProfileRepository>(
  (ref) => FirebaseEmployerProfileRepository(ref.watch(firebaseFirestoreProvider)),
);

final employerProfileByCurrentUserProvider = FutureProvider<EmployerProfile?>(
  (ref) async {
    ref.keepAlive();
    final user = ref.watch(authRepositoryProvider).getCurrentUser();
    if (user == null) {
      return null;
    }
    return ref.watch(employerProfileRepositoryProvider).fetchByUid(user.uid);
  },
);

final employerProfileByUidProvider =
    FutureProvider.family<EmployerProfile?, String>((ref, uid) {
  final trimmed = uid.trim();
  if (trimmed.isEmpty) {
    return Future.value(null);
  }
  return ref.watch(employerProfileRepositoryProvider).fetchByUid(trimmed);
});

