import 'dart:io' show Platform;

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  
  static const String _permissionAskedKey = 'notification_permission_asked';

  Future<void> initialize() async {
    if (_initialized) return;

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinSettings = DarwinInitializationSettings();
    const linuxSettings = LinuxInitializationSettings(defaultActionName: 'Open');

    const initializationSettings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
      macOS: darwinSettings,
      linux: linuxSettings,
    );

    await _plugin.initialize(initializationSettings);

    if (Platform.isAndroid) {
      const channel = AndroidNotificationChannel(
        'due_events',
        'Due Events',
        description: 'Notifications for events that are overdue',
        importance: Importance.high,
      );
      final androidPlugin =
          _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.createNotificationChannel(channel);
    }

    _initialized = true;
  }

  /// Check if notification permissions have been granted
  Future<bool> areNotificationsEnabled() async {
    if (Platform.isAndroid) {
      final androidPlugin =
          _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      return await androidPlugin?.areNotificationsEnabled() ?? false;
    }
    // For iOS/macOS, we'll assume enabled if we haven't asked before
    // This is a simplified approach since the permission API varies by version
    return true;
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

  /// Reset the permission asked flag (used when user enables notifications in settings)
  Future<void> resetPermissionAsked() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_permissionAskedKey);
  }

  /// Check and request permissions on app startup if needed
  Future<void> checkAndRequestPermissionsOnStartup() async {
    final hasAsked = await hasAskedForPermissions();
    final areEnabled = await areNotificationsEnabled();
    
    // Only ask if we haven't asked before and notifications aren't already enabled
    if (!hasAsked && !areEnabled) {
      await requestPermissions();
    }
  }

  Future<bool> requestPermissions() async {
    await markPermissionAsked();
    
    if (Platform.isAndroid) {
      final androidPlugin =
          _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      
      // Request notification permission
      final notificationResult = await androidPlugin?.requestNotificationsPermission();
      print('DEBUG: Notification permission result: $notificationResult');
      
      // For Android 12+, also check exact alarm permission
      if (Platform.isAndroid) {
        try {
          final exactAlarmResult = await androidPlugin?.requestExactAlarmsPermission();
          print('DEBUG: Exact alarm permission result: $exactAlarmResult');
        } catch (e) {
          print('DEBUG: Exact alarm permission not available or error: $e');
        }
      }
      
      return notificationResult ?? false;
    }
    // For iOS/macOS, the permission is requested during initialization
    // Return true as we assume initialization succeeded
    return true;
  }

  Future<void> showDueNotification(String eventName) async {
    const androidDetails = AndroidNotificationDetails(
      'due_events',
      'Due Events',
      channelDescription: 'Notifications for events that are overdue',
      importance: Importance.high,
      priority: Priority.high,
    );
    const darwinDetails = DarwinNotificationDetails();
    const notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: darwinDetails,
      macOS: darwinDetails,
      linux: LinuxNotificationDetails(),
    );

    await _plugin.show(
      eventName.hashCode,
      '$eventName is due',
      'Tap to view details.',
      notificationDetails,
    );
  }

  /// Schedule a notification for when an event becomes due
  Future<void> scheduleDueNotification({
    required String eventName,
    required DateTime dueTime,
    required String eventId,
  }) async {
    print('DEBUG: scheduleDueNotification called for $eventName at $dueTime');
    const androidDetails = AndroidNotificationDetails(
      'due_events',
      'Due Events',
      channelDescription: 'Notifications for events that are overdue',
      importance: Importance.high,
      priority: Priority.high,
    );
    const darwinDetails = DarwinNotificationDetails();
    const notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: darwinDetails,
      macOS: darwinDetails,
      linux: LinuxNotificationDetails(),
    );

    // Use eventId hash for unique notification ID
    final notificationId = eventId.hashCode;
    print('DEBUG: Using notification ID: $notificationId');
    
    // Convert DateTime to TZDateTime
    final tzDueTime = tz.TZDateTime.from(dueTime, tz.local);
    print('DEBUG: Converted to TZDateTime: $tzDueTime');
    
    try {
      await _plugin.zonedSchedule(
        notificationId,
        '$eventName is due',
        'Tap to view details.',
        tzDueTime,
        notificationDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle, // Important for reliable delivery
      );
      print('DEBUG: Successfully scheduled notification for $eventName');
    } catch (e) {
      print('DEBUG: Error scheduling notification: $e');
    }
  }

  /// Cancel a scheduled notification for an event
  Future<void> cancelScheduledNotification(String eventId) async {
    final notificationId = eventId.hashCode;
    await _plugin.cancel(notificationId);
  }

  /// Cancel all scheduled notifications
  Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }

  /// Test method - schedule a notification for 10 seconds from now
  Future<void> testScheduleNotification() async {
    print('DEBUG: Testing notification scheduling for 10 seconds from now');
    final testTime = DateTime.now().add(const Duration(seconds: 10));
    await scheduleDueNotification(
      eventName: 'Test Event',
      dueTime: testTime,
      eventId: 'test-event-id',
    );
    print('DEBUG: Test notification scheduled for $testTime');
  }

  /// Reschedule all notifications for events
  Future<void> rescheduleAllNotifications({
    required List<({String eventId, String eventName, DateTime dueTime})> dueEvents,
  }) async {
    print('DEBUG: rescheduleAllNotifications called with ${dueEvents.length} events');
    // Cancel all existing notifications first
    await cancelAll();
    print('DEBUG: Cancelled all existing notifications');
    
    // Schedule new notifications for each due event
    for (final event in dueEvents) {
      if (event.dueTime.isAfter(DateTime.now())) {
        print('DEBUG: Scheduling notification for ${event.eventName} at ${event.dueTime}');
        await scheduleDueNotification(
          eventName: event.eventName,
          dueTime: event.dueTime,
          eventId: event.eventId,
        );
        print('DEBUG: Successfully scheduled notification for ${event.eventName}');
      } else {
        print('DEBUG: Skipping ${event.eventName} - already overdue');
      }
    }
    print('DEBUG: Finished scheduling all notifications');
  }
}
