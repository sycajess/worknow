import '../models/employer_profile.dart';

abstract class EmployerProfileRepository {
  Future<EmployerProfile?> fetchByUid(String uid);

  Future<void> upsert(EmployerProfile profile);
}

