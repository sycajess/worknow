import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'core/config/app_config.dart';
import 'core/di/service_locator.dart';
import 'core/logging/release_observability.dart';
import 'firebase_options.dart';

Future<void> main() async {
  runZonedGuarded(
    () async {
      final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
      FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
      if (!kIsWeb) {
        await SystemChrome.setPreferredOrientations(const <DeviceOrientation>[
          DeviceOrientation.portraitUp,
        ]);
      }
      _ensureFirebaseApiKeyIsConfigured();
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      await FirebaseAnalytics.instance.logAppOpen();

      // Web: disable local persistence — avoids FIRESTORE INTERNAL ASSERTION (ca9)
      // when permission-denied listeners overlap with one-shot .get() calls.
      FirebaseFirestore.instanceFor(
        app: Firebase.app(),
        databaseId: 'default',
      ).settings = Settings(
        persistenceEnabled: !kIsWeb,
        cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
        webExperimentalForceLongPolling: kIsWeb,
      );

      final config = AppConfig.fromEnvironment();
      setupServiceLocator(config);
      await configureReleaseObservability(config);

      runApp(
        ProviderScope(
          overrides: [appConfigProvider.overrideWithValue(config)],
          child: const WorkNowApp(),
        ),
      );
    },
    (error, stackTrace) {
      final config = AppConfig.fromEnvironment();
      recordZonedErrorForObservability(config, error, stackTrace);
    },
  );
}

void _ensureFirebaseApiKeyIsConfigured() {
  final options = DefaultFirebaseOptions.currentPlatform;
  if (options.apiKey.trim().isNotEmpty) {
    return;
  }
  throw StateError(
    'Firebase API key is missing. Provide it via '
    '--dart-define=FIREBASE_<PLATFORM>_API_KEY=...',
  );
}
