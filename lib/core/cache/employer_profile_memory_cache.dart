import '../../features/employer_profile/domain/models/employer_profile.dart';
import 'memory_ttl_cache.dart';

/// Fast reopen of employer company tab without a full-screen spinner.
final class EmployerProfileMemoryCache {
  EmployerProfileMemoryCache._();

  static final EmployerProfileMemoryCache instance =
      EmployerProfileMemoryCache._();

  static final MemoryTtlCache<EmployerProfile> _cache =
      MemoryTtlCache<EmployerProfile>();

  EmployerProfile? get(String uid) => _cache.get(uid);

  void put(String uid, EmployerProfile profile) => _cache.put(uid, profile);

  void remove(String uid) => _cache.remove(uid);
}
