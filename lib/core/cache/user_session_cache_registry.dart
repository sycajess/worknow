import '../../features/chat/data/chat_conversations_list_cache.dart';
import '../../features/contracts_payroll/data/employer_contracts_list_cache.dart';
import '../../features/contracts_payroll/data/employer_shift_logs_list_cache.dart';
import '../../features/contracts_payroll/data/worker_contracts_list_cache.dart';
import '../../features/contracts_payroll/data/worker_shift_logs_list_cache.dart';
import '../../features/job_posting/data/employer_job_postings_list_cache.dart';
import '../../features/swipe/data/mutual_match_hint_store.dart';
import '../../features/swipe/presentation/mutual_match_celebration_session.dart';
import '../routing/user_role_session_cache.dart';
import '../nav/worker_nav_seen_store.dart';
import '../nav/employer_nav_seen_store.dart';
import 'employer_profile_memory_cache.dart';
import 'precomputed_swipe_feed_cache.dart';
import 'worker_profile_memory_cache.dart';

/// Clears in-memory caches tied to a single authenticated user.
///
/// Does not clear shared app caches (see [AppCachePolicy.sharedCaches]).
final class UserSessionCacheRegistry {
  UserSessionCacheRegistry._();

  static final UserSessionCacheRegistry instance = UserSessionCacheRegistry._();

  /// Drops all cached documents and lists keyed by [userId].
  void clearForUser(
    String userId, {
    MutualMatchHintStore? mutualMatchHintStore,
  }) {
    final uid = userId.trim();
    if (uid.isEmpty) return;

    WorkerProfileMemoryCache.instance.remove(uid);
    EmployerProfileMemoryCache.instance.remove(uid);
    EmployerJobPostingsListCache.instance.clearForEmployer(uid);
    PrecomputedSwipeFeedCache.instance.clearForUser(uid);
    ChatConversationsListCache.instance.clearForUser(uid);
    WorkerContractsListCache.instance.clearForWorker(uid);
    EmployerContractsListCache.instance.clearForEmployer(uid);
    WorkerShiftLogsListCache.instance.clearForWorker(uid);
    EmployerShiftLogsListCache.instance.clearForEmployer(uid);
    UserRoleSessionCache.clear(uid);
    WorkerNavSeenStore.instance.clearForUser(uid);
    EmployerNavSeenStore.instance.clearForUser(uid);
    MutualMatchCelebrationSession.instance.clear();

    final hintStore = mutualMatchHintStore;
    if (hintStore != null) {
      hintStore.clearForUser(uid);
    }
  }
}
