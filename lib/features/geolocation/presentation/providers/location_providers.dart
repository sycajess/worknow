import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../../../core/geo/models/app_geo_point.dart';
import '../../../../core/geo/utils/geo_math.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/models/location_permission_state.dart';
import '../models/location_capture_state.dart';
import '../models/nearby_job_item.dart';
import '../utils/distance_label_formatter.dart';
import 'geo_discovery_providers.dart';

final geolocatorPlatformProvider = Provider<GeolocatorPlatform>(
  (ref) => GeolocatorPlatform.instance,
);

final locationCaptureControllerProvider =
    AutoDisposeAsyncNotifierProvider<
      LocationCaptureController,
      LocationCaptureState
    >(LocationCaptureController.new);

class LocationCaptureController
    extends AutoDisposeAsyncNotifier<LocationCaptureState> {
  @override
  Future<LocationCaptureState> build() async {
    return _resolveCurrentState();
  }

  Future<void> requestPermissionAndCapture() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_requestAndCapture);
  }

  Future<void> refreshCurrentLocation() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_resolveCurrentState);
  }

  Future<void> saveCurrentWorkerGeoPoint() async {
    final current = state.valueOrNull;
    if (current?.currentPoint == null) {
      return;
    }
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final user = ref.read(authRepositoryProvider).getCurrentUser();
      if (user == null) {
        return current!.copyWith(
          message: 'You must be signed in to store location.',
        );
      }
      await ref
          .read(geoDiscoveryRepositoryProvider)
          .saveWorkerGeoPoint(
            workerUid: user.uid,
            point: current!.currentPoint!,
          );
      return current.copyWith(message: 'Worker geo point saved to Firestore.');
    });
  }

  void setManualLocation({
    required double latitude,
    required double longitude,
  }) {
    final current = state.valueOrNull ?? LocationCaptureState.initial();
    state = AsyncData(
      current.copyWith(
        currentPoint: AppGeoPoint(latitude: latitude, longitude: longitude),
        isLimitedDiscoveryMode: false,
        message: 'Manual location set. Discovery will use these coordinates.',
      ),
    );
  }

  Future<void> findNearbyJobs({double radiusKm = 10}) async {
    final current = state.valueOrNull;
    if (current?.currentPoint == null) {
      return;
    }
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final jobs = await ref
          .read(geoDiscoveryRepositoryProvider)
          .findNearbyJobs(center: current!.currentPoint!, radiusKm: radiusKm);
      final nearbyItems =
          jobs
              .map((job) {
                final distanceKm = GeoMath.distanceKm(
                  current.currentPoint!,
                  job.point,
                );
                return NearbyJobItem(
                  jobId: job.entityId,
                  distanceKm: distanceKm,
                  distanceLabel: DistanceLabelFormatter.toKm(distanceKm),
                );
              })
              .toList(growable: false)
            ..sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
      return current.copyWith(
        nearbyJobsCount: nearbyItems.length,
        nearbyJobs: nearbyItems,
        message: nearbyItems.isEmpty
            ? 'No jobs found within ${radiusKm.toStringAsFixed(0)} km.'
            : 'Found ${nearbyItems.length} jobs within ${radiusKm.toStringAsFixed(0)} km.',
      );
    });
  }

  Future<LocationCaptureState> _requestAndCapture() async {
    final geo = ref.read(geolocatorPlatformProvider);

    final serviceEnabled = await geo.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return const LocationCaptureState(
        permissionState: LocationPermissionState.serviceDisabled,
        currentPoint: null,
        isLimitedDiscoveryMode: true,
        nearbyJobsCount: null,
        nearbyJobs: [],
        message:
            'Location service is turned off. Enable it for full discovery.',
      );
    }

    LocationPermission permission = await geo.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await geo.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      return const LocationCaptureState(
        permissionState: LocationPermissionState.denied,
        currentPoint: null,
        isLimitedDiscoveryMode: true,
        nearbyJobsCount: null,
        nearbyJobs: [],
        message: 'Location permission denied. Using limited discovery mode.',
      );
    }

    if (permission == LocationPermission.deniedForever) {
      return const LocationCaptureState(
        permissionState: LocationPermissionState.deniedForever,
        currentPoint: null,
        isLimitedDiscoveryMode: true,
        nearbyJobsCount: null,
        nearbyJobs: [],
        message: 'Permission permanently denied. Enable location in settings.',
      );
    }

    final position = await geo.getCurrentPosition();
    return LocationCaptureState(
      permissionState: LocationPermissionState.granted,
      currentPoint: AppGeoPoint(
        latitude: position.latitude,
        longitude: position.longitude,
      ),
      isLimitedDiscoveryMode: false,
      nearbyJobsCount: null,
      nearbyJobs: [],
      message: 'Location captured successfully.',
    );
  }

  Future<LocationCaptureState> _resolveCurrentState() async {
    final geo = ref.read(geolocatorPlatformProvider);
    final serviceEnabled = await geo.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return const LocationCaptureState(
        permissionState: LocationPermissionState.serviceDisabled,
        currentPoint: null,
        isLimitedDiscoveryMode: true,
        nearbyJobsCount: null,
        nearbyJobs: [],
        message: 'Location service is off. Discovery will be limited.',
      );
    }

    final permission = await geo.checkPermission();
    if (permission == LocationPermission.denied) {
      return const LocationCaptureState(
        permissionState: LocationPermissionState.denied,
        currentPoint: null,
        isLimitedDiscoveryMode: true,
        nearbyJobsCount: null,
        nearbyJobs: [],
        message: 'Location not granted yet. Tap to allow and improve matching.',
      );
    }
    if (permission == LocationPermission.deniedForever) {
      return const LocationCaptureState(
        permissionState: LocationPermissionState.deniedForever,
        currentPoint: null,
        isLimitedDiscoveryMode: true,
        nearbyJobsCount: null,
        nearbyJobs: [],
        message: 'Location blocked in system settings.',
      );
    }

    final position = await geo.getCurrentPosition();
    return LocationCaptureState(
      permissionState: LocationPermissionState.granted,
      currentPoint: AppGeoPoint(
        latitude: position.latitude,
        longitude: position.longitude,
      ),
      isLimitedDiscoveryMode: false,
      nearbyJobsCount: null,
      nearbyJobs: [],
      message: 'Ready for location-based discovery.',
    );
  }
}
