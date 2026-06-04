import 'package:flutter/material.dart';

import '../../../../core/ui/worknow_snackbar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/user_safe_error.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/geo/models/app_geo_point.dart';
import '../../../../core/ui/responsive_content.dart';
import '../../../../core/geo/utils/geo_point_parser.dart';
import '../../domain/models/location_permission_state.dart';
import '../models/location_capture_state.dart';
import '../models/nearby_job_item.dart';
import '../providers/location_providers.dart';

class LocationSetupPage extends ConsumerStatefulWidget {
  const LocationSetupPage({super.key});

  static const String routeName = 'location-setup';
  static const String routePath = '/worker/location-setup';

  @override
  ConsumerState<LocationSetupPage> createState() => _LocationSetupPageState();
}

class _LocationSetupPageState extends ConsumerState<LocationSetupPage> {
  static const double _s12 = 12;
  static const double _s16 = 16;
  static const double _s32 = 32;

  final TextEditingController _latController = TextEditingController();
  final TextEditingController _lngController = TextEditingController();

  @override
  void dispose() {
    _latController.dispose();
    _lngController.dispose();
    super.dispose();
  }

  void _applyManualLocation() {
    final combined =
        '${_latController.text.trim()},${_lngController.text.trim()}';
    final point = GeoPointParser.tryParseLatLng(combined);
    if (point == null) {
      context.showWorkNowSnackBar(
        'Enter valid coordinates (lat, lng).',
        variant: WorkNowSnackBarVariant.warning,
      );
      return;
    }
    ref
        .read(locationCaptureControllerProvider.notifier)
        .setManualLocation(
          latitude: point.latitude,
          longitude: point.longitude,
        );
  }

