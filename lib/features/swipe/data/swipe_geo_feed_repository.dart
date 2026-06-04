import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/firestore/firestore_get.dart';
import '../../../core/firestore/firestore_snapshot_watch.dart';
import '../../../core/logging/app_logger.dart';
import '../../../core/geo/models/app_geo_point.dart';
import '../../../core/geo/utils/geo_point_parser.dart';
import '../../../core/geo/utils/geo_math.dart';
import '../../geolocation/presentation/utils/distance_label_formatter.dart';
import '../domain/worker_job_swipe_visibility.dart';
import '../presentation/models/swipe_discovery_filters.dart';
import '../presentation/models/swipe_discovery_mode.dart';
import '../presentation/models/swipe_feed_page.dart';
import '../presentation/models/swipe_profile_card_item.dart';

class SwipeFeedRepository {
  SwipeFeedRepository(this._firestore);

  final FirebaseFirestore _firestore;

  static const int slowQueryThresholdMs = 120;
  static const Duration _candidateCacheTtl = Duration(minutes: 15);
  static const Duration _employerMediaCacheTtl = Duration(minutes: 10);
  static const int _minWorkerJobsBeforeExpand = 6;
  static const int _minEmployerWorkersBeforeExpand = 3;
  static const double _maxAutoExpandDistanceKm = 500;

  _CandidateListCache? _candidateCache;
  String? _inFlightCacheKey;
  Future<List<_Candidate>>? _inFlightCandidates;
  int _candidateLoadGeneration = 0;
  final Map<String, _CachedEmployerMedia> _employerMediaCache =
      <String, _CachedEmployerMedia>{};

  WorkerJobSwipeHistory? _cachedSwipeHistory;
  String? _cachedSwipeHistoryUid;
  DateTime? _cachedSwipeHistoryAt;
  static const Duration _swipeHistoryCacheTtl = Duration(minutes: 2);

  static const int _maxFeedDocuments = 50;
  static const int _maxEmployerWorkerProfiles = 120;

  void clearCandidateCache() {
    _candidateLoadGeneration++;
    _candidateCache = null;
    _inFlightCacheKey = null;
    _inFlightCandidates = null;
    _employerMediaCache.clear();
    clearSwipeHistoryCache();
  }

  void clearSwipeHistoryCache() {
    _cachedSwipeHistory = null;
    _cachedSwipeHistoryUid = null;
    _cachedSwipeHistoryAt = null;
  }

  /// Ids that pass swipe history + distance/pay/role filters (full candidate set).
  Future<Set<String>> visibleCandidateIds({
    required SwipeDiscoveryMode mode,
    required String requesterUid,
    required SwipeDiscoveryFilters filters,
    bool forceServer = false,
  }) async {
    final candidates = await _candidatesForMode(
      mode: mode,
      requesterUid: requesterUid,
      filters: filters,
      forceServer: forceServer,
    );
    return candidates
        .map((candidate) => candidate.item.id.trim())
        .where((id) => id.isNotEmpty)
        .toSet();
  }

  /// Live updates when this user records a swipe (hide from deck without refresh).
  Stream<void> watchActorSwipeActions({required String actorUid}) {
    final uid = actorUid.trim();
    if (uid.isEmpty) {
      return const Stream<void>.empty();
    }
    return firestoreMapQuery<void>(
      query: _swipeActions.where('actorUid', isEqualTo: uid),
      mapper: (_) {},
    );
  }

  bool hasFreshCandidateCache({
    required SwipeDiscoveryMode mode,
    required String requesterUid,
    required SwipeDiscoveryFilters filters,
  }) {
    final cacheKey = '${mode.name}|$requesterUid|${_filtersCacheKey(filters)}';
    final cached = _candidateCache;
    return cached != null &&
        cached.key == cacheKey &&
        DateTime.now().difference(cached.createdAt) < _candidateCacheTtl;
  }

  CollectionReference<Map<String, dynamic>> get _jobPostings =>
      _firestore.collection('job_postings');
  CollectionReference<Map<String, dynamic>> get _workerProfiles =>
      _firestore.collection('worker_profiles');
  CollectionReference<Map<String, dynamic>> get _workerGeoPoints =>
      _firestore.collection('worker_geo_points');
  CollectionReference<Map<String, dynamic>> get _jobGeoPoints =>
      _firestore.collection('job_geo_points');
  CollectionReference<Map<String, dynamic>> get _employerProfiles =>
      _firestore.collection('employer_profiles');
  CollectionReference<Map<String, dynamic>> get _swipeActions =>
      _firestore.collection('swipe_actions');

  Future<SwipeFeedPage> fetchPage({
    required int cursor,
    required int pageSize,
    required SwipeDiscoveryFilters filters,
    required SwipeDiscoveryMode mode,
    required String? requesterUid,
    bool forceServer = false,
  }) async {
    final stopwatch = Stopwatch()..start();
    if (requesterUid == null || requesterUid.trim().isEmpty) {
      return const SwipeFeedPage(
        items: <SwipeProfileCardItem>[],
        nextCursor: null,
        hasMore: false,
        scannedCount: 0,
        filteredCount: 0,
        queryDurationMs: 0,
      );
    }

    final candidates = List<_Candidate>.from(
      await _candidatesForMode(
        mode: mode,
        requesterUid: requesterUid.trim(),
        filters: filters,
        forceServer: forceServer,
      ),
    );
    switch (mode) {
      case SwipeDiscoveryMode.workerJobs:
        candidates.sort(_compareWorkerJobCandidates);
      case SwipeDiscoveryMode.employerWorkers:
        candidates.sort(_compareEmployerWorkerCandidates);
    }

    final start = cursor.clamp(0, candidates.length);
    final end = (start + pageSize).clamp(0, candidates.length);
    final pageItems = candidates
        .sublist(start, end)
        .map((candidate) => candidate.item)
        .toList(growable: false);

    stopwatch.stop();
    final hasMore = end < candidates.length;
    return SwipeFeedPage(
      items: pageItems,
      nextCursor: hasMore ? end : null,
      hasMore: hasMore,
      scannedCount: candidates.length,
      filteredCount: candidates.length,
      queryDurationMs: stopwatch.elapsedMilliseconds,
    );
  }

