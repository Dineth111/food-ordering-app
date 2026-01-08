import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  NotificationService._(this._plugin);

  static final NotificationService instance =
      NotificationService._(FlutterLocalNotificationsPlugin());

  final FlutterLocalNotificationsPlugin _plugin;

  static const String _ordersChannelId = 'orders_channel';
  static const String _ordersChannelName = 'Orders';
  static const String _ordersChannelDescription = 'Order updates and receipts';

  Future<void> init() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('app_icon');

    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    try {
      await _plugin.initialize(initializationSettings);
    } catch (_) {
      // If notifications fail to initialize, still allow app to run.
    }

    // Android 13+ runtime notification permission.
    try {
      await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
    } catch (_) {
      // Ignore if not supported.
    }

    // iOS permission request (harmless on Android).
    try {
      await _plugin
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          );
    } catch (_) {
      // Ignore if not supported.
    }
  }

  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      _ordersChannelId,
      _ordersChannelName,
      channelDescription: _ordersChannelDescription,
      importance: Importance.max,
      priority: Priority.high,
      showWhen: false,
      icon: 'app_icon',
    );

    const DarwinNotificationDetails iOSPlatformChannelSpecifics =
        DarwinNotificationDetails();

    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iOSPlatformChannelSpecifics,
    );

    await _plugin.show(
      id,
      title,
      body,
      platformChannelSpecifics,
      payload: payload,
    );
  }

  Future<void> showOrderConfirmed() async {
    await showNotification(
      id: 0,
      title: 'Order Confirmed!',
      body: 'Your order has been placed and is being prepared.',
      payload: 'order_details',
    );
  }
}
