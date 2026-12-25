import 'dart:convert';
import 'dart:io';
import 'package:app_badge_plus/app_badge_plus.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  static NotificationService get instance => _instance;
  NotificationService._internal();

  final _flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  final _channel = AndroidNotificationChannel(
    _channelId, // id
    'High Importance Notifications', // title
    description:
        'This channel is used for important notifications.', // description
    importance: .high,
  );

  bool isFlutterLocalNotificationsInitialized = false;

  static const _channelId = 'high_importance_channel';

  static const _badgeKey = 'badge_count';

  Future<void> setupAppNotifications() async {
    try {
      await _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.createNotificationChannel(_channel);

      DarwinInitializationSettings initializationSettingsDarwin =
          DarwinInitializationSettings(
            requestAlertPermission: true,
            requestBadgePermission: true,
            requestSoundPermission: true,
            notificationCategories: [DarwinNotificationCategory(_channelId)],
          );

      const AndroidInitializationSettings initializationSettingsAndroid =
          AndroidInitializationSettings('@mipmap/ic_launcher');

      InitializationSettings initializationSettings = InitializationSettings(
        android: initializationSettingsAndroid,
        iOS: initializationSettingsDarwin,
      );

      await _flutterLocalNotificationsPlugin.initialize(
        settings: initializationSettings,
        onDidReceiveNotificationResponse: ((NotificationResponse data) async {
          RemoteMessage remoteMessage = RemoteMessage(
            data: jsonDecode(data.payload.toString()),
          );

          onNotificationHandleClick(remoteMessage);
        }),
      );
      await FirebaseMessaging.instance.requestPermission(
        alert: true,
        announcement: true,
        sound: true,
        badge: true,
      );

      await FirebaseMessaging.instance
          .setForegroundNotificationPresentationOptions(
            alert: false,
            badge: false,
            sound: false,
          );

      if (Platform.isIOS) {
        final apns = await FirebaseMessaging.instance.getAPNSToken();
        debugPrint('APNs token: $apns');
      }

      await FirebaseMessaging.instance.register();

      FirebaseMessaging.instance.onRegistered.listen(
        (t) => debugPrint('FCM token refreshed: $t'),
      );

      isFlutterLocalNotificationsInitialized = true;
    } catch (_) {}
  }

  Future<void> showAppNotification(RemoteMessage message) async {
    RemoteNotification? notification = message.notification;
    if (notification != null && !kIsWeb) {
      _flutterLocalNotificationsPlugin.show(
        id: notification.hashCode,
        title: '${notification.title}',
        body: '${notification.body}',
        notificationDetails: NotificationDetails(
          iOS: DarwinNotificationDetails(
            threadIdentifier: '${notification.hashCode}',
            categoryIdentifier: _channelId,
          ),
          android: AndroidNotificationDetails(
            _channelId,
            _channel.name,
            channelDescription: _channel.description,
            icon: '@mipmap/ic_launcher',
            importance: .high,
            priority: .high,
          ),
        ),
        payload: jsonEncode(message.data),
      );
    }
  }

  Future<dynamic> onNotificationHandleClick(
    RemoteMessage message, {
    context,
  }) async {}

  // Future<void> removeNotificationsByGroupKey(String groupKey) async {
  //   final activeNotifications = await flutterLocalNotificationsPlugin
  //       .getActiveNotifications();
  //   final groupNotifications = activeNotifications.where(
  //     (notification) => notification.channelId == groupKey,
  //   );

  //   for (final notification in groupNotifications) {
  //     await flutterLocalNotificationsPlugin.cancel(id: notification.id ?? 0);
  //   }
  // }

  Future<void> incrementBadge() async {
    final prefs = SharedPreferencesAsync();
    final count = (await prefs.getInt(_badgeKey) ?? 0) + 1;
    await prefs.setInt(_badgeKey, count);
    await _applyBadge(count);
  }

  Future<void> setBadge(int count) async {
    final prefs = SharedPreferencesAsync();
    await prefs.setInt(_badgeKey, count);
    await _applyBadge(count);
  }

  Future<void> clearBadge() async {
    await setBadge(0);
    await _flutterLocalNotificationsPlugin.cancelAll();
  }

  Future<void> _applyBadge(int count) async {
    try {
      if (await AppBadgePlus.isSupported()) {
        await AppBadgePlus.updateBadge(count);
      }
    } catch (e) {
      debugPrint('Badge error: $e');
    }
  }
}