  /// Live Firestore listener on the discovery source collection.
  ///
  /// Worker Discover: active [job_postings]. Employer Talent: [worker_profiles].
  Stream<void> watchDiscoverySource({required SwipeDiscoveryMode mode}) {
    final query = switch (mode) {
      SwipeDiscoveryMode.workerJobs => _jobPostings
          .where('status', isEqualTo: 'active')
          .orderBy('updatedAt', descending: true)
          .limit(_maxFeedDocuments),
      SwipeDiscoveryMode.employerWorkers => _workerProfiles
          .orderBy('updatedAt', descending: true)
          .limit(_maxEmployerWorkerProfiles),
    };
    return firestoreMapQuery<void>(
      query: query,
      mapper: (_) {},
    );
  }

  Future<List<_Candidate>> _candidatesForMode({
    required SwipeDiscoveryMode mode,
    required String requesterUid,
    required SwipeDiscoveryFilters filters,
    bool forceServer = false,
  }) async {
    final cacheKey = '${mode.name}|$requesterUid|${_filtersCacheKey(filters)}';
    final cached = _candidateCache;
    if (cached != null &&
        cached.key == cacheKey &&
        DateTime.now().difference(cached.createdAt) < _candidateCacheTtl) {
      return cached.candidates;
    }

    if (_inFlightCandidates != null && _inFlightCacheKey == cacheKey) {
      return _inFlightCandidates!;
    }

    final loadGeneration = _candidateLoadGeneration;
    _inFlightCacheKey = cacheKey;
    _inFlightCandidates = _loadCandidates(
      mode: mode,
      requesterUid: requesterUid,
      filters: filters,
      cacheKey: cacheKey,
      loadGeneration: loadGeneration,
      forceServer: forceServer,
    );
    try {
      return await _inFlightCandidates!;
    } finally {
      if (_inFlightCacheKey == cacheKey) {
        _inFlightCandidates = null;
        _inFlightCacheKey = null;
      }
    }
  }

  Future<List<_Candidate>> _loadCandidates({
    required SwipeDiscoveryMode mode,
    required String requesterUid,
    required SwipeDiscoveryFilters filters,
    required String cacheKey,
    required int loadGeneration,
    bool forceServer = false,
  }) async {
    final candidates = switch (mode) {
      SwipeDiscoveryMode.workerJobs => await _fetchWorkerJobCandidates(
        requesterUid: requesterUid,
        filters: filters,
        forceServer: forceServer,
      ),
      SwipeDiscoveryMode.employerWorkers => await _fetchEmployerWorkerCandidates(
        requesterUid: requesterUid,
        filters: filters,
      ),
    };

    if (loadGeneration != _candidateLoadGeneration) {
      return const <_Candidate>[];
    }

    final stored = List<_Candidate>.from(candidates);
    _candidateCache = _CandidateListCache(
      key: cacheKey,
      createdAt: DateTime.now(),
      candidates: stored,
    );
    return stored;
  }

  String _filtersCacheKey(SwipeDiscoveryFilters filters) {
    final skills = filters.skills.toList()..sort();
    final windows = filters.availabilityWindows.toList()..sort();
    return '${filters.maxDistanceKm}|${filters.minPay}|${filters.maxPay}|'
        '${filters.roleCategory ?? ''}|${skills.join(',')}|'
        '${windows.join(',')}|${filters.visaStatus ?? ''}|'
        '${filters.sectorCategory ?? ''}|${filters.employerLikeJobId ?? ''}';
  }

