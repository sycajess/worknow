import 'dart:math' as math;

import '../models/app_geo_point.dart';

class GeoMath {
  const GeoMath._();

  static const double _earthRadiusKm = 6371.0;

  static double distanceKm(AppGeoPoint a, AppGeoPoint b) {
    final dLat = _degToRad(b.latitude - a.latitude);
    final dLon = _degToRad(b.longitude - a.longitude);

    final lat1 = _degToRad(a.latitude);
    final lat2 = _degToRad(b.latitude);

    final hav = _hav(dLat) + _hav(dLon) * math.cos(lat1) * math.cos(lat2);
    final arc = 2 * math.asin(math.sqrt(hav.clamp(0, 1)));
    return _earthRadiusKm * arc;
  }

  static ({double minLat, double maxLat, double minLon, double maxLon}) boundingBox({
    required AppGeoPoint center,
    required double radiusKm,
  }) {
    final latDelta = radiusKm / 111.0;
    final lonDelta = radiusKm /
        (111.0 * math.cos(_degToRad(center.latitude)).clamp(0.1, 1.0));

    return (
      minLat: center.latitude - latDelta,
      maxLat: center.latitude + latDelta,
      minLon: center.longitude - lonDelta,
      maxLon: center.longitude + lonDelta,
    );
  }

  static double _degToRad(double deg) => deg * (math.pi / 180.0);
  static double _hav(double rad) => (1 - math.cos(rad)) / 2;
}

