import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;

class LocalNotificationService {
  LocalNotificationService._();

  static final LocalNotificationService instance = LocalNotificationService._();

  FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static const String _permissionAskedKey = 'notification_permission_asked';
  bool _initialized = false;

  /// Initialize the notification service
  Future<void> initialize() async {
    if (_initialized) {
      debugPrint('🔔 LocalNotificationService already initialized');
      return;
    }

    // Skip initialization on web platform
    if (kIsWeb) {
      debugPrint('🌐 Notifications not supported on web platform');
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
        importance: Importance.max, // Changed from high to max
        enableVibration: true,
        playSound: true,
        showBadge: false, // Disable badge entirely
      );

      await _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(channel);
    }

    _initialized = true;
    debugPrint('🔔 LocalNotificationService initialized successfully');
    
    // Clear any existing badge count on startup
    await clearNotificationBadge();
  }

  /// Clear the notification badge count
  Future<void> clearNotificationBadge() async {
    if (kIsWeb) return; // Skip on web platform
    
    if (Platform.isAndroid) {
      // Cancel all notifications to clear badge
      await _flutterLocalNotificationsPlugin.cancelAll();
      debugPrint('🧹 Cleared notification badge');
    }
  }

  @visibleForTesting
  void debugInitializeWithPlugin(FlutterLocalNotificationsPlugin plugin) {
    _flutterLocalNotificationsPlugin = plugin;
    _initialized = false;
  }

  /// Handle notification tap
  void _onDidReceiveNotificationResponse(NotificationResponse response) {
    debugPrint('🔔 Notification tapped: ${response.payload}');
    
    // Clear the notification tracking for this event to prevent re-showing
    if (response.payload != null) {
      // We'll need to access the EventController to clear tracking
      // For now, just log it - the EventController will handle the logic
      debugPrint('📋 User interacted with notification for event: ${response.payload}');
    }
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
    
    debugPrint('📋 Startup permission check - hasAsked: $hasAsked, areEnabled: $areEnabled');
    
    // Only ask if we haven't asked before and notifications aren't already enabled
    if (!hasAsked && !areEnabled) {
      debugPrint('🔔 Requesting notification permissions...');
      await requestPermissions();
    } else {
      debugPrint('⏭️  Skipping permission request');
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
    required String title,
    required String body,
  }) async {
    if (kIsWeb) return; // Skip on web platform
    
    // Use eventId hash for unique notification ID
    final notificationId = eventId.hashCode.abs();
    
      try {
      final NotificationDetails notificationDetails = NotificationDetails(
        android: AndroidNotificationDetails(
          'due_events_channel',
          'Due Events',
          channelDescription: 'Notifications for events that are overdue',
          importance: Importance.max, // Changed from high to max
          priority: Priority.max,     // Changed from high to max
          enableVibration: true,
          playSound: true,
          icon: '@mipmap/ic_launcher',
          category: AndroidNotificationCategory.alarm, // Added alarm category
          fullScreenIntent: true,    // Added for critical notifications
          showWhen: true,
          when: dueTime.millisecondsSinceEpoch,
          // number: 1, // Removed - no badge needed
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: false, // Disable iOS badge as well
          presentSound: true,
        ),
      );

      await _flutterLocalNotificationsPlugin.zonedSchedule(
        notificationId,
        title,
        body,
        tz.TZDateTime.from(dueTime, tz.local),
        notificationDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: eventId,
      );
      
      // Enhanced debug output with local time formatting
      final localTime = tz.TZDateTime.from(dueTime, tz.local);
      final formattedTime = '${localTime.year}-${localTime.month.toString().padLeft(2, '0')}-${localTime.day.toString().padLeft(2, '0')} ${localTime.hour.toString().padLeft(2, '0')}:${localTime.minute.toString().padLeft(2, '0')}:${localTime.second.toString().padLeft(2, '0')}';
      debugPrint('📅 Scheduled notification for $eventName');
      debugPrint('   📱 Local phone time: $formattedTime');
      debugPrint('   🆔 Notification ID: $notificationId');
      debugPrint('   ⏰ Raw DateTime: $dueTime');
      debugPrint('   🌍 Timezone: ${tz.local.name}');
    } catch (e) {
      debugPrint('❌ Error scheduling notification: $e');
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
    debugPrint('🗑️  Cancelling all notifications and clearing badge');
    await _flutterLocalNotificationsPlugin.cancelAll();
    
    // Try to explicitly clear notification badge on Android
    if (Platform.isAndroid) {
      final androidImplementation = _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      
      // Clear any active notifications in the notification panel
      await androidImplementation?.cancel(0); // Cancel any notification with ID 0
    }
  }

  /// Reschedule all notifications for events
  Future<void> rescheduleAllNotifications({
    required List<({String eventId, String eventName, DateTime dueTime, String title, String body})>
        dueEvents,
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
          title: event.title,
          body: event.body,
        );
      }
    }
    
    debugPrint('🔄 Rescheduled ${dueEvents.length} notifications');
    
    // Debug: Show pending notifications count and details
    debugPrint('🔍 Checking pending notifications after scheduling...');
    await debugPendingNotifications();
  }

  /// Show an immediate notification (for when events are already overdue)
  Future<void> showDueNotification({
    required String title,
    required String body,
    String? eventId,
    String? debugEventName,
  }) async {
    if (kIsWeb) return; // Skip on web platform
    
    // Use eventId hash for consistent notification ID, fallback to eventName hash
    final notificationId = (eventId ?? title).hashCode.abs();
    
    // Cancel any existing notification with this ID first
    debugPrint('🗑️  Cancelling existing notification ID: $notificationId for ${debugEventName ?? title}');
    await _flutterLocalNotificationsPlugin.cancel(notificationId);
    
    const NotificationDetails notificationDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        'due_events_channel',
        'Due Events',
        channelDescription: 'Notifications for events that are overdue',
        importance: Importance.max,
        priority: Priority.max,
        enableVibration: true,
        playSound: true,
        icon: '@mipmap/ic_launcher',
        // number: 1, // Removed - no badge needed
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: false, // Disable iOS badge as well
        presentSound: true,
      ),
    );
    
    await _flutterLocalNotificationsPlugin.show(
      notificationId,
      title,
      body,
      notificationDetails,
    );
    
    debugPrint('🔔 Showed immediate notification for ${debugEventName ?? title} (ID: $notificationId)');
  }

  /// Get the count of pending notifications
  Future<int> getPendingNotificationCount() async {
    if (kIsWeb) return 0;
    final pendingRequests = await _flutterLocalNotificationsPlugin.pendingNotificationRequests();
    return pendingRequests.length;
  }

  /// Get list of pending notifications for debugging
  Future<void> debugPendingNotifications() async {
    if (kIsWeb) return;
    final pendingRequests = await _flutterLocalNotificationsPlugin.pendingNotificationRequests();
    debugPrint('📋 Pending notifications: ${pendingRequests.length}');
    for (final request in pendingRequests) {
      debugPrint('   🔔 ID: ${request.id} | Title: "${request.title}" | Body: "${request.body}"');
      if (request.payload != null) {
        debugPrint('     📦 Payload: ${request.payload}');
      }
    }
  }
}
