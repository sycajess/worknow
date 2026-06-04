/// Documents which in-memory caches are user-scoped vs shared across accounts.
///
/// On sign-out, only [UserSessionCacheRegistry.clearForUser] targets are cleared.
/// Shared caches must never be wiped on logout.
abstract final class AppCachePolicy {
  /// Per-account: profile, jobs list, swipe deck, chats, contracts, role session.
  static const userScopedCaches = <String>[
    'WorkerProfileMemoryCache',
    'EmployerProfileMemoryCache',
    'EmployerJobPostingsListCache',
    'PrecomputedSwipeFeedCache (live discovery deck)',
    'ChatConversationsListCache',
    'WorkerContractsListCache',
    'EmployerContractsListCache',
    'WorkerShiftLogsListCache',
    'EmployerShiftLogsListCache',
    'UserRoleSessionCache',
    'MutualMatchHintStore (per-uid keys)',
    'SwipeFeedRepository in-memory candidate/swipe history (via provider invalidate)',
  ];

  /// Kept on logout: public discovery data, taxonomy, employer media resolved by id.
  static const sharedCaches = <String>[
    'HospitalitySkillsCache (device catalog)',
    'activeJobPostingsProvider / public job_postings stream',
    'SwipeFeedRepository employer media map (keyed by employer uid, not viewer)',
    'Firestore SDK persistence (auth-scoped by security rules)',
  ];
}
