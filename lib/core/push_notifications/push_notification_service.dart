import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:go_router/go_router.dart';

import '../../firebase_options.dart';
import '../logging/app_logger.dart';
import '../theme/app_theme.dart';
import '../ui/worknow_snackbar.dart';

// ---------------------------------------------------------------------------
// Background message handler — must be a top-level function
// ---------------------------------------------------------------------------
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  if (!kIsWeb) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }
  appLogger.i(
    'push_notification background message='
    '${message.messageId} title=${message.notification?.title}',
  );
}

// ---------------------------------------------------------------------------
// PushNotificationService
//
// Usage:
//   await PushNotificationService.instance.initialize(
//     firestore: FirebaseFirestore.instance,
//     uid: currentUser.uid,
//     navigatorKey: navigatorKey,
//   );
// ---------------------------------------------------------------------------
class PushNotificationService {
  PushNotificationService._();

  static final PushNotificationService instance = PushNotificationService._();
  static const String _androidChannelId = 'worknow_high_importance';
  static const String _androidChannelName = 'WorkNow Alerts';
  static const String _androidChannelDescription =
      'High importance notifications for matches, chats, and scheduling.';

  final StreamController<RemoteMessage> _foregroundMessages =
      StreamController<RemoteMessage>.broadcast();

  /// Fires when a push arrives while the app is in the foreground.
  Stream<RemoteMessage> get foregroundMessages => _foregroundMessages.stream;

  GlobalKey<NavigatorState>? _navigatorKey;
  bool _initialized = false;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  Future<void> initialize({
    required FirebaseFirestore firestore,
    required String uid,
    required GlobalKey<NavigatorState> navigatorKey,
  }) async {
    if (_initialized) return;
    _initialized = true;
    _navigatorKey = navigatorKey;

    await _setupLocalNotificationChannel();

    // Register background handler.
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Request permissions (iOS / Android 13+).
    final settings = await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    appLogger.i(
      'push_notification permission=${settings.authorizationStatus.name}',
    );
    await FirebaseMessaging.instance
        .setForegroundNotificationPresentationOptions(
          alert: true,
          badge: true,
          sound: true,
        );

    // Save FCM token and refresh it when it changes.
    await _saveToken(firestore: firestore, uid: uid);
    FirebaseMessaging.instance.onTokenRefresh.listen(
      (token) => _persistToken(firestore: firestore, uid: uid, token: token),
    );

    // Handle foreground messages → show in-app banner.
    FirebaseMessaging.onMessage.listen((message) => _handleForeground(message));

    // Handle taps when app is in background (but not terminated).
    FirebaseMessaging.onMessageOpenedApp.listen(
      (message) => _navigateFromPayload(message),
    );

    // Handle tap when app was fully terminated.
    final initialMessage = await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      // Delay slightly so the widget tree is ready.
      await Future<void>.delayed(const Duration(milliseconds: 600));
      _navigateFromPayload(initialMessage);
    }
  }

  // ── Token management ────────────────────────────────────────────────────

  Future<void> _saveToken({
    required FirebaseFirestore firestore,
    required String uid,
  }) async {
    if (kIsWeb) {
      // Web push needs firebase-messaging-sw.js + a VAPID key in Firebase console.
      appLogger.i('push_notification web_token_skipped');
      return;
    }
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token == null) return;
      await _persistToken(firestore: firestore, uid: uid, token: token);
    } catch (e) {
      appLogger.w('push_notification token_save_failed error=$e');
    }
  }

  Future<void> _persistToken({
    required FirebaseFirestore firestore,
    required String uid,
    required String token,
  }) async {
    try {
      await firestore.collection('users').doc(uid).set({
        'fcmTokens': FieldValue.arrayUnion([token]),
        'fcmTokenUpdatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      appLogger.i('push_notification token_saved uid=$uid');
    } catch (e) {
      appLogger.w('push_notification token_persist_failed error=$e');
    }
  }

  // ── Foreground handler ──────────────────────────────────────────────────

  void _handleForeground(RemoteMessage message) {
    appLogger.i(
      'push_notification foreground title=${message.notification?.title}',
    );
    if (!_foregroundMessages.isClosed) {
      _foregroundMessages.add(message);
    }
    final nav = _navigatorKey?.currentState;
    if (nav == null) return;

    final context = nav.context;
    final title = message.notification?.title ?? 'WorkNow';
    final body = message.notification?.body ?? '';

    _showLocalForegroundNotification(message);

    ScaffoldMessenger.of(context).showSnackBar(
      WorkNowSnackBar.build(
        message: title,
        duration: const Duration(seconds: 4),
        icon: Icons.notifications_active_rounded,
        action: SnackBarAction(
          label: 'Open',
          textColor: AppTheme.primaryTeal,
          onPressed: () => _navigateFromPayload(message),
        ),
        content: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.notifications_active_rounded,
                color: AppTheme.primaryTeal,
                size: 18,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  if (body.isNotEmpty)
                    Text(
                      body,
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 12,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _setupLocalNotificationChannel() async {
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings();
    const initSettings = InitializationSettings(
      android: androidInit,
      iOS: iosInit,
    );
    await _localNotifications.initialize(initSettings);

    const channel = AndroidNotificationChannel(
      _androidChannelId,
      _androidChannelName,
      description: _androidChannelDescription,
      importance: Importance.high,
    );

    final androidImplementation = _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await androidImplementation?.createNotificationChannel(channel);
  }

  Future<void> _showLocalForegroundNotification(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) {
      return;
    }
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        _androidChannelId,
        _androidChannelName,
        channelDescription: _androidChannelDescription,
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );
    await _localNotifications.show(
      message.hashCode,
      notification.title ?? 'WorkNow',
      notification.body ?? '',
      details,
    );
  }

  // ── Navigation from notification payload ────────────────────────────────

  void _navigateFromPayload(RemoteMessage message) {
    final data = message.data;
    final routePath = (data['routePath'] as String? ?? '').trim();
    final fallbackPath =
        (data['deepLinkFallbackRoutePath'] as String? ?? '/notifications')
            .trim();
    final nav = _navigatorKey?.currentState;
    if (nav == null) return;
    final targetPath = routePath.isEmpty ? fallbackPath : routePath;
    if (targetPath.isEmpty) return;
    try {
      GoRouter.of(nav.context).go(targetPath);
    } catch (_) {
      appLogger.w('push_notification deep_link_nav_failed route=$targetPath');
    }
  }
}