  Future<List<_Candidate>> _fetchWorkerJobCandidates({
    required String requesterUid,
    required SwipeDiscoveryFilters filters,
    bool forceServer = false,
  }) async {
    final needsDistance = filters.hasActiveWorkerDistanceFilter;
    final now = DateTime.now();
    const roleLikeCounts = <String, int>{};

    late final List<QueryDocumentSnapshot<Map<String, dynamic>>> rawJobs;
    late final WorkerJobSwipeHistory swipeHistory;
    DocumentSnapshot<Map<String, dynamic>>? workerGeoDoc;
    DocumentSnapshot<Map<String, dynamic>>? workerProfile;

    if (needsDistance) {
      final results = await Future.wait<Object?>([
        _safeWorkerGeoDoc(requesterUid),
        firestoreGetOnce(_workerProfiles.doc(requesterUid), preferCache: true),
        _fetchActiveJobPostings(forceServer: forceServer),
        _fetchWorkerJobSwipeHistoryCached(requesterUid),
      ]);
      workerGeoDoc = results[0] as DocumentSnapshot<Map<String, dynamic>>?;
      workerProfile = results[1] as DocumentSnapshot<Map<String, dynamic>>;
      rawJobs = results[2]! as List<QueryDocumentSnapshot<Map<String, dynamic>>>;
      swipeHistory = results[3]! as WorkerJobSwipeHistory;
    } else {
      final results = await Future.wait<Object>([
        _fetchActiveJobPostings(forceServer: forceServer),
        _fetchWorkerJobSwipeHistoryCached(requesterUid),
      ]);
      rawJobs = results[0] as List<QueryDocumentSnapshot<Map<String, dynamic>>>;
      swipeHistory = results[1] as WorkerJobSwipeHistory;
    }

    final center = workerProfile == null
        ? null
        : _workerCenterFromDocs(workerGeoDoc, workerProfile);
    final workerData = workerProfile?.data() ?? <String, dynamic>{};
    final preferredRoles =
        ((workerData['roleInterests'] as List<dynamic>? ?? const <dynamic>[]))
            .whereType<String>()
            .map((v) => v.trim().toLowerCase())
            .where((v) => v.isNotEmpty)
            .toSet();
    final workerSkills =
        ((workerData['skills'] as List<dynamic>? ?? const <dynamic>[]))
            .whereType<String>()
            .map((v) => v.trim().toLowerCase())
            .where((v) => v.isNotEmpty)
            .toSet();
    final workerAvailability = (workerData['availability'] as String? ?? '')
        .trim()
        .toLowerCase();
    if (rawJobs.isEmpty) {
      appLogger.w(
        '[swipe_feed][live] active_job_postings=0 worker=$requesterUid '
        'activeFilters=${filters.hasActiveFilters}',
      );
      return <_Candidate>[];
    }

    final jobIds = rawJobs.map((doc) => doc.id).toList(growable: false);
    final employerUids = rawJobs
        .map((doc) => (doc.data()['employerUid'] as String? ?? '').trim())
        .where((uid) => uid.isNotEmpty)
        .toSet();
    final Map<String, AppGeoPoint> jobGeoMap;
    final Map<String, _EmployerMedia> employerMedia;
    if (needsDistance) {
      final geoAndMedia = await Future.wait<Object>([
        _fetchGeoPointMap(collection: _jobGeoPoints, ids: jobIds),
        _fetchEmployerMediaMap(employerUids),
      ]);
      jobGeoMap = geoAndMedia[0] as Map<String, AppGeoPoint>;
      employerMedia = geoAndMedia[1] as Map<String, _EmployerMedia>;
    } else {
      jobGeoMap = const <String, AppGeoPoint>{};
      employerMedia = await _fetchEmployerMediaMap(employerUids);
    }
    final roleFilter = filters.roleCategory?.trim().toLowerCase();
    final sectorFilter = filters.sectorCategory?.trim().toLowerCase();
    final requiredSkills = filters.skills
        .map((s) => s.trim().toLowerCase())
        .where((s) => s.isNotEmpty)
        .toSet();
    final scheduleFilters = filters.availabilityWindows
        .map((s) => s.trim().toLowerCase())
        .where((s) => s.isNotEmpty)
        .toSet();
    const employerRatingStats = <String, _RatingStats>{};

    final out = <_Candidate>[];
    for (final doc in rawJobs) {
      if (swipeHistory.shouldHideJob(doc.id, now)) continue;

      final data = doc.data();
      final role = (data['role'] as String? ?? '').trim();
      final pay = (data['pay'] as String? ?? '').trim();
      final schedule = (data['schedule'] as String? ?? '').trim();
      final location = (data['location'] as String? ?? '').trim();
      final requiredSkillsLabel = (data['requiredSkills'] as String? ?? '')
          .trim();
      final description = (data['description'] as String? ?? '').trim();
      final title = (data['title'] as String? ?? '').trim();
      final employerUid = (data['employerUid'] as String? ?? '').trim();

      final normalizedRole = role.toLowerCase();
      final normalizedJobSkills = requiredSkillsLabel
          .split(RegExp(r'[,·•]'))
          .map((s) => s.trim().toLowerCase())
          .where((s) => s.isNotEmpty)
          .toSet();

      if (roleFilter != null &&
          roleFilter.isNotEmpty &&
          normalizedRole != roleFilter) {
        continue;
      }
      if (sectorFilter != null && sectorFilter.isNotEmpty) {
        final jobSector = (data['sector'] as String? ?? '').trim().toLowerCase();
        if (jobSector != sectorFilter) {
          continue;
        }
      }
      if (!_passesPayFilter(pay, filters)) {
        continue;
      }
      if (scheduleFilters.isNotEmpty &&
          !scheduleFilters.any(
            (value) => schedule.toLowerCase().contains(value),
          )) {
        continue;
      }
      if (requiredSkills.isNotEmpty) {
        if (!requiredSkills.every(normalizedJobSkills.contains)) {
          continue;
        }
      }

      final point = jobGeoMap[doc.id] ??
          _fallbackPointFromText(location, near: center);
      final distanceKm = center == null
          ? 0.0
          : GeoMath.distanceKm(center, point);
      final isRemote = _isRemoteJobLocation(location);
      final rolePreferenceMatch =
          preferredRoles.isNotEmpty && preferredRoles.contains(normalizedRole);
      final skillMatchCount = workerSkills.isEmpty
          ? 0
          : workerSkills.intersection(normalizedJobSkills).length;
      final availabilityMatch =
          workerAvailability.isNotEmpty &&
          schedule.toLowerCase().contains(workerAvailability);
      final readyToHirePriority =
          (data['readyToHire'] as bool?) == true ||
          (data['status'] as String? ?? '').toLowerCase() == 'active';
      final behaviorRoleBoost = roleLikeCounts[normalizedRole] ?? 0;

      final employerStats =
          employerRatingStats[employerUid] ?? const _RatingStats.empty();
      final media = employerMedia[employerUid];
      out.add(
        _Candidate(
          distanceKm: distanceKm,
          isRemote: isRemote,
          rolePreferenceMatch: rolePreferenceMatch,
          skillMatchCount: skillMatchCount,
          payValue: _paySortValue(pay),
          availabilityMatch: availabilityMatch,
          readyPriority: readyToHirePriority,
          behaviorRoleBoost: behaviorRoleBoost,
          item: SwipeProfileCardItem(
            id: doc.id,
            title: title.isEmpty ? 'Job Posting' : title,
            role: role.isEmpty ? 'General role' : role,
            payLabel: pay.isEmpty ? 'Pay not set' : pay,
            distanceLabel: _workerJobDistanceLabel(
              location: location,
              distanceKm: distanceKm,
              hasWorkerLocation: center != null,
            ),
            availabilityLabel: schedule.isEmpty ? 'Schedule not set' : schedule,
            skillsLabel: requiredSkillsLabel.isEmpty
                ? 'Skills not specified'
                : requiredSkillsLabel,
            bio: description.isEmpty ? null : description,
            companyName: media?.companyName,
            imageUrl: _resolveJobImageUrl(data, media?.imageUrl),
            companyLogoUrl: media?.imageUrl,
            ratingLabel: employerStats.count > 0
                ? employerStats.average.toStringAsFixed(1)
                : null,
            ratingCount: employerStats.count,
            subjectUid: employerUid.isEmpty ? null : employerUid,
          ),
        ),
      );
    }
    final visible = filters.hasActiveWorkerDistanceFilter
        ? _applyWorkerJobDistanceFilter(out, filters)
        : out;
    if (visible.isEmpty && rawJobs.isNotEmpty) {
      appLogger.w(
        '[swipe_feed][live] jobs_in_db=${rawJobs.length} visible_after_filters=0 '
        'hidden_by_swipe=${rawJobs.length - out.length} '
        'worker=$requesterUid',
      );
    }
    return visible;
  }

  bool _isLiveJobStatus(String? raw) {
    final status = (raw ?? 'active').trim().toLowerCase();
    if (status.isEmpty) return true;
    return status == 'active' || status == 'open' || status == 'live';
  }

  String _workerJobDistanceLabel({
    required String location,
    required double distanceKm,
    required bool hasWorkerLocation,
  }) {
    if (hasWorkerLocation) {
      return '${DistanceLabelFormatter.toKm(distanceKm)} away';
    }
    if (location.isNotEmpty) {
      return location;
    }
    return 'Location available';
  }

  List<_Candidate> _applyWorkerJobDistanceFilter(
    List<_Candidate> candidates,
    SwipeDiscoveryFilters filters,
  ) {
    if (candidates.isEmpty) return candidates;

    List<_Candidate> pick(double maxKm) {
      final seen = <String>{};
      final picked = <_Candidate>[];
      for (final candidate in candidates) {
        if (seen.contains(candidate.item.id)) continue;
        if (candidate.isRemote || candidate.distanceKm <= maxKm) {
          seen.add(candidate.item.id);
          picked.add(candidate);
        }
      }
      return picked;
    }

    var maxKm = filters.maxDistanceKm;
    var filtered = pick(maxKm);
    while (filtered.length < _minWorkerJobsBeforeExpand &&
        maxKm < _maxAutoExpandDistanceKm) {
      var nextKm = maxKm * 2;
      if (nextKm < maxKm + 25) {
        nextKm = maxKm + 25;
      }
      if (nextKm > _maxAutoExpandDistanceKm) {
        nextKm = _maxAutoExpandDistanceKm;
      }
      if (nextKm <= maxKm) break;
      maxKm = nextKm;
      filtered = pick(maxKm);
    }
    if (filtered.isEmpty && candidates.isNotEmpty) {
      final sorted = List<_Candidate>.from(candidates)
        ..sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
      return sorted;
    }
    return filtered;
  }

  Future<List<_Candidate>> _fetchEmployerWorkerCandidates({
    required String requesterUid,
    required SwipeDiscoveryFilters filters,
  }) async {
    final center = await _safeResolveEmployerCenter(requesterUid);

    final defaultRequiredSkills = await _safeResolveEmployerDefaultRequiredSkills(
      requesterUid: requesterUid,
    );
    final defaultScheduleHints = await _safeResolveEmployerDefaultScheduleHints(
      requesterUid: requesterUid,
    );
    final bootstrap = await Future.wait<Object>([
      _safeFetchWorkerProfileDocs(),
      _fetchActorSwipeHistory(requesterUid),
    ]);
    final workerDocs =
        bootstrap[0] as List<QueryDocumentSnapshot<Map<String, dynamic>>>;
    final swipeHistory = bootstrap[1] as _ActorSwipeHistory;
    final applyHardFilters = filters.hasActiveEmployerDiscoveryFilters;
    final contextJobId = filters.employerLikeJobId?.trim() ?? '';

    final rawWorkers = workerDocs;
    if (rawWorkers.isEmpty) return <_Candidate>[];

    final workerUids = rawWorkers.map((doc) => doc.id).toList(growable: false);
    final workerGeoMap = await _fetchGeoPointMap(
      collection: _workerGeoPoints,
      ids: workerUids,
    );
    final normalizedSkills = filters.skills
        .map((s) => s.trim().toLowerCase())
        .where((s) => s.isNotEmpty)
        .toSet();
    final normalizedAvailability = filters.availabilityWindows
        .map((s) => s.trim().toLowerCase())
        .where((s) => s.isNotEmpty)
        .toSet();
    // Job defaults boost ranking only — hard filters apply when the user sets them.
    final scoringSkills = normalizedSkills.isEmpty
        ? defaultRequiredSkills
        : normalizedSkills;
    final scoringAvailability = normalizedAvailability.isEmpty
        ? defaultScheduleHints
        : normalizedAvailability;
    const ratingStats = <String, _RatingStats>{};

    final out = <_Candidate>[];
    final roleFilter = filters.roleCategory?.trim().toLowerCase();
    for (final doc in rawWorkers) {
      if (doc.id == requesterUid) continue;
      // Hide workers already swiped for the selected job (likes and passes).
      // Swipes on other jobs do not remove workers from this deck.
      if (contextJobId.isNotEmpty &&
          swipeHistory.hasSwipedTargetForJob(contextJobId, doc.id)) {
        continue;
      }

      final data = doc.data();
      final name = _workerDisplayNameFromFirestore(data);
      final photoUrl = _workerPhotoUrlFromFirestore(data);
      final location = (data['location'] as String? ?? '').trim();
      final availability = (data['availability'] as String? ?? '').trim();
      final isReadyNow = data['isReadyNow'] as bool? ?? false;
      final roleInterests =
          ((data['roleInterests'] as List<dynamic>? ?? const <dynamic>[]))
              .whereType<String>()
              .map((value) => value.trim())
              .where((value) => value.isNotEmpty)
              .toList(growable: false);
      final skills = ((data['skills'] as List<dynamic>? ?? const <dynamic>[]))
          .whereType<String>()
          .map((value) => value.trim())
          .where((value) => value.isNotEmpty)
          .toList(growable: false);
      final normalizedWorkerSkills =
          skills.map((s) => s.toLowerCase()).toSet();

      if (applyHardFilters) {
        if (roleFilter != null &&
            roleFilter.isNotEmpty &&
            !roleInterests.map((e) => e.toLowerCase()).contains(roleFilter)) {
          continue;
        }
        if (filters.sectorCategory != null &&
            filters.sectorCategory!.trim().isNotEmpty) {
          final workerSector = (data['sector'] as String? ?? '')
              .trim()
              .toLowerCase();
          if (workerSector != filters.sectorCategory!.trim().toLowerCase()) {
            continue;
          }
        }
        if (normalizedSkills.isNotEmpty &&
            !normalizedSkills.every(normalizedWorkerSkills.contains)) {
          continue;
        }
        if (normalizedAvailability.isNotEmpty &&
            !normalizedAvailability.any(
              (value) => availability.toLowerCase().contains(value),
            )) {
          continue;
        }
        if (filters.visaStatus != null &&
            filters.visaStatus!.trim().isNotEmpty) {
          final workerVisa = (data['visaStatus'] as String? ?? '')
              .trim()
              .toLowerCase();
          if (workerVisa != filters.visaStatus!.trim().toLowerCase()) {
            continue;
          }
        }
      }

      final point = workerGeoMap[doc.id] ??
          _fallbackPointFromText(location, near: center);
      final distanceKm = center == null
          ? 0.0
          : GeoMath.distanceKm(center, point);
      final skillMatchCount = scoringSkills.isEmpty
          ? normalizedWorkerSkills.length
          : scoringSkills.intersection(normalizedWorkerSkills).length;
      final availabilityMatch = scoringAvailability.isEmpty
          ? true
          : scoringAvailability.any(
              (value) => availability.toLowerCase().contains(value),
            );
      final workerStats = ratingStats[doc.id] ?? const _RatingStats.empty();
      final ratingScore = workerStats.average;

      final primaryRole = roleInterests.isEmpty
          ? 'Worker'
          : roleInterests.first;
      out.add(
        _Candidate(
          distanceKm: distanceKm,
          skillMatchCount: skillMatchCount,
          availabilityMatch: availabilityMatch,
          ratingScore: ratingScore,
          readyPriority: isReadyNow,
          item: SwipeProfileCardItem(
            id: doc.id,
            title: name.isEmpty ? 'Worker profile' : name,
            role: primaryRole,
            payLabel: 'Pay negotiable',
            distanceLabel: '${DistanceLabelFormatter.toKm(distanceKm)} away',
            availabilityLabel: availability.isEmpty
                ? 'Availability not set'
                : availability,
            skillsLabel: skills.isEmpty
                ? 'Skills not listed'
                : skills.join(', '),
            imageUrl: photoUrl,
            ratingLabel: workerStats.count > 0
                ? ratingScore.toStringAsFixed(1)
                : null,
            ratingCount: workerStats.count,
            subjectUid: doc.id,
            isReadyNow: isReadyNow,
          ),
        ),
      );
    }
    if (!applyHardFilters) {
      return out;
    }
    return _applyEmployerWorkerDistanceFilter(out, filters);
  }

