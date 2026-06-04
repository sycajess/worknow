class DistanceLabelFormatter {
  const DistanceLabelFormatter._();

  static String toKm(double distanceKm) {
    if (distanceKm < 1) {
      final meters = (distanceKm * 1000).round();
      return '$meters m';
    }
    if (distanceKm < 10) {
      return '${distanceKm.toStringAsFixed(1)} km';
    }
    return '${distanceKm.round()} km';
  }

  static String toMiles(double distanceKm) {
    final miles = distanceKm * 0.621371;
    if (miles < 1) {
      final feet = (miles * 5280).round();
      return '$feet ft';
    }
    if (miles < 10) {
      return '${miles.toStringAsFixed(1)} mi';
    }
    return '${miles.round()} mi';
  }
}

