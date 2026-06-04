import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/firestore/firestore_get.dart';
import '../../../../core/firestore/firestore_web_queue.dart';
import '../../../../core/logging/app_logger.dart';
import '../../domain/models/job_posting.dart';
import '../../domain/models/job_posting_status.dart';
import '../../domain/repositories/job_posting_repository.dart';
import '../mappers/job_posting_mapper.dart';

class FirebaseJobPostingRepository implements JobPostingRepository {
  FirebaseJobPostingRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection('job_postings');

  @override
  Stream<List<JobPosting>> watchByEmployerUid(String employerUid) {
    final uid = employerUid.trim();
    if (uid.isEmpty) {
      return Stream.value(const <JobPosting>[]);
    }

    if (!kIsWeb) {
      return _employerJobsQuery(uid).snapshots().asyncMap((snapshot) async {
        final jobs = _mapJobPostingSnapshot(snapshot);
        if (jobs.isNotEmpty) return jobs;
        return _loadEmployerJobsForUid(uid, preferCache: true);
      });
    }

    return Stream.multi((controller) {
      Timer? timer;

      Future<void> emit({required bool preferCache}) async {
        try {
          final jobs = await _loadEmployerJobsForUid(
            uid,
            preferCache: preferCache,
          );
          if (!controller.isClosed) {
            controller.add(jobs);
          }
        } catch (error, stackTrace) {
          if (!controller.isClosed) {
            controller.addError(error, stackTrace);
          }
        }
      }

      controller.onListen = () {
        unawaited(emit(preferCache: false));
        timer = Timer.periodic(const Duration(seconds: 3), (_) {
          unawaited(emit(preferCache: true));
        });
      };

      controller.onCancel = () {
        timer?.cancel();
      };
    });
  }

  /// One-shot fetch for pull-to-refresh and post-login seed.
  Future<List<JobPosting>> fetchByEmployerUid(
    String employerUid, {
    bool forceServer = false,
  }) {
    return _loadEmployerJobsForUid(
      employerUid.trim(),
      preferCache: !forceServer,
    );
  }

  Query<Map<String, dynamic>> _employerJobsQuery(String employerUid) {
    return _collection
        .where('employerUid', isEqualTo: employerUid)
        .orderBy('updatedAt', descending: true);
  }

  /// Loads all postings for an employer, including docs missing [updatedAt].
  Future<List<JobPosting>> _loadEmployerJobsForUid(
    String employerUid, {
    required bool preferCache,
  }) async {
    if (employerUid.isEmpty) return const <JobPosting>[];

    final byId = <String, JobPosting>{};

    Future<void> mergeSnapshot(QuerySnapshot<Map<String, dynamic>> snap) async {
      for (final doc in snap.docs) {
        final data = doc.data();
        final docEmployer = (data['employerUid'] as String? ?? '').trim();
        if (docEmployer != employerUid) continue;
        byId[doc.id] = JobPostingMapper.fromMap(data, id: doc.id);
      }
    }

    try {
      await mergeSnapshot(
        await firestoreQueryOnce(
          _employerJobsQuery(employerUid),
          preferCache: preferCache,
        ),
      );
    } on FirebaseException catch (e) {
      if (e.code != 'failed-precondition') {
        appLogger.w('[employer_jobs] ordered query failed: $e');
      }
    }

    if (byId.isEmpty) {
      try {
        await mergeSnapshot(
          await firestoreQueryOnce(
            _collection.where('employerUid', isEqualTo: employerUid),
            preferCache: preferCache,
          ),
        );
      } on FirebaseException catch (e) {
        appLogger.w('[employer_jobs] fallback query failed: $e');
        rethrow;
      }
    }

    final jobs = byId.values.toList(growable: false)
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return jobs;
  }

  List<JobPosting> _mapJobPostingSnapshot(
    QuerySnapshot<Map<String, dynamic>> snapshot,
  ) {
    return snapshot.docs
        .map((doc) => JobPostingMapper.fromMap(doc.data(), id: doc.id))
        .toList(growable: false);
  }

  @override
  Future<JobPosting?> fetchById(String jobId) async {
    final snapshot = await _collection.doc(jobId).get();
    final data = snapshot.data();
    if (data == null) return null;
    return JobPostingMapper.fromMap(data, id: snapshot.id);
  }

  @override
  Future<void> upsert(JobPosting posting) {
    return firestoreSetMerge(
      _collection.doc(posting.id),
      JobPostingMapper.toMap(posting),
    );
  }

  @override
  Future<void> updateStatus({
    required String jobId,
    required JobPostingStatus status,
  }) {
    return _collection.doc(jobId).update(
      <String, dynamic>{
        'status': status.value,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      },
    );
  }

  @override
  Future<void> delete(String jobId) {
    return _collection.doc(jobId).delete();
  }
}

