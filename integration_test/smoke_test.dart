import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:worknow/app/app.dart';
import 'package:worknow/core/config/app_config.dart';
import 'package:worknow/core/di/service_locator.dart';
import 'package:worknow/core/logging/release_observability.dart';
import 'package:worknow/firebase_options.dart';

/// Device/emulator smoke: run with a connected Android/iOS target:
/// `flutter test integration_test/smoke_test.dart`
///
/// Requires valid Firebase config (`firebase_options.dart`) for that platform.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Cross-platform smoke', () {
    testWidgets('app launches and shows Banani landing', (tester) async {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );

      FirebaseFirestore.instance.settings = const Settings(
        persistenceEnabled: true,
        cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
      );

      const config = AppConfig(
        environment: AppEnvironment.dev,
        apiBaseUrl: 'https://api-dev.worknow.local',
        enableVerboseLogs: false,
      );
      setupServiceLocator(config);
      await configureReleaseObservability(config);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [appConfigProvider.overrideWithValue(config)],
          child: const WorkNowApp(),
        ),
      );

      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('WorkNow'), findsOneWidget);
      expect(find.text('SWIPE. MATCH. WORK.'), findsOneWidget);
      expect(find.text('SWIPE TO GET STARTED'), findsOneWidget);
    });
  });
}
