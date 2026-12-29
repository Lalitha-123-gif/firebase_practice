import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

class MessagingService {
  final _fcm = FirebaseMessaging.instance;

  Future<void> init() async {
    // 1. Ask permission
    final settings = await _fcm.requestPermission();
    if (settings.authorizationStatus != AuthorizationStatus.authorized) {
      debugPrint('Notification permission denied');
      return;
    }

    // 2. Get the token (web needs the VAPID key)
    final token = await _fcm.getToken(
      vapidKey: kIsWeb
          ? 'BGDF6tPXu0PaGog8wis0Pyjx8CANJqejz6NSGXCjm97EdklwpjL68FIMWCpk2zFUIEdFrinZVS6TshD2a-rKRhw'
          : null,
    );
    debugPrint('FCM TOKEN: $token');

    // 3. Foreground messages
    FirebaseMessaging.onMessage.listen((message) {
      debugPrint('Foreground: ${message.notification?.title}');
    });

    // Background -> user taps the notification
FirebaseMessaging.onMessageOpenedApp.listen((message) {
  debugPrint('Opened from background: ${message.notification?.title}');
  // TODO: navigate, e.g. to a specific screen using message.data
});

// Terminated -> user taps the notification and the app launches
final initial = await _fcm.getInitialMessage();
if (initial != null) {
  debugPrint('Opened from terminated: ${initial.notification?.title}');
}
  }
}