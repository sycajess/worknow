import '../../features/worker_profile/domain/models/worker_profile.dart';
import 'memory_ttl_cache.dart';

/// Fast reopen of worker profile tab without a full-screen spinner.
final class WorkerProfileMemoryCache {
  WorkerProfileMemoryCache._();

  static final WorkerProfileMemoryCache instance = WorkerProfileMemoryCache._();

  static final MemoryTtlCache<WorkerProfile> _cache = MemoryTtlCache<WorkerProfile>();

  WorkerProfile? get(String uid) => _cache.get(uid);

  void put(String uid, WorkerProfile profile) => _cache.put(uid, profile);

  void remove(String uid) => _cache.remove(uid);
}