  List<_Candidate> _applyEmployerWorkerDistanceFilter(
    List<_Candidate> candidates,
    SwipeDiscoveryFilters filters,
  ) {
    if (candidates.isEmpty) return candidates;

    List<_Candidate> pick(double maxKm) {
      final seen = <String>{};
      final picked = <_Candidate>[];
      for (final candidate in candidates) {
        if (seen.contains(candidate.item.id)) continue;
        if (candidate.distanceKm <= maxKm) {
          seen.add(candidate.item.id);
          picked.add(candidate);
        }
      }
      return picked;
    }

    var maxKm = filters.maxDistanceKm;
    var filtered = pick(maxKm);
    while (filtered.length < _minEmployerWorkersBeforeExpand &&
        maxKm < _maxAutoExpandDistanceKm) {
      var nextKm = maxKm * 2;
      if (nextKm < maxKm + 25) {
        nextKm = maxKm + 25;
      }
      if (nextKm > _maxAutoExpandDistanceKm) {
        nextKm = _maxAutoExpandDistanceKm;
      }
      if (nextKm <= maxKm) break;
      maxKm = nextKm;
      filtered = pick(maxKm);
    }
    if (filtered.isEmpty && candidates.isNotEmpty) {
      final sorted = List<_Candidate>.from(candidates)
        ..sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
      return sorted;
    }
    return filtered;
  }

  Future<QuerySnapshot<Map<String, dynamic>>> _fetchWorkerProfileDocs() {
    return firestoreQueryOnce(
      _workerProfiles
          .orderBy('updatedAt', descending: true)
          .limit(_maxEmployerWorkerProfiles),
      preferCache: true,
    );
  }

  Future<Set<String>> _resolveEmployerDefaultRequiredSkills({
    required String requesterUid,
  }) async {
    try {
      final snapshot = await firestoreQueryOnce(
        _jobPostings
            .where('employerUid', isEqualTo: requesterUid)
            .where('status', isEqualTo: 'active')
            .orderBy('updatedAt', descending: true)
            .limit(1),
        preferCache: true,
      );
      if (snapshot.docs.isEmpty) return const <String>{};
      final raw =
          (snapshot.docs.first.data()['requiredSkills'] as String? ?? '')
              .trim();
      if (raw.isEmpty) return const <String>{};
      return raw
          .split(RegExp(r'[,·•]'))
          .map((s) => s.trim().toLowerCase())
          .where((s) => s.isNotEmpty)
          .toSet();
    } on FirebaseException catch (e) {
      if (e.code == 'failed-precondition' || e.code == 'permission-denied') {
        return const <String>{};
      }
      rethrow;
    }
  }

  Future<Set<String>> _resolveEmployerDefaultScheduleHints({
    required String requesterUid,
  }) async {
    try {
      final snapshot = await firestoreQueryOnce(
        _jobPostings
            .where('employerUid', isEqualTo: requesterUid)
            .where('status', isEqualTo: 'active')
            .orderBy('updatedAt', descending: true)
            .limit(1),
        preferCache: true,
      );
      if (snapshot.docs.isEmpty) return const <String>{};
      final raw = (snapshot.docs.first.data()['schedule'] as String? ?? '')
          .trim()
          .toLowerCase();
      if (raw.isEmpty) return const <String>{};
      return raw
          .split(RegExp(r'[,·•/]'))
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toSet();
    } on FirebaseException catch (e) {
      if (e.code == 'failed-precondition' || e.code == 'permission-denied') {
        return const <String>{};
      }
      rethrow;
    }
  }

