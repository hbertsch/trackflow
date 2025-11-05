import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AwesomeNotificationService {
  AwesomeNotificationService._();

  static final AwesomeNotificationService instance = AwesomeNotificationService._();

  static const String _permissionAskedKey = 'awesome_notification_permission_asked';
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;

    await AwesomeNotifications().initialize(
      null, // Use default app icon
      [
        NotificationChannel(
          channelKey: 'due_events',
          channelName: 'Due Events',
          channelDescription: 'Notifications for events that are overdue',
          defaultColor: const Color(0xFF9D50DD),
          ledColor: const Color(0xFF9D50DD),
          importance: NotificationImportance.High,
          channelShowBadge: true,
          playSound: true,
          enableVibration: true,
        ),
      ],
    );

    _initialized = true;
    debugPrint('AwesomeNotifications initialized');
  }

  /// Check if notification permissions have been granted
  Future<bool> areNotificationsEnabled() async {
    return await AwesomeNotifications().isNotificationAllowed();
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
    
    debugPrint('Startup permission check - hasAsked: $hasAsked, areEnabled: $areEnabled');
    
    // Only ask if we haven't asked before and notifications aren't already enabled
    if (!hasAsked && !areEnabled) {
      debugPrint('Requesting notification permissions...');
      await requestPermissions();
    } else {
      debugPrint('Skipping permission request');
    }
  }

  Future<bool> requestPermissions() async {
    await markPermissionAsked();
    
    final isAllowed = await AwesomeNotifications().requestPermissionToSendNotifications();
    debugPrint('Notification permission result: $isAllowed');
    
    return isAllowed;
  }

  /// Schedule a notification for when an event becomes due
  Future<void> scheduleDueNotification({
    required String eventName,
    required DateTime dueTime,
    required String eventId,
  }) async {
    debugPrint('Scheduling notification for $eventName at $dueTime');
    
    // Use eventId hash for unique notification ID
    final notificationId = eventId.hashCode.abs();
    
    try {
      final success = await AwesomeNotifications().createNotification(
        content: NotificationContent(
          id: notificationId,
          channelKey: 'due_events',
          title: '$eventName is due',
          body: 'Tap to view details.',
          notificationLayout: NotificationLayout.Default,
          wakeUpScreen: true,
          category: NotificationCategory.Reminder,
        ),
        schedule: NotificationCalendar.fromDate(
          date: dueTime,
          allowWhileIdle: true, // Critical for working when app is closed
          repeats: false,
        ),
      );
      
      if (success) {
        debugPrint('Successfully scheduled notification for $eventName');
      } else {
        debugPrint('Failed to schedule notification for $eventName');
      }
    } catch (e) {
      debugPrint('Error scheduling notification: $e');
    }
  }

  /// Cancel a scheduled notification for an event
  Future<void> cancelScheduledNotification(String eventId) async {
    final notificationId = eventId.hashCode.abs();
    await AwesomeNotifications().cancel(notificationId);
    debugPrint('Cancelled notification for event $eventId');
  }

  /// Cancel all scheduled notifications
  Future<void> cancelAll() async {
    await AwesomeNotifications().cancelAll();
    debugPrint('Cancelled all notifications');
  }

  /// Reschedule all notifications for events
  Future<void> rescheduleAllNotifications({
    required List<({String eventId, String eventName, DateTime dueTime})> dueEvents,
  }) async {
    debugPrint('Rescheduling ${dueEvents.length} notifications');
    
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
      } else {
        debugPrint('Skipping ${event.eventName} - already overdue');
      }
    }
    
    debugPrint('Finished rescheduling notifications');
  }

  /// Show an immediate notification (for when events are already overdue)
  Future<void> showDueNotification(String eventName) async {
    final notificationId = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    
    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: notificationId,
        channelKey: 'due_events',
        title: '$eventName is due',
        body: 'Tap to view details.',
        notificationLayout: NotificationLayout.Default,
        wakeUpScreen: true,
        category: NotificationCategory.Reminder,
      ),
    );
    
    debugPrint('Showed immediate notification for $eventName');
  }

  /// Test method - schedule a notification for 10 seconds from now
  Future<void> testScheduleNotification() async {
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