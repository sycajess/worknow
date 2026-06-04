import '../../../../core/geo/models/app_geo_point.dart';
import '../models/geo_indexed_point.dart';

abstract class GeoDiscoveryRepository {
  Future<void> saveWorkerGeoPoint({
    required String workerUid,
    required AppGeoPoint point,
  });

  Future<void> saveJobGeoPoint({
    required String jobId,
    required String employerUid,
    required AppGeoPoint point,
  });

  Future<List<GeoIndexedPoint>> findNearbyJobs({
    required AppGeoPoint center,
    required double radiusKm,
    int limit = 50,
  });
}