  int _compareWorkerJobCandidates(_Candidate a, _Candidate b) {
    final distance = a.distanceKm.compareTo(b.distanceKm);
    if (distance != 0) return distance;
    final roleMatch =
        (b.rolePreferenceMatch ? 1 : 0) - (a.rolePreferenceMatch ? 1 : 0);
    if (roleMatch != 0) return roleMatch;
    final skills = b.skillMatchCount.compareTo(a.skillMatchCount);
    if (skills != 0) return skills;
    final pay = b.payValue.compareTo(a.payValue);
    if (pay != 0) return pay;
    final ready = (b.readyPriority ? 1 : 0) - (a.readyPriority ? 1 : 0);
    if (ready != 0) return ready;
    return b.behaviorRoleBoost.compareTo(a.behaviorRoleBoost);
  }

  int _compareEmployerWorkerCandidates(_Candidate a, _Candidate b) {
    final skills = b.skillMatchCount.compareTo(a.skillMatchCount);
    if (skills != 0) return skills;
    final availability =
        (b.availabilityMatch ? 1 : 0) - (a.availabilityMatch ? 1 : 0);
    if (availability != 0) return availability;
    final distance = a.distanceKm.compareTo(b.distanceKm);
    if (distance != 0) return distance;
    final ratings = b.ratingScore.compareTo(a.ratingScore);
    if (ratings != 0) return ratings;
    return (b.readyPriority ? 1 : 0) - (a.readyPriority ? 1 : 0);
  }

  Future<DocumentSnapshot<Map<String, dynamic>>?> _safeWorkerGeoDoc(
    String workerUid,
  ) async {
    try {
      return await firestoreGetOnce(
        _workerGeoPoints.doc(workerUid),
        preferCache: true,
      );
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') return null;
      rethrow;
    }
  }

  AppGeoPoint? _workerCenterFromDocs(
    DocumentSnapshot<Map<String, dynamic>>? workerGeoDoc,
    DocumentSnapshot<Map<String, dynamic>> workerProfileDoc,
  ) {
    final pointData = workerGeoDoc?.data();
    if (pointData != null) {
      return _mapToPoint(pointData);
    }

    final location =
        (workerProfileDoc.data()?['location'] as String? ?? '').trim();
    if (location.isEmpty) return null;
    return _fallbackPointFromText(location);
  }

  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> _fetchActiveJobPostings({
    bool forceServer = false,
  }) async {
    final preferCache = !forceServer;
    final orderedActive = _jobPostings
        .where('status', isEqualTo: 'active')
        .orderBy('updatedAt', descending: true)
        .limit(_maxFeedDocuments);
    try {
      final snapshot = await firestoreQueryOnce(orderedActive, preferCache: preferCache);
      if (snapshot.docs.isNotEmpty) {
        return snapshot.docs;
      }
    } on FirebaseException catch (e) {
      if (e.code != 'failed-precondition') rethrow;
      final fallback = await firestoreQueryOnce(
        _jobPostings
            .where('status', isEqualTo: 'active')
            .limit(_maxFeedDocuments),
        preferCache: preferCache,
      );
      if (fallback.docs.isNotEmpty) {
        return fallback.docs;
      }
    }

    // Jobs missing `status` (or legacy values) are excluded by the query above.
    final recent = await firestoreQueryOnce(
      _jobPostings.orderBy('updatedAt', descending: true).limit(_maxFeedDocuments),
      preferCache: preferCache,
    );
    return recent.docs
        .where((doc) => _isLiveJobStatus(doc.data()['status'] as String?))
        .toList(growable: false);
  }

  Future<WorkerJobSwipeHistory> _fetchWorkerJobSwipeHistoryCached(
    String actorUid,
  ) async {
    final cachedAt = _cachedSwipeHistoryAt;
    if (_cachedSwipeHistoryUid == actorUid &&
        _cachedSwipeHistory != null &&
        cachedAt != null &&
        DateTime.now().difference(cachedAt) < _swipeHistoryCacheTtl) {
      return _cachedSwipeHistory!;
    }

    final history = await _fetchWorkerJobSwipeHistory(actorUid);
    _cachedSwipeHistoryUid = actorUid;
    _cachedSwipeHistory = history;
    _cachedSwipeHistoryAt = DateTime.now();
    return history;
  }

