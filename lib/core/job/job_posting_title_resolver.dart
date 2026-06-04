import 'package:cloud_firestore/cloud_firestore.dart';

import '../firestore/firestore_get.dart';

/// Loads a job posting title for display (e.g. video call banner).
Future<String?> resolveJobPostingTitle(
  FirebaseFirestore firestore,
  String? jobId,
) async {
  final id = jobId?.trim() ?? '';
  if (id.isEmpty) return null;
  try {
    final snap = await firestoreGetOnce(
      firestore.collection('job_postings').doc(id),
    );
    if (!snap.exists) return null;
    final title = (snap.data()?['title'] as String?)?.trim() ?? '';
    return title.isEmpty ? null : title;
  } catch (_) {
    return null;
  }
}
