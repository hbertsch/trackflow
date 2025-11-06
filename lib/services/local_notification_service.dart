import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;

class LocalNotificationService {
  LocalNotificationService._();

  static final LocalNotificationService instance = LocalNotificationService._();

  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static const String _permissionAskedKey = 'notification_permission_asked';
  bool _initialized = false;

  /// Initialize the notification service
  Future<void> initialize() async {
    if (_initialized) return;

    // Skip initialization on web platform
    if (kIsWeb) {
      debugPrint('Notifications not supported on web platform');
      _initialized = true;
      return;
    }

    const AndroidInitializationSettings androidInitializationSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings iosInitializationSettings =
        DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: androidInitializationSettings,
      iOS: iosInitializationSettings,
    );

    await _flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: _onDidReceiveNotificationResponse,
    );

    // Create notification channel for Android
    if (!kIsWeb && Platform.isAndroid) {
      const AndroidNotificationChannel channel = AndroidNotificationChannel(
        'due_events_channel',
        'Due Events',
        description: 'Notifications for events that are overdue',
        importance: Importance.high,
        enableVibration: true,
        playSound: true,
      );

      await _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(channel);
    }

    _initialized = true;
    debugPrint('LocalNotificationService initialized');
  }

  /// Handle notification tap
  void _onDidReceiveNotificationResponse(NotificationResponse response) {
    debugPrint('Notification tapped: ${response.payload}');
    // Here you could navigate to specific screens based on the payload
  }

  /// Check if notification permissions have been granted
  Future<bool> areNotificationsEnabled() async {
    if (kIsWeb) return false; // Notifications not supported on web
    
    if (Platform.isAndroid) {
      final androidImplementation = _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      return await androidImplementation?.areNotificationsEnabled() ?? false;
    } else if (Platform.isIOS) {
      final iosImplementation = _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>();
      final result = await iosImplementation?.checkPermissions();
      return result?.isEnabled ?? false;
    }
    return false;
  }

  /// Check if we've ever asked for notification permissions
  Future<bool> hasAskedForPermissions() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_permissionAskedKey) ?? false;
  }

  /// Mark that we've asked for permissions
  Future<void> markPermissionAsked() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_permissionAskedKey, true);
  }

  /// Reset the permission asked flag
  Future<void> resetPermissionAsked() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_permissionAskedKey);
  }

  /// Check and request permissions on app startup if needed
  Future<void> checkAndRequestPermissionsOnStartup() async {
    final hasAsked = await hasAskedForPermissions();
    final areEnabled = await areNotificationsEnabled();
    
    debugPrint('Startup permission check - hasAsked: $hasAsked, areEnabled: $areEnabled');
    
    // Only ask if we haven't asked before and notifications aren't already enabled
    if (!hasAsked && !areEnabled) {
      debugPrint('Requesting notification permissions...');
      await requestPermissions();
    } else {
      debugPrint('Skipping permission request');
    }
  }

  /// Request notification permissions
  Future<bool> requestPermissions() async {
    if (kIsWeb) return false; // Notifications not supported on web
    
    await markPermissionAsked();
    
    bool? granted;
    
    if (Platform.isAndroid) {
      final androidImplementation = _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      granted = await androidImplementation?.requestNotificationsPermission();
      
      // Also request exact alarm permission for Android 12+
      await androidImplementation?.requestExactAlarmsPermission();
    } else if (Platform.isIOS) {
      final iosImplementation = _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>();
      granted = await iosImplementation?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
    }
    
    debugPrint('Notification permission result: $granted');
    return granted ?? false;
  }

  /// Schedule a notification for when an event becomes due
  Future<void> scheduleDueNotification({
    required String eventName,
    required DateTime dueTime,
    required String eventId,
  }) async {
    if (kIsWeb) return; // Skip on web platform
    
    // Use eventId hash for unique notification ID
    final notificationId = eventId.hashCode.abs();
    
    try {
      const NotificationDetails notificationDetails = NotificationDetails(
        android: AndroidNotificationDetails(
          'due_events_channel',
          'Due Events',
          channelDescription: 'Notifications for events that are overdue',
          importance: Importance.high,
          priority: Priority.high,
          enableVibration: true,
          playSound: true,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      );

      await _flutterLocalNotificationsPlugin.zonedSchedule(
        notificationId,
        '$eventName is due',
        'Tap to view details.',
        tz.TZDateTime.from(dueTime, tz.local),
        notificationDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: eventId,
      );
      
      debugPrint('Scheduled notification for $eventName at $dueTime');
    } catch (e) {
      debugPrint('Error scheduling notification: $e');
    }
  }

  /// Cancel a scheduled notification for an event
  Future<void> cancelScheduledNotification(String eventId) async {
    if (kIsWeb) return; // Skip on web platform
    final notificationId = eventId.hashCode.abs();
    await _flutterLocalNotificationsPlugin.cancel(notificationId);
  }

  /// Cancel all scheduled notifications
  Future<void> cancelAll() async {
    if (kIsWeb) return; // Skip on web platform
    await _flutterLocalNotificationsPlugin.cancelAll();
  }

  /// Reschedule all notifications for events
  Future<void> rescheduleAllNotifications({
    required List<({String eventId, String eventName, DateTime dueTime})> dueEvents,
  }) async {
    // Cancel all existing notifications first
    await cancelAll();
    
    // Schedule new notifications for each due event
    for (final event in dueEvents) {
      if (event.dueTime.isAfter(DateTime.now())) {
        await scheduleDueNotification(
          eventName: event.eventName,
          dueTime: event.dueTime,
          eventId: event.eventId,
        );
      }
    }
    
    debugPrint('Rescheduled ${dueEvents.length} notifications');
  }

  /// Show an immediate notification (for when events are already overdue)
  Future<void> showDueNotification(String eventName) async {
    if (kIsWeb) return; // Skip on web platform
    
    final notificationId = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    
    const NotificationDetails notificationDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        'due_events_channel',
        'Due Events',
        channelDescription: 'Notifications for events that are overdue',
        importance: Importance.high,
        priority: Priority.high,
        enableVibration: true,
        playSound: true,
        icon: '@mipmap/ic_launcher',
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );
    
    await _flutterLocalNotificationsPlugin.show(
      notificationId,
      '$eventName is due',
      'Tap to view details.',
      notificationDetails,
    );
  }

  /// Test method - schedule a notification for 10 seconds from now
  Future<void> testScheduleNotification() async {
    if (kIsWeb) {
      debugPrint('Test notifications not supported on web');
      return;
    }
    
    debugPrint('Testing notification scheduling for 10 seconds from now');
    final testTime = DateTime.now().add(const Duration(seconds: 10));
    await scheduleDueNotification(
      eventName: 'Test Event',
      dueTime: testTime,
      eventId: 'test-event-id',
    );
    debugPrint('Test notification scheduled for $testTime');
  }
}