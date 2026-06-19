import 'package:firebase_messaging/firebase_messaging.dart';
import 'dart:developer' as developer;
import 'api_service.dart';

class FcmService {
  static Future<void> init() async {
    try {
      final fcm = FirebaseMessaging.instance;
      await fcm.requestPermission(alert: true, badge: true, sound: true);
      final token = await fcm.getToken();
      if (token != null) {
        print("FCM Token: $token");
        await ApiService.sendDeviceToken(token);
      }
      fcm.onTokenRefresh.listen(ApiService.sendDeviceToken);
      FirebaseMessaging.onMessage.listen((msg) {
        print("FCM: ${msg.notification?.title}");
      });
    } catch (e) {
      print("FCM error: $e");
    }
  }
}
