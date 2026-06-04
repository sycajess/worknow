import '../../../../core/geo/models/app_geo_point.dart';
import '../../domain/models/location_permission_state.dart';
import 'nearby_job_item.dart';

class LocationCaptureState {
  const LocationCaptureState({
    required this.permissionState,
    required this.currentPoint,
    required this.isLimitedDiscoveryMode,
    required this.nearbyJobsCount,
    required this.nearbyJobs,
    required this.message,
  });

  factory LocationCaptureState.initial() {
    return const LocationCaptureState(
      permissionState: LocationPermissionState.denied,
      currentPoint: null,
      isLimitedDiscoveryMode: true,
      nearbyJobsCount: null,
      nearbyJobs: [],
      message: null,
    );
  }

  final LocationPermissionState permissionState;
  final AppGeoPoint? currentPoint;
  final bool isLimitedDiscoveryMode;
  final int? nearbyJobsCount;
  final List<NearbyJobItem> nearbyJobs;
  final String? message;

  LocationCaptureState copyWith({
    LocationPermissionState? permissionState,
    AppGeoPoint? currentPoint,
    bool? isLimitedDiscoveryMode,
    int? nearbyJobsCount,
    List<NearbyJobItem>? nearbyJobs,
    String? message,
    bool clearMessage = false,
  }) {
    return LocationCaptureState(
      permissionState: permissionState ?? this.permissionState,
      currentPoint: currentPoint ?? this.currentPoint,
      isLimitedDiscoveryMode: isLimitedDiscoveryMode ?? this.isLimitedDiscoveryMode,
      nearbyJobsCount: nearbyJobsCount ?? this.nearbyJobsCount,
      nearbyJobs: nearbyJobs ?? this.nearbyJobs,
      message: clearMessage ? null : (message ?? this.message),
    );
  }
}

