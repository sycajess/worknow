import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/ui/responsive_content.dart';
import '../../domain/models/location_permission_state.dart';
import '../providers/location_providers.dart';

class LocationSetupPage extends ConsumerWidget {
  const LocationSetupPage({super.key});

  static const String routeName = 'location-setup';
  static const String routePath = '/worker/location-setup';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncState = ref.watch(locationCaptureControllerProvider);
    final controller = ref.read(locationCaptureControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Location Setup')),
      body: asyncState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Text('Location setup failed: $error'),
          ),
        ),
        data: (state) => ResponsiveContent(
          child: ListView(
            children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Permission: ${state.permissionState.name}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    Text(state.message ?? 'No status message.'),
                    const SizedBox(height: 8),
                    Text(
                      state.isLimitedDiscoveryMode
                          ? 'Discovery mode: LIMITED'
                          : 'Discovery mode: FULL',
                    ),
                    const SizedBox(height: 8),
                    Text(
                      state.currentPoint == null
                          ? 'Coordinates: not available'
                          : 'Coordinates: ${state.currentPoint!.latitude.toStringAsFixed(6)}, ${state.currentPoint!.longitude.toStringAsFixed(6)}',
                    ),
                    if (state.nearbyJobsCount != null) ...[
                      const SizedBox(height: 8),
                      Text('Nearby jobs in last query: ${state.nearbyJobsCount}'),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (state.nearbyJobsCount != null && state.nearbyJobs.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Text('No nearby jobs found for this location/radius.'),
                ),
              ),
            if (state.nearbyJobs.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Nearby discovery cards',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  ...state.nearbyJobs.map(
                    (item) => Card(
                      child: ListTile(
                        leading: const Icon(Icons.location_on_outlined),
                        title: Text('Job ${item.jobId}'),
                        subtitle: const Text('Distance-aware result'),
                        trailing: Text(item.distanceLabel),
                      ),
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: controller.requestPermissionAndCapture,
              child: const Text('Request permission and capture location'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: controller.refreshCurrentLocation,
              child: const Text('Refresh location state'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: state.currentPoint == null
                  ? null
                  : controller.saveCurrentWorkerGeoPoint,
              child: const Text('Save worker geo point to Firestore'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: state.currentPoint == null
                  ? null
                  : () => controller.findNearbyJobs(radiusKm: 10),
              child: const Text('Find nearby jobs (10 km)'),
            ),
            if (state.permissionState == LocationPermissionState.deniedForever)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  'Permission is permanently denied. Open app settings to enable location.',
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
