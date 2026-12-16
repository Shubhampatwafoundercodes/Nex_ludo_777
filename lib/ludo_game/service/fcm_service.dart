import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:nex_ludo_777/firebase_options.dart';
import 'package:nex_ludo_777/ludo_game/res/utils.dart';

// ═════════════════════════════════════════════════════════════════════
// Background / Terminated Message Handler (App Closed State)
// ═════════════════════════════════════════════════════════════════════
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  debugPrint("📩 [FCM BACKGROUND / KILLED] Notification Title: ${message.notification?.title} | Body: ${message.notification?.body}");
}

class FcmService {
  FcmService._();
  static final FcmService instance = FcmService._();

  static String? _cachedFcmToken;

  /// Initialize Firebase Core & Messaging (Non-blocking)
  Future<void> initialize() async {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );

      // Register background handler for killed/background app states
      FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

      final messaging = FirebaseMessaging.instance;

      // Request notification permissions (Non-blocking with 2s timeout)
      messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      ).then((settings) {
        debugPrint("🔔 [FCM] Notification Permission status: ${settings.authorizationStatus}");
      }).catchError((e) {
        debugPrint("⚠️ [FCM] Permission request error: $e");
      });

      // Get initial FCM Device Token (Non-blocking)
      messaging.getToken().then((token) {
        _cachedFcmToken = token;
        debugPrint("🔑 [FCM TOKEN]: $_cachedFcmToken");
      }).catchError((e) {
        debugPrint("⚠️ [FCM] Get Token error: $e");
      });

      // Listen for token refresh
      messaging.onTokenRefresh.listen((newToken) {
        _cachedFcmToken = newToken;
        debugPrint("🔄 [FCM TOKEN REFRESHED]: $newToken");
      });

      // ── 1. Foreground State Notification Listener (In-App) ─────────
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        debugPrint("📩 [FCM FOREGROUND] Received: ${message.notification?.title} - ${message.notification?.body}");
        final title = message.notification?.title ?? "Notification";
        final body = message.notification?.body ?? "";

        if (body.isNotEmpty) {
          // Show in-app banner toast notification
          toastMsg("$title: $body");
        }
      });

      // ── 2. Background State Notification Click Listener ──────────────
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        debugPrint("👆 [FCM OPENED FROM BACKGROUND] Title: ${message.notification?.title}");
        _handleNotificationTap(message.data);
      });

      // ── 3. Terminated / Closed App State Notification Launch ────────
      final initialMessage = await messaging.getInitialMessage();
      if (initialMessage != null) {
        debugPrint("🚀 [FCM LAUNCH FROM TERMINATED STATE] Title: ${initialMessage.notification?.title}");
        _handleNotificationTap(initialMessage.data);
      }
    } catch (e) {
      debugPrint("❌ [FCM INITIALIZATION ERROR]: $e");
    }
  }

  /// Get FCM Device Token (Static Helper Function for Login / Register APIs)
  static Future<String?> getFcmToken() async {
    if (_cachedFcmToken != null && _cachedFcmToken!.isNotEmpty) {
      return _cachedFcmToken;
    }
    try {
      _cachedFcmToken = await FirebaseMessaging.instance.getToken();
      return _cachedFcmToken;
    } catch (e) {
      debugPrint("❌ [FCM GET TOKEN ERROR]: $e");
      return null;
    }
  }

  /// Handle Notification Tap Navigation / Actions
  void _handleNotificationTap(Map<String, dynamic> data) {
    debugPrint("🔗 [FCM NOTIFICATION TAP DATA]: $data");
    // Handle payload actions if backend sends route or match info
  }
}
