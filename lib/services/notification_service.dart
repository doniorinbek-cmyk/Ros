
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

class NotificationService {
  static final FirebaseMessaging _messaging =
      FirebaseMessaging.instance;

  static final messengerKey =
      GlobalKey<ScaffoldMessengerState>();

  static Future<void> initialize() async {
    debugPrint('FCM: initialize started');

    try {
      debugPrint('FCM: requesting token');

      final token = await _messaging.getToken(
        vapidKey: 'BNIf4oyyeEQamB09mKXf6KjFQnGXsuzpfGmG5r-HncUDdEEvIayMADQOVsX84fuyY5WYW6zPANV2iyQs1IHBy_k',
      );

      debugPrint('FCM: token received');
      debugPrint('FCM Token: $token');

      FirebaseMessaging.onMessage.listen((message) {
        final title = message.notification?.title ?? 'ROS';
        final body = message.notification?.body ?? 'Новое уведомление';

        messengerKey.currentState?.showSnackBar(
          SnackBar(content: Text('$title: $body')),
        );
      });
    } catch (e, stackTrace) {
      debugPrint('FCM ERROR: $e');
      debugPrintStack(stackTrace: stackTrace);
    }
  }
}
