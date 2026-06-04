import '../models/app_geo_point.dart';

class GeoPointParser {
  const GeoPointParser._();

  static AppGeoPoint? tryParseLatLng(String raw) {
    final text = raw.trim();
    if (text.isEmpty) return null;
    final match = RegExp(
      r'^\s*(-?\d+(?:\.\d+)?)\s*[, ]\s*(-?\d+(?:\.\d+)?)\s*$',
    ).firstMatch(text);
    if (match == null) return null;
    final lat = double.tryParse(match.group(1) ?? '');
    final lng = double.tryParse(match.group(2) ?? '');
    if (lat == null || lng == null) return null;
    if (lat < -90 || lat > 90 || lng < -180 || lng > 180) return null;
    return AppGeoPoint(latitude: lat, longitude: lng);
  }
}
