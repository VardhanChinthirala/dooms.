import 'dart:io' show Platform;
import 'dart:ui' show Color;
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';

/// Real-Time Local "Doom-Roast" Push Notification Alert Service
/// Dispatches instantaneous behavioral push notifications when user spending
/// breaches the Safe-to-Spend Daily Ceiling or un-intercepted impulse triggers.
class DoomAlertService {
  static final DoomAlertService _instance = DoomAlertService._internal();
  factory DoomAlertService() => _instance;
  DoomAlertService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();
  bool _isInitialized = false;
  bool _hasPermission = false;
  String? _latestDispatchedAlert;

  bool get isInitialized => _isInitialized;
  bool get hasPermission => _hasPermission;
  String? get latestDispatchedAlert => _latestDispatchedAlert;

  /// Initializes the local notification plugin and configures high-priority notification channels
  Future<void> initialize() async {
    if (_isInitialized) return;

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings initializationSettingsDarwin =
        DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsDarwin,
      macOS: initializationSettingsDarwin,
    );

    try {
      await _notificationsPlugin.initialize(
        initializationSettings,
        onDidReceiveNotificationResponse: (NotificationResponse response) {
          debugPrint('Notification tapped with payload: ${response.payload}');
        },
      );
      _isInitialized = true;
    } catch (e) {
      debugPrint('DoomAlertService initialize fallback: $e');
      _isInitialized = true;
    }
  }

  /// Requests system notification authorization (Mandatory Phase 2 Onboarding Gate)
  Future<bool> requestNotificationPermission() async {
    try {
      if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
        final status = await Permission.notification.status;
        if (status.isGranted) {
          _hasPermission = true;
          return true;
        }

        final result = await Permission.notification.request();
        _hasPermission = result.isGranted;
        return _hasPermission;
      }
    } catch (e) {
      debugPrint('Notification permission request exception (using simulated grant): $e');
    }

    // Default to true for desktop/testing environments
    _hasPermission = true;
    return true;
  }

  /// Dispatches an immediate local push notification payload with high priority & sound
  Future<void> dispatchDoomRoastNotification({
    required String title,
    required String body,
    String? category,
  }) async {
    if (!_isInitialized) {
      await initialize();
    }

    _latestDispatchedAlert = body;
    debugPrint('🚨 [DOOM-ROAST ALERT DISPATCHED]: "$title" - "$body"');

    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'doom_roasts_channel',
      'Doom-Roast Behavioral Alerts',
      channelDescription: 'Real-time high-contrast sarcastic financial roasts when daily limits are breached.',
      importance: Importance.max,
      priority: Priority.high,
      ticker: 'doom-roast',
      color: Color(0xFFC6FF33), // Neon Lime accent
      enableVibration: true,
      playSound: true,
    );

    const DarwinNotificationDetails darwinPlatformChannelSpecifics =
        DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: darwinPlatformChannelSpecifics,
      macOS: darwinPlatformChannelSpecifics,
    );

    try {
      await _notificationsPlugin.show(
        DateTime.now().millisecondsSinceEpoch ~/ 1000,
        title,
        body,
        platformChannelSpecifics,
        payload: category ?? 'general_roast',
      );
    } catch (e) {
      debugPrint('Local notification show exception: $e');
    }
  }
}
