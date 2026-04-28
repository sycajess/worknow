import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'core/config/app_config.dart';
import 'core/di/service_locator.dart';
import 'core/logging/app_logger.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final config = AppConfig.fromEnvironment();
  setupServiceLocator(config);
  configureGlobalErrorHandling();

  runZonedGuarded(
    () => runApp(
      ProviderScope(
        overrides: [
          appConfigProvider.overrideWithValue(config),
        ],
        child: const WorkNowApp(),
      ),
    ),
    (error, stackTrace) {
      appLogger.e('Unhandled zoned exception', error: error, stackTrace: stackTrace);
    },
  );
}