  Future<WorkerJobSwipeHistory> _fetchWorkerJobSwipeHistory(
    String actorUid,
  ) async {
    try {
      final snapshot = await firestoreQueryFromServer(
        _swipeActions.where('actorUid', isEqualTo: actorUid),
      );
      return WorkerJobSwipeHistory.fromSwipeDocs(
        snapshot.docs.map((doc) => doc.data()),
      );
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied' || e.code == 'failed-precondition') {
        return WorkerJobSwipeHistory.fromSwipeDocs(const Iterable.empty());
      }
      rethrow;
    }
  }

  Future<_ActorSwipeHistory> _fetchActorSwipeHistory(String actorUid) async {
    try {
      final snapshot = await firestoreQueryFromServer(
        _swipeActions.where('actorUid', isEqualTo: actorUid),
      );
      final targetsByJobId = <String, Set<String>>{};
      for (final doc in snapshot.docs) {
        final data = doc.data();
        final jobId = (data['jobId'] as String? ?? '').trim();
        final targetUid = (data['targetUid'] as String? ?? '').trim();
        if (jobId.isEmpty || targetUid.isEmpty) continue;
        targetsByJobId.putIfAbsent(jobId, () => <String>{}).add(targetUid);
      }
      return _ActorSwipeHistory(targetsByJobId: targetsByJobId);
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied' || e.code == 'failed-precondition') {
        return const _ActorSwipeHistory.empty();
      }
      rethrow;
    }
  }

  Future<AppGeoPoint?> _safeResolveEmployerCenter(String employerUid) async {
    try {
      return await _resolveEmployerCenter(employerUid);
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied' ||
          e.code == 'failed-precondition' ||
          e.code == 'unavailable') {
        return null;
      }
      rethrow;
    }
  }

  Future<Set<String>> _safeResolveEmployerDefaultRequiredSkills({
    required String requesterUid,
  }) async {
    try {
      return await _resolveEmployerDefaultRequiredSkills(
        requesterUid: requesterUid,
      );
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied' ||
          e.code == 'failed-precondition' ||
          e.code == 'unavailable') {
        return const <String>{};
      }
      rethrow;
    }
  }

  Future<Set<String>> _safeResolveEmployerDefaultScheduleHints({
    required String requesterUid,
  }) async {
    try {
      return await _resolveEmployerDefaultScheduleHints(
        requesterUid: requesterUid,
      );
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied' ||
          e.code == 'failed-precondition' ||
          e.code == 'unavailable') {
        return const <String>{};
      }
      rethrow;
    }
  }

  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>>
      _safeFetchWorkerProfileDocs() async {
    try {
      final snapshot = await _fetchWorkerProfileDocs();
      return snapshot.docs;
    } on FirebaseException catch (e) {
      if (e.code == 'failed-precondition' || e.code == 'unavailable') {
        final fallback = await firestoreQueryOnce(
          _workerProfiles.limit(_maxEmployerWorkerProfiles),
          preferCache: true,
        );
        return fallback.docs;
      }
      rethrow;
    }
  }

  Future<AppGeoPoint?> _resolveEmployerCenter(String employerUid) async {
    try {
      final jobPointDocs = await firestoreQueryOnce(
        _jobGeoPoints
            .where('ownerUid', isEqualTo: employerUid)
            .orderBy('updatedAt', descending: true)
            .limit(1),
        preferCache: true,
      );
      if (jobPointDocs.docs.isNotEmpty) {
        return _mapToPoint(jobPointDocs.docs.first.data());
      }
    } on FirebaseException catch (e) {
      if (e.code == 'failed-precondition') {
        try {
          final fallback = await firestoreQueryOnce(
            _jobGeoPoints.where('ownerUid', isEqualTo: employerUid).limit(1),
            preferCache: true,
          );
          if (fallback.docs.isNotEmpty) {
            return _mapToPoint(fallback.docs.first.data());
          }
        } on FirebaseException catch (inner) {
          if (inner.code != 'permission-denied') rethrow;
        }
      } else if (e.code != 'permission-denied' && e.code != 'unavailable') {
        rethrow;
      }
    }

    final employerDoc = await firestoreGetOnce(
      _employerProfiles.doc(employerUid),
      preferCache: true,
    );
    final location = (employerDoc.data()?['location'] as String? ?? '').trim();
    if (location.isNotEmpty) {
      return _fallbackPointFromText(location);
    }

    try {
      final jobs = await _jobPostings
          .where('employerUid', isEqualTo: employerUid)
          .where('status', isEqualTo: 'active')
          .limit(1)
          .get();
      if (jobs.docs.isNotEmpty) {
        final jobLocation =
            (jobs.docs.first.data()['location'] as String? ?? '').trim();
        if (jobLocation.isNotEmpty) {
          return _fallbackPointFromText(jobLocation);
        }
      }
    } on FirebaseException catch (e) {
      if (e.code != 'permission-denied' && e.code != 'failed-precondition') {
        rethrow;
      }
    }

    return null;
  }

  Future<Map<String, AppGeoPoint>> _fetchGeoPointMap({
    required CollectionReference<Map<String, dynamic>> collection,
    required List<String> ids,
  }) async {
    if (ids.isEmpty) return const <String, AppGeoPoint>{};

    final out = <String, AppGeoPoint>{};
    const int chunkSize = 30;
    final chunks = <List<String>>[];
    for (var i = 0; i < ids.length; i += chunkSize) {
      chunks.add(ids.sublist(i, (i + chunkSize).clamp(0, ids.length)));
    }

    try {
      final chunkResults = await Future.wait(
        chunks.map(
          (chunk) => firestoreQueryOnce(
            collection.where(FieldPath.documentId, whereIn: chunk),
            preferCache: true,
          ),
        ),
      );
      for (final snapshot in chunkResults) {
        for (final doc in snapshot.docs) {
          out[doc.id] = _mapToPoint(doc.data());
        }
      }
    } on FirebaseException catch (e) {
      if (e.code != 'permission-denied') rethrow;
    }
    return out;
  }

  AppGeoPoint _mapToPoint(Map<String, dynamic> data) {
    return AppGeoPoint(
      latitude: (data['lat'] as num?)?.toDouble() ?? 0,
      longitude: (data['lng'] as num?)?.toDouble() ?? 0,
    );
  }

  AppGeoPoint _fallbackPointFromText(String text, {AppGeoPoint? near}) {
    final parsed = GeoPointParser.tryParseLatLng(text);
    if (parsed != null) return parsed;
    final normalized = text.trim().toLowerCase();
    if (normalized.isEmpty) {
      return near ?? const AppGeoPoint(latitude: 0, longitude: 0);
    }
    var hash = 0;
    for (final code in normalized.codeUnits) {
      hash = (hash * 31 + code) & 0x7fffffff;
    }
    final lat = -50 + ((hash % 10000) / 10000.0) * 100.0;
    final lon = -170 + (((hash ~/ 10000) % 10000) / 10000.0) * 340.0;
    if (near == null) {
      return AppGeoPoint(latitude: lat, longitude: lon);
    }
    final jitterLat = ((hash % 2001) - 1000) / 1000.0 * 0.08;
    final jitterLon = ((((hash ~/ 2001) % 2001) - 1000) / 1000.0) * 0.08;
    return AppGeoPoint(
      latitude: (near.latitude + jitterLat).clamp(-85.0, 85.0),
      longitude: (near.longitude + jitterLon).clamp(-179.9, 179.9),
    );
  }

  String? _nullableImageUrl(String? raw) {
    final trimmed = raw?.trim() ?? '';
    return trimmed.isEmpty ? null : trimmed;
  }

  String? _resolveJobImageUrl(
    Map<String, dynamic> data,
    String? employerImageUrl,
  ) {
    final jobImage = _nullableImageUrl(data['imageUrl'] as String?);
    if (jobImage != null) return jobImage;
    final cover = _nullableImageUrl(data['coverImageUrl'] as String?);
    if (cover != null) return cover;
    return _nullableImageUrl(employerImageUrl);
  }

  Future<Map<String, _EmployerMedia>> _fetchEmployerMediaMap(
    Set<String> uids,
  ) async {
    if (uids.isEmpty) return const {};

    final now = DateTime.now();
    final out = <String, _EmployerMedia>{};
    final missing = <String>[];

    for (final uid in uids) {
      final cached = _employerMediaCache[uid];
      if (cached != null &&
          now.difference(cached.createdAt) < _employerMediaCacheTtl) {
        out[uid] = cached.media;
      } else {
        missing.add(uid);
      }
    }
    if (missing.isEmpty) return out;

    const chunkSize = 10;
    final chunks = <List<String>>[];
    for (var i = 0; i < missing.length; i += chunkSize) {
      chunks.add(missing.sublist(i, math.min(i + chunkSize, missing.length)));
    }

    final snapshots = await Future.wait(
      chunks.map(
        (chunk) => firestoreQueryOnce(
          _employerProfiles.where(FieldPath.documentId, whereIn: chunk),
          preferCache: true,
        ),
      ),
    );

    for (final snap in snapshots) {
      for (final doc in snap.docs) {
        final media = _employerMediaFromData(doc.data());
        out[doc.id] = media;
        _employerMediaCache[doc.id] = _CachedEmployerMedia(
          media: media,
          createdAt: now,
        );
      }
    }
    return out;
  }

  _EmployerMedia _employerMediaFromData(Map<String, dynamic> data) {
    final companyName = (data['companyName'] as String? ?? '').trim();
    return _EmployerMedia(
      imageUrl: _nullableImageUrl(data['logoUrl'] as String?),
      companyName: companyName.isEmpty ? null : companyName,
    );
  }

  double _parseNumber(String raw) {
    final match = RegExp(r'(\d+(\.\d+)?)').firstMatch(raw);
    if (match == null) return 0;
    return double.tryParse(match.group(1) ?? '') ?? 0;
  }

  bool _isRemoteJobLocation(String location) {
    final normalized = location.trim().toLowerCase();
    return normalized.contains('remote') || normalized.contains('work from home');
  }

  bool _isAnnualPayLabel(String pay) {
    final normalized = pay.trim().toLowerCase();
    return normalized.contains('per year') ||
        normalized.contains('/year') ||
        normalized.contains('annum') ||
        normalized.contains('annual') ||
        normalized.contains('p.a.');
  }

  bool _passesPayFilter(String pay, SwipeDiscoveryFilters filters) {
    if (pay.trim().isEmpty) return true;
    if (_isAnnualPayLabel(pay)) return true;
    final numericPay = _parseNumber(pay);
    return numericPay >= filters.minPay && numericPay <= filters.maxPay;
  }

  double _paySortValue(String pay) => _parseNumber(pay);
}

