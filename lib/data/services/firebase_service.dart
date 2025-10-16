// lib/data/services/firebase_service.dart
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class FirebaseService {
  // Whether Firebase was successfully initialized for this platform.
  static bool initialized = false;

  // Defer access to FirebaseMessaging until after initialization to avoid
  // "No Firebase App [DEFAULT]" on web when options are not configured.
  static FirebaseMessaging get _messaging => FirebaseMessaging.instance;

  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    try {
      if (kIsWeb) {
        // On web, Firebase requires explicit options via firebase_options.dart.
        // Since this project doesn't include it, skip initialization to avoid crash
        // and mark Firebase as unavailable. The app will degrade gracefully.
        debugPrint('Firebase not configured for web. Skipping Firebase initialization.');
        initialized = false;
        return;
      }

      // Initialize Firebase (mobile/desktop use platform configs in native files)
      await Firebase.initializeApp();
      initialized = true;

      // Request notification permissions
      final NotificationSettings settings = await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );

      debugPrint('Notification permission status: ${settings.authorizationStatus}');

      // Initialize local notifications
      const AndroidInitializationSettings androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');

      const DarwinInitializationSettings iosSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      const InitializationSettings initializationSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      await _notificationsPlugin.initialize(
        initializationSettings,
        onDidReceiveNotificationResponse: (response) {
          _handleNotificationTap(response.payload);
        },
      );

      // Messaging listeners
      FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
      FirebaseMessaging.onMessageOpenedApp.listen(_handleBackgroundMessage);
      _messaging.getInitialMessage().then(_handleTerminatedMessage);

      // Subscribe to topics
      await _messaging.subscribeToTopic('dagverse_updates');
      await _messaging.subscribeToTopic('ai_news');

      debugPrint('Firebase Messaging initialized successfully');
    } catch (e) {
      debugPrint('Error initializing Firebase: $e');
    }
  }

  static void _handleForegroundMessage(RemoteMessage message) {
    _showNotification(
      title: message.notification?.title ?? 'Dagverse Update',
      body: message.notification?.body ?? 'New AI features available!',
      payload: message.data['route'] ?? '/home',
    );
  }

  static void _handleBackgroundMessage(RemoteMessage message) {
    _handleNotificationTap(message.data['route'] ?? '/home');
  }

  static void _handleTerminatedMessage(RemoteMessage? message) {
    if (message != null) {
      _handleNotificationTap(message.data['route'] ?? '/home');
    }
  }

  static void _handleNotificationTap(String? route) {
    // Handle navigation when notification is tapped
    // This would typically use a navigation service
    print('Notification tapped, route: $route');
  }

  static Future<void> _showNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
  const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'dagverse_channel',
      'Dagverse Updates',
      channelDescription: 'Notifications for Dagverse AI updates and news',
      importance: Importance.high,
      priority: Priority.high,
      color: Colors.blue,
      ledColor: Colors.blue,
      ledOnMs: 1000,
      ledOffMs: 500,
    );

  const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

  const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notificationsPlugin.show(
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
      title,
      body,
      details,
      payload: payload,
    );
  }

  static Future<String?> getFCMToken() async {
    try {
      if (!initialized) return null;
      return await _messaging.getToken();
    } catch (e) {
      print('Error getting FCM token: $e');
      return null;
    }
  }

  static Future<void> subscribeToTopic(String topic) async {
    try {
      if (!initialized) return;
      await _messaging.subscribeToTopic(topic);
      print('Subscribed to topic: $topic');
    } catch (e) {
      print('Error subscribing to topic $topic: $e');
    }
  }

  static Future<void> unsubscribeFromTopic(String topic) async {
    try {
      if (!initialized) return;
      await _messaging.unsubscribeFromTopic(topic);
      print('Unsubscribed from topic: $topic');
    } catch (e) {
      print('Error unsubscribing from topic $topic: $e');
    }
  }

  static Future<void> scheduleDailyNotification() async {
    // Schedule a daily notification (skip on web)
    if (kIsWeb) return;
    try {
      const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
        'daily_updates',
        'Daily AI Insights',
        channelDescription: 'Daily AI news and insights from Dagverse',
        importance: Importance.high,
        priority: Priority.high,
      );
      final NotificationDetails details = const NotificationDetails(
        android: androidDetails,
        iOS: DarwinNotificationDetails(),
      );

      // Use inexact scheduling to avoid requiring the SCHEDULE_EXACT_ALARM
      // permission on Android 14+ devices. This prevents PlatformException
      // (exact_alarms_not_permitted) while still delivering periodic updates.
      await _notificationsPlugin.periodicallyShow(
        0,
        'AI Insights Daily',
        'Check out the latest AI developments and tips from Dagverse!',
        RepeatInterval.daily,
        details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } catch (e) {
      // On Android 14+, exact alarms require special permission (SCHEDULE_EXACT_ALARM).
      // If not permitted, avoid crashing; just log and continue.
      debugPrint('Skipping exact alarm scheduling: $e');
    }
  }
}