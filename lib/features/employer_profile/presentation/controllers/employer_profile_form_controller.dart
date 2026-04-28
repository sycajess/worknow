import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/models/employer_profile.dart';
import '../models/employer_profile_form_state.dart';
import '../providers/employer_profile_providers.dart';

final employerProfileFormControllerProvider = AutoDisposeAsyncNotifierProvider<
    EmployerProfileFormController, EmployerProfileFormState>(
  EmployerProfileFormController.new,
);

class EmployerProfileFormController
    extends AutoDisposeAsyncNotifier<EmployerProfileFormState> {
  @override
  Future<EmployerProfileFormState> build() async {
    final user = ref.read(authRepositoryProvider).getCurrentUser();
    if (user == null) throw StateError('No authenticated employer user.');
    final profile =
        await ref.read(employerProfileRepositoryProvider).fetchByUid(user.uid);
    if (profile == null) return EmployerProfileFormState.initial();
    return EmployerProfileFormState(
      hasExistingProfile: true,
      companyName: profile.companyName,
      location: profile.location,
      contactName: profile.contactName,
      contactEmail: profile.contactEmail,
      contactPhone: profile.contactPhone,
      description: profile.description,
    );
  }

  void updateCompanyName(String value) => _u((s) => s.copyWith(companyName: value));
  void updateLocation(String value) => _u((s) => s.copyWith(location: value));
  void updateContactName(String value) => _u((s) => s.copyWith(contactName: value));
  void updateContactEmail(String value) => _u((s) => s.copyWith(contactEmail: value));
  void updateContactPhone(String value) => _u((s) => s.copyWith(contactPhone: value));
  void updateDescription(String value) => _u((s) => s.copyWith(description: value));

  Future<bool> saveOrUpdate() async {
    final current = state.valueOrNull;
    if (current == null) return false;

    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final user = ref.read(authRepositoryProvider).getCurrentUser();
      if (user == null) throw StateError('No authenticated employer user.');
      final repository = ref.read(employerProfileRepositoryProvider);
      final existing = await repository.fetchByUid(user.uid);
      final now = DateTime.now();
      await repository.upsert(
        EmployerProfile(
          uid: user.uid,
          companyName: current.companyName.trim(),
          location: current.location.trim(),
          contactName: current.contactName.trim(),
          contactEmail: current.contactEmail.trim(),
          contactPhone: current.contactPhone.trim(),
          description: current.description.trim(),
          createdAt: existing?.createdAt ?? now,
          updatedAt: now,
        ),
      );
      return current.copyWith(hasExistingProfile: true);
    });
    return !state.hasError;
  }

  void _u(EmployerProfileFormState Function(EmployerProfileFormState s) mutate) {
    final current = state.valueOrNull ?? EmployerProfileFormState.initial();
    state = AsyncData(mutate(current));
  }
}
