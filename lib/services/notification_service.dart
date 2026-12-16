import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

class NotificationService {
  static Future<void> init() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return;
    }

    try {
      final messaging = FirebaseMessaging.instance;

      final settings = await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      if (settings.authorizationStatus == AuthorizationStatus.denied) {
        debugPrint('Notification permission denied');
        return;
      }

      final token = await messaging.getToken();
      if (kDebugMode) {
        debugPrint('FCM Token: $token');
      }

      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        debugPrint('Notification: ${message.notification?.title}');
        debugPrint('Message: ${message.notification?.body}');
      });
    } catch (e) {
      debugPrint('Notification initialization failed: $e');
    }
  }
}
