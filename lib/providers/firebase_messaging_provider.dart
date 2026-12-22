import 'dart:developer';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/learning/reminders/reminder_policy.dart';
import 'package:lingafriq/providers/navigation_provider.dart';
import 'package:lingafriq/utils/utils.dart';

final firebaseMessagingProvider = Provider<FirebaseMessagingProvider>((ref) {
  return FirebaseMessagingProvider(ref);
});

class FirebaseMessagingProvider {
  FirebaseMessagingProvider(this.read);
  final Ref read;

  /// Null until [Firebase.initializeApp] has run. Touching
  /// [FirebaseMessaging.instance] before that throws and takes the app down.
  FirebaseMessaging? get messaging =>
      Firebase.apps.isEmpty ? null : FirebaseMessaging.instance;

  static final flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  static AndroidNotificationChannel channel = const AndroidNotificationChannel(
    'high_importance_channel',
    'High Importance Notifications',
    description: 'This channel is used for important notifications.',
    importance: Importance.max,
  );
  static Future<void> init() async {
    // flutterLocalNotificationsPlugin.initialize(initializationSettings);
    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
    if (Firebase.apps.isEmpty) return;
    await FirebaseMessaging.instance
        .setForegroundNotificationPresentationOptions(alert: true, badge: true, sound: true);
  }

  Future<void> disableForegroundNotification() async {
    if (messaging == null) return;
    await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions();
  }

  Future<void> enableForegroundNotification() async {
    if (messaging == null) return;
    await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  /// True when the OS currently allows notifications.
  ///
  /// [AuthorizationStatus.authorized] and [AuthorizationStatus.provisional]
  /// count as granted. Denied and not determined count as not granted.
  /// This does not show a permission prompt.
  static bool isNotificationPermissionGranted(AuthorizationStatus status) {
    return status == AuthorizationStatus.authorized ||
        status == AuthorizationStatus.provisional;
  }

  /// Asks the OS for notification permission.
  ///
  /// Call this only when the learner turns reminders on, or at another
  /// existing reminder moment. Returns true only when the OS grants
  /// permission. A missing Firebase app, a denied prompt, or a thrown
  /// error returns false. This never reports a fake success.
  Future<bool> requestNotificationPermission() async {
    final messaging = this.messaging;
    if (messaging == null) return false;
    try {
      final settings = await messaging.requestPermission();
      log(
        'User granted permission: ${settings.authorizationStatus}',
        name: 'FirebaseMessagingProvider',
      );
      return isNotificationPermissionGranted(settings.authorizationStatus);
    } catch (e) {
      log(
        'Notification permission request failed: $e',
        name: 'FirebaseMessagingProvider',
      );
      return false;
    }
  }

  /// Registers FCM listeners and reads the device token.
  ///
  /// Opening the main tabs may call this. It does not request notification
  /// permission. Ask with [requestNotificationPermission] when the learner
  /// turns reminders on.
  Future<void> initFCM() async {
    final messaging = this.messaging;
    if (messaging == null) return;

    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      log('Notification opened app', name: 'FirebaseMessagingProvider');
      log('Message data: ${message.data}', name: 'FirebaseMessagingProvider');
      _handleNotificationNavigation(message.data);
    });

    FirebaseMessaging.onMessage.listen((message) async {
      log('Got a message whilst in the foreground!', name: 'FirebaseMessagingProvider');
      log('Message data: ${message.data}', name: 'FirebaseMessagingProvider');

      if (message.notification != null) {
        'Message also contained a notification: ${message.notification}'.log();
      }
      final notification = message.notification;
      final android = message.notification?.android;
      if (notification != null && android != null) {
        final nowLocal = DateTime.now();
        final localHour = nowLocal.hour;
        if (ReminderPolicy.inQuietAt(nowLocal) &&
            (message.data['kind'] == 'reminder' || message.data['type'] == 'study_reminder')) {
          return;
        }
        final sanitized = ReminderPolicy.sanitizePushCopy(
          title: notification.title ?? 'LingAfriq',
          body: notification.body ?? '',
          localHour: localHour,
        );
        flutterLocalNotificationsPlugin.show(
          notification.hashCode,
          sanitized.title,
          sanitized.body,
          NotificationDetails(
            android: AndroidNotificationDetails(
              channel.id,
              channel.name,
              channelDescription: channel.description,
              priority: Priority.max,
              icon: android.smallIcon,
            ),
          ),
        );
      }
    });

    final message = await messaging.getInitialMessage();
    if (message != null) {
      log('App opened from terminated state via notification', name: 'FirebaseMessagingProvider');
      log('Initial message data: ${message.data}', name: 'FirebaseMessagingProvider');
      _handleNotificationNavigation(message.data);
    }

    log('FCM Device Token: ${await getToken()}', name: 'FirebaseMessagingProvider');
  }

  Future<String?> getToken() {
    final messaging = this.messaging;
    if (messaging == null) return Future<String?>.value();
    return messaging.getToken();
  }

  void _handleNotificationNavigation(Map<String, dynamic> data) {
    try {
      final type = (data['type'] as String?) ?? '';
      final targetId = data['targetId'] as String?;

      switch (type) {
        case 'chat_message':
        case 'private_message':
          if (targetId != null) {
            _navigateTo('connections', arguments: {'chatId': targetId});
          } else {
            _navigateTo('connections');
          }
          break;
        case 'tribe_activity':
        case 'tribe_update':
          _navigateTo('tribe_vs_tribe');
          break;
        case 'badge_earned':
        case 'achievement':
          _navigateTo('achievements');
          break;
        case 'streak_reminder':
        case 'daily_reminder':
          _navigateTo('daily_goals');
          break;
        case 'lesson_available':
        case 'new_content':
          _navigateTo('curriculum');
          break;
        case 'leaderboard_update':
          _navigateTo('leaderboard');
          break;
        case 'game_challenge':
          _navigateTo('games');
          break;
        default:
          if (type.isNotEmpty) {
            log('Unhandled notification type: $type', name: 'FirebaseMessagingProvider');
          }
      }
    } catch (e) {
      log('Error handling notification navigation: $e', name: 'FirebaseMessagingProvider');
    }
  }

  void _navigateTo(String routeName, {Object? arguments}) {
    try {
      final nav = read.read(navigationProvider);
      nav.navigateToNamed(routeName, arguments: arguments);
    } catch (e) {
      log('Error navigating to $routeName: $e', name: 'FirebaseMessagingProvider');
    }
  }
}

Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  log(
    'Background message: id=${message.messageId}, data=${message.data}, '
    'title=${message.notification?.title}, body=${message.notification?.body}',
    name: 'FirebaseMessagingProvider',
  );
}

// Once created, we can now update FCM to use our own channel rather than the default FCM one.
// To do this, open the android/app/src/main/AndroidManifest.xml file for your FlutterProject project.
// Add the following meta-data schema within the application component:

// <meta-data
//   android:name="com.google.firebase.messaging.default_notification_channel_id"
//   android:value="high_importance_channel" />
