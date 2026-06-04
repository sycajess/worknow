import '../../../../core/geo/models/app_geo_point.dart';

class GeoIndexedPoint {
  const GeoIndexedPoint({
    required this.entityId,
    required this.ownerUid,
    required this.point,
    required this.updatedAt,
  });

  final String entityId;
  final String ownerUid;
  final AppGeoPoint point;
  final DateTime updatedAt;
}