  @override
  Widget build(BuildContext context) {
    final asyncState = ref.watch(locationCaptureControllerProvider);
    final controller = ref.read(locationCaptureControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Location Discovery')),
      body: asyncState.when(
        loading: () => const _CenteredStatus(
          icon: Icons.near_me_rounded,
          title: 'Initializing location setup',
          subtitle: 'Preparing permissions and discovery state...',
          isLoading: true,
        ),
        error: (error, stackTrace) => _CenteredStatus(
          icon: Icons.location_off_rounded,
          title: 'Location setup failed',
          subtitle: userSafeErrorMessage(
            fallbackMessage: 'Location setup failed. Please try again.',
            context: 'location_setup_load',
            error: error,
            stackTrace: stackTrace,
          ),
        ),
        data: (state) => ResponsiveContent(
          maxWidth: 900,
          child: TweenAnimationBuilder<double>(
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
            tween: Tween<double>(begin: 0, end: 1),
            builder: (context, value, child) {
              return Opacity(
                opacity: value,
                child: Transform.translate(
                  offset: Offset(0, 18 * (1 - value)),
                  child: child,
                ),
              );
            },
            child: ListView(
              padding: const EdgeInsets.fromLTRB(_s16, _s12, _s16, _s32),
              children: [
                _HeroSummaryCard(state: state),
                const SizedBox(height: _s16),
                _SectionCard(
                  title: 'Actions',
                  subtitle: 'Capture, sync, and query nearby opportunities.',
                  child: Column(
                    children: [
                      _ActionButton(
                        icon: Icons.gps_fixed_rounded,
                        label: 'Request permission and capture location',
                        onTap: controller.requestPermissionAndCapture,
                      ),
                      const SizedBox(height: _s12),
                      _ActionButton.secondary(
                        icon: Icons.refresh_rounded,
                        label: 'Refresh location state',
                        onTap: controller.refreshCurrentLocation,
                      ),
                      const SizedBox(height: _s12),
                      _ActionButton.secondary(
                        icon: Icons.cloud_upload_rounded,
                        label: 'Save worker geo point to Firestore',
                        onTap: state.currentPoint == null
                            ? null
                            : controller.saveCurrentWorkerGeoPoint,
                      ),
                      const SizedBox(height: _s12),
                      _ActionButton.secondary(
                        icon: Icons.radar_rounded,
                        label: 'Find nearby jobs (10 km)',
                        onTap: state.currentPoint == null
                            ? null
                            : () => controller.findNearbyJobs(radiusKm: 10),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: _s16),
                _SectionCard(
                  title: 'Manual location fallback',
                  subtitle:
                      'When GPS is unavailable, enter coordinates to keep discovery active.',
                  child: Column(
                    children: [
                      TextField(
                        controller: _latController,
                        keyboardType: const TextInputType.numberWithOptions(
                          signed: true,
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Latitude',
                          hintText: 'e.g. 6.5244',
                          prefixIcon: Icon(Icons.north_rounded),
                        ),
                      ),
                      const SizedBox(height: _s12),
                      TextField(
                        controller: _lngController,
                        keyboardType: const TextInputType.numberWithOptions(
                          signed: true,
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Longitude',
                          hintText: 'e.g. 3.3792',
                          prefixIcon: Icon(Icons.east_rounded),
                        ),
                      ),
                      const SizedBox(height: _s16),
                      _ActionButton(
                        icon: Icons.edit_location_alt_rounded,
                        label: 'Apply manual coordinates',
                        onTap: _applyManualLocation,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: _s16),
                _NearbyResultsSection(state: state),
                if (state.permissionState ==
                    LocationPermissionState.deniedForever) ...[
                  const SizedBox(height: _s16),
                  Container(
                    padding: const EdgeInsets.all(_s16),
                    decoration: BoxDecoration(
                      color: AppTheme.error.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppTheme.error.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.error_outline_rounded,
                          color: AppTheme.error,
                          size: 18,
                        ),
                        const SizedBox(width: _s12),
                        Expanded(
                          child: Text(
                            'Permission is permanently denied. Open app settings to enable location.',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: AppTheme.error),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroSummaryCard extends StatelessWidget {
  const _HeroSummaryCard({required this.state});

  final LocationCaptureState state;

  @override
  Widget build(BuildContext context) {
    final hasPoint = state.currentPoint != null;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppTheme.tinderAccentGradientAlt,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryTeal.withValues(alpha: 0.24),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.explore_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  hasPoint
                      ? 'Discovery ready'
                      : 'Location needed for full matching',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontSize: 20,
                  ),
                ),
              ),
              _PermissionPill(permission: state.permissionState),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            state.message ??
                'Configure your location for nearby opportunities.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.92),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _MiniInfoPill(
                icon: Icons.pin_drop_rounded,
                label: hasPoint
                    ? _formatPoint(state.currentPoint as AppGeoPoint)
                    : 'Coordinates unavailable',
              ),
              _MiniInfoPill(
                icon: Icons.layers_rounded,
                label: state.isLimitedDiscoveryMode
                    ? 'Mode: Limited'
                    : 'Mode: Full',
              ),
              if (state.nearbyJobsCount != null)
                _MiniInfoPill(
                  icon: Icons.work_outline_rounded,
                  label: '${state.nearbyJobsCount} nearby jobs',
                ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatPoint(AppGeoPoint point) {
    return '${point.latitude.toStringAsFixed(5)}, ${point.longitude.toStringAsFixed(5)}';
  }
}

class _PermissionPill extends StatelessWidget {
  const _PermissionPill({required this.permission});

  final LocationPermissionState permission;

  @override
  Widget build(BuildContext context) {
    final isGranted = permission == LocationPermissionState.granted;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        isGranted ? 'Granted' : permission.name,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _MiniInfoPill extends StatelessWidget {
  const _MiniInfoPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.elevated),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppTheme.textSecondary,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

class _NearbyResultsSection extends StatelessWidget {
  const _NearbyResultsSection({required this.state});

  final LocationCaptureState state;

  @override
  Widget build(BuildContext context) {
    if (state.nearbyJobsCount == null) {
      return const SizedBox.shrink();
    }
    if (state.nearbyJobs.isEmpty) {
      return _SectionCard(
        title: 'Nearby results',
        subtitle: 'Your radius query returned no results for this location.',
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.background,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.elevated),
          ),
          child: const Text(
            'No nearby jobs found. Try widening your radius or updating your location.',
          ),
        ),
      );
    }
    return _SectionCard(
      title: 'Nearby results',
      subtitle: 'Ranked by proximity for faster swipe discovery.',
      child: Column(
        children: [
          ...state.nearbyJobs.map<Widget>(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _NearbyJobTile(item: item),
            ),
          ),
        ],
      ),
    );
  }
}

class _NearbyJobTile extends StatelessWidget {
  const _NearbyJobTile({required this.item});

  final NearbyJobItem item;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.elevated),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              gradient: AppTheme.tinderAccentGradient,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.work_outline_rounded,
              size: 18,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Job ${item.jobId}',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  'Distance-aware match',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Text(
            item.distanceLabel,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppTheme.primaryTeal,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatefulWidget {
  const _ActionButton({required this.icon, required this.label, this.onTap})
    : isPrimary = true;

  const _ActionButton.secondary({
    required this.icon,
    required this.label,
    this.onTap,
  }) : isPrimary = false;

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool isPrimary;

  @override
  State<_ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<_ActionButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    final bgColor = widget.isPrimary
        ? AppTheme.primaryTeal
        : AppTheme.background;
    final fgColor = widget.isPrimary ? Colors.white : AppTheme.textPrimary;

    return GestureDetector(
      onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
      onTapUp: enabled
          ? (_) {
              setState(() => _pressed = false);
              widget.onTap?.call();
            }
          : null,
      onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
      child: AnimatedScale(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        scale: _pressed ? 0.98 : 1,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 220),
          opacity: enabled ? 1 : 0.45,
          child: Container(
            width: double.infinity,
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(14),
              border: widget.isPrimary
                  ? null
                  : Border.all(color: AppTheme.elevated),
              boxShadow: widget.isPrimary
                  ? [
                      BoxShadow(
                        color: AppTheme.primaryTeal.withValues(alpha: 0.28),
                        blurRadius: 12,
                        offset: const Offset(0, 5),
                      ),
                    ]
                  : [],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(widget.icon, color: fgColor, size: 18),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    widget.label,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: fgColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CenteredStatus extends StatelessWidget {
  const _CenteredStatus({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.isLoading = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isLoading)
              const SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppTheme.primaryTeal.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: AppTheme.primaryTeal),
              ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
