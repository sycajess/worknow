import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/geo/models/app_geo_point.dart';
import '../../../../core/geo/utils/geo_math.dart';
import '../../domain/models/geo_indexed_point.dart';
import '../../domain/repositories/geo_discovery_repository.dart';

class FirebaseGeoDiscoveryRepository implements GeoDiscoveryRepository {
  FirebaseGeoDiscoveryRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _workerCollection =>
      _firestore.collection('worker_geo_points');
  CollectionReference<Map<String, dynamic>> get _jobCollection =>
      _firestore.collection('job_geo_points');

  @override
  Future<void> saveWorkerGeoPoint({
    required String workerUid,
    required AppGeoPoint point,
  }) {
    return _workerCollection.doc(workerUid).set(
      <String, dynamic>{
        'entityId': workerUid,
        'ownerUid': workerUid,
        'lat': point.latitude,
        'lng': point.longitude,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      },
      SetOptions(merge: true),
    );
  }

  @override
  Future<void> saveJobGeoPoint({
    required String jobId,
    required String employerUid,
    required AppGeoPoint point,
  }) {
    return _jobCollection.doc(jobId).set(
      <String, dynamic>{
        'entityId': jobId,
        'ownerUid': employerUid,
        'lat': point.latitude,
        'lng': point.longitude,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      },
      SetOptions(merge: true),
    );
  }

  @override
  Future<List<GeoIndexedPoint>> findNearbyJobs({
    required AppGeoPoint center,
    required double radiusKm,
    int limit = 50,
  }) async {
    final box = GeoMath.boundingBox(center: center, radiusKm: radiusKm);
    final query = await _jobCollection
        .where('lat', isGreaterThanOrEqualTo: box.minLat)
        .where('lat', isLessThanOrEqualTo: box.maxLat)
        .where('lng', isGreaterThanOrEqualTo: box.minLon)
        .where('lng', isLessThanOrEqualTo: box.maxLon)
        .limit(limit)
        .get();

    final records = query.docs
        .map((doc) {
          final d = doc.data();
          final point = AppGeoPoint(
            latitude: (d['lat'] as num?)?.toDouble() ?? 0,
            longitude: (d['lng'] as num?)?.toDouble() ?? 0,
          );
          final distance = GeoMath.distanceKm(center, point);
          if (distance > radiusKm) {
            return null;
          }
          return GeoIndexedPoint(
            entityId: (d['entityId'] as String?) ?? doc.id,
            ownerUid: (d['ownerUid'] as String?) ?? '',
            point: point,
            updatedAt: _toDateTime(d['updatedAt']),
          );
        })
        .whereType<GeoIndexedPoint>()
        .toList(growable: false);
    return records;
  }

  DateTime _toDateTime(Object? raw) {
    if (raw is Timestamp) return raw.toDate();
    if (raw is DateTime) return raw;
    return DateTime.now();
  }
}

