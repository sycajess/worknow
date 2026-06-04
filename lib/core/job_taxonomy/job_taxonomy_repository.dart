import 'package:cloud_firestore/cloud_firestore.dart';

import 'job_taxonomy.dart';

/// Loads taxonomy from Firestore `config/job_taxonomy` with bundled fallback.
class JobTaxonomyRepository {
  JobTaxonomyRepository(this._firestore);

  final FirebaseFirestore _firestore;

  static const String documentPath = 'config/job_taxonomy';

  Future<JobTaxonomy> fetch() async {
    try {
      final snapshot = await _firestore.doc(documentPath).get();
      final data = snapshot.data();
      if (data != null && data.isNotEmpty) {
        return JobTaxonomy.fromMap(data);
      }
    } catch (_) {
      // Permission denied or offline — use bundled lists.
    }
    return JobTaxonomy.defaults();
  }
}
