import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/auth/auth_session.dart';
import '../core/job_taxonomy/job_taxonomy_providers.dart';
import '../core/push_notifications/push_notification_realtime_sync.dart';
import '../core/push_notifications/push_notification_service.dart';
import '../core/routing/app_router.dart';
import '../core/theme/app_theme.dart';
import '../core/ui/banani_responsive.dart';
import '../core/session/user_session_coordinator_provider.dart';
import '../features/auth/presentation/providers/auth_providers.dart';
import '../features/chat/presentation/providers/chat_providers.dart';
import '../features/notifications/presentation/providers/notification_providers.dart';

class WorkNowApp extends ConsumerStatefulWidget {
  const WorkNowApp({super.key});

  @override
  ConsumerState<WorkNowApp> createState() => _WorkNowAppState();
}

class _WorkNowAppState extends ConsumerState<WorkNowApp> {
  bool _fcmInitialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _tryInitFcm();
      _scheduleSkillsWarmUp();
    });
  }

  void _scheduleSkillsWarmUp() {
    if (!kIsWeb) {
      ref.read(hospitalitySkillsCatalogProvider.notifier).warmUp();
      return;
    }

    unawaited(() async {
      const poll = Duration(milliseconds: 50);
      final deadline = DateTime.now().add(const Duration(seconds: 5));
      while (!AuthSession.isInitialized && DateTime.now().isBefore(deadline)) {
        await Future<void>.delayed(poll);
      }
      if (!mounted) {
        return;
      }
      ref.read(hospitalitySkillsCatalogProvider.notifier).warmUp();
    }());
  }

  void _tryInitFcm() {
    ref.listenManual(
      authRepositoryProvider.select((repo) => repo.getCurrentUser()?.uid),
      (previous, uid) {
        if (uid != null && !_fcmInitialized) {
          _fcmInitialized = true;
          PushNotificationService.instance.initialize(
            firestore: FirebaseFirestore.instanceFor(
              app: Firebase.app(),
              databaseId: 'default',
            ),
            uid: uid,
            navigatorKey: appNavigatorKey,
          );
        }
      },
      fireImmediately: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(userSessionCoordinatorProvider);
    ref.watch(pushNotificationRealtimeSyncProvider);
    ref.watch(chatPresenceHeartbeatProvider);
    if (ref.watch(authStateChangesProvider).valueOrNull != null) {
      ref.watch(userInAppNotificationsProvider);
    }
    return MaterialApp.router(
      title: 'WorkNow',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.dark,
      builder: (context, child) {
        final raw = MediaQuery.of(context);
        final insets = raw.viewInsets;
        final safeInsets = EdgeInsets.fromLTRB(
          insets.left.clamp(0.0, double.infinity),
          insets.top.clamp(0.0, double.infinity),
          insets.right.clamp(0.0, double.infinity),
          insets.bottom.clamp(0.0, double.infinity),
        );
        final media = BananiBreakpoints.normalizeTextScale(
          raw.copyWith(viewInsets: safeInsets),
        );
        return MediaQuery(
          data: media,
          child: child ?? const SizedBox.shrink(),
        );
      },
      locale: const Locale('en'),
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const <Locale>[
        Locale('en'),
        Locale('es'),
        Locale('fr'),
      ],
      routerConfig: appRouter,
    );
  }
}