class _CandidateListCache {
  _CandidateListCache({
    required this.key,
    required this.createdAt,
    required this.candidates,
  });

  final String key;
  final DateTime createdAt;
  final List<_Candidate> candidates;
}

String _workerDisplayNameFromFirestore(Map<String, dynamic> data) {
  final first = (data['firstName'] as String? ?? '').trim();
  final middle = (data['middleName'] as String? ?? '').trim();
  final last = (data['lastName'] as String? ?? '').trim();
  final parts = [first, middle, last].where((p) => p.isNotEmpty);
  if (parts.isNotEmpty) return parts.join(' ');
  return (data['name'] as String? ?? '').trim();
}

String? _workerPhotoUrlFromFirestore(Map<String, dynamic> data) {
  final url = (data['photoUrl'] as String? ?? '').trim();
  return url.isEmpty ? null : url;
}

class _CachedEmployerMedia {
  const _CachedEmployerMedia({required this.media, required this.createdAt});

  final _EmployerMedia media;
  final DateTime createdAt;
}

class _EmployerMedia {
  const _EmployerMedia({this.imageUrl, this.companyName});

  final String? imageUrl;
  final String? companyName;
}

class _RatingStats {
  const _RatingStats({required this.average, required this.count});
  const _RatingStats.empty() : average = 0, count = 0;

  final double average;
  final int count;
}

class _ActorSwipeHistory {
  const _ActorSwipeHistory({
    required this.targetsByJobId,
  });

  const _ActorSwipeHistory.empty() : targetsByJobId = const {};

  final Map<String, Set<String>> targetsByJobId;

  bool hasSwipedTargetForJob(String jobId, String targetId) {
    final normalizedJobId = jobId.trim();
    final normalizedTargetId = targetId.trim();
    if (normalizedJobId.isEmpty || normalizedTargetId.isEmpty) return false;
    return targetsByJobId[normalizedJobId]?.contains(normalizedTargetId) ??
        false;
  }
}

class _Candidate {
  const _Candidate({
    required this.distanceKm,
    required this.item,
    this.isRemote = false,
    this.rolePreferenceMatch = false,
    this.skillMatchCount = 0,
    this.payValue = 0,
    this.availabilityMatch = false,
    this.ratingScore = 0,
    this.readyPriority = false,
    this.behaviorRoleBoost = 0,
  });

  final double distanceKm;
  final bool isRemote;
  final SwipeProfileCardItem item;
  final bool rolePreferenceMatch;
  final int skillMatchCount;
  final double payValue;
  final bool availabilityMatch;
  final double ratingScore;
  final bool readyPriority;
  final int behaviorRoleBoost;
}
