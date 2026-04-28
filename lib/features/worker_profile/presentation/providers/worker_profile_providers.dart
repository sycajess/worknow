import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/repositories/firebase_worker_profile_repository.dart';
import '../../domain/models/worker_profile.dart';
import '../../domain/repositories/worker_profile_repository.dart';

final firebaseStorageProvider = Provider<FirebaseStorage>(
  (ref) => FirebaseStorage.instance,
);

final imagePickerProvider = Provider<ImagePicker>(
  (ref) => ImagePicker(),
);

final workerProfileRepositoryProvider = Provider<WorkerProfileRepository>(
  (ref) => FirebaseWorkerProfileRepository(ref.watch(firebaseFirestoreProvider)),
);

final workerProfileByCurrentUserProvider = FutureProvider<WorkerProfile?>(
  (ref) async {
    final user = ref.watch(authRepositoryProvider).getCurrentUser();
    if (user == null) {
      return null;
    }
    return ref.watch(workerProfileRepositoryProvider).fetchByUid(user.uid);
  },
);
