import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

import '../config/app_config.dart';
import '../firestore/firestore_stream_helpers.dart';
import '../media/network_cover_image.dart' show isBenignNetworkImageFailure;
import 'app_logger.dart';

/// Global error hooks + optional Firebase Crashlytics (no Console deploy required for SDK wiring).
Future<void> configureReleaseObservability(AppConfig config) async {
  // Crashlytics platform constants are not available on web at startup.
  final canUseCrashlytics = config.enableCrashReporting && !kIsWeb;
  if (canUseCrashlytics) {
    await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(true);
  }

  FlutterError.onError = (FlutterErrorDetails details) {
    if (isBenignNetworkImageFailure(details.exception)) {
      appLogger.d('Image load skipped: ${details.exceptionAsString()}');
      return;
    }
    appLogger.e(
      details.exceptionAsString(),
      error: details.exception,
      stackTrace: details.stack,
    );
    if (canUseCrashlytics) {
      FirebaseCrashlytics.instance.recordFlutterFatalError(details);
    }
  };

  PlatformDispatcher.instance.onError = (Object error, StackTrace stackTrace) {
    if (isBenignNetworkImageFailure(error)) {
      return true;
    }
    appLogger.e(
      'Uncaught platform error',
      error: error,
      stackTrace: stackTrace,
    );
    if (canUseCrashlytics) {
      FirebaseCrashlytics.instance.recordError(error, stackTrace, fatal: true);
    }
    return true;
  };
}

/// Call from [runZonedGuarded] handler after [setupServiceLocator].
void recordZonedErrorForObservability(
  AppConfig config,
  Object error,
  StackTrace stackTrace,
) {
  if (isFirestorePermissionDenied(error) || isBenignNetworkImageFailure(error)) {
    return;
  }
  final canUseCrashlytics = config.enableCrashReporting && !kIsWeb;
  appLogger.e(
    'Unhandled zoned exception',
    error: error,
    stackTrace: stackTrace,
  );
  if (canUseCrashlytics) {
    FirebaseCrashlytics.instance.recordError(error, stackTrace, fatal: true);
  }
}

