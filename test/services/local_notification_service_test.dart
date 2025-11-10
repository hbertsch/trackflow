import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import 'package:medi_tracker/services/local_notification_service.dart';

class _ZonedCall {
  _ZonedCall({
    required this.id,
    required this.title,
    required this.body,
    required this.date,
    required this.mode,
    this.payload,
  });

  final int id;
  final String? title;
  final String? body;
  final tz.TZDateTime date;
  final AndroidScheduleMode mode;
  final String? payload;
}

class _ShowCall {
  _ShowCall({required this.id, required this.title, required this.body, this.payload});

  final int id;
  final String? title;
  final String? body;
  final String? payload;
}

class _FakeAndroidNotificationsPlugin extends AndroidFlutterLocalNotificationsPlugin {
  bool initialized = false;
  bool? requestNotificationPermissionResult;
  bool? requestExactAlarmResult;
  final List<_ZonedCall> zonedCalls = [];
  final List<_ShowCall> showCalls = [];
  final List<int> cancelIds = [];
  int cancelAllCalls = 0;
  List<PendingNotificationRequest> pendingRequests = [];

  @override
  Future<bool> initialize(
    AndroidInitializationSettings initializationSettings, {
    DidReceiveNotificationResponseCallback? onDidReceiveNotificationResponse,
    DidReceiveBackgroundNotificationResponseCallback?
        onDidReceiveBackgroundNotificationResponse,
  }) async {
    initialized = true;
    return true;
  }

  @override
  Future<bool?> requestNotificationsPermission() async =>
      requestNotificationPermissionResult;

  @override
  Future<bool?> requestExactAlarmsPermission() async => requestExactAlarmResult;

  @override
  Future<void> zonedSchedule(
    int id,
    String? title,
    String? body,
    tz.TZDateTime scheduledDate,
    AndroidNotificationDetails? notificationDetails, {
    required AndroidScheduleMode scheduleMode,
    String? payload,
    DateTimeComponents? matchDateTimeComponents,
  }) async {
    zonedCalls.add(_ZonedCall(
      id: id,
      title: title,
      body: body,
      date: scheduledDate,
      mode: scheduleMode,
      payload: payload,
    ));
  }

  @override
  Future<void> show(
    int id,
    String? title,
    String? body, {
    AndroidNotificationDetails? notificationDetails,
    String? payload,
  }) async {
    showCalls.add(_ShowCall(id: id, title: title, body: body, payload: payload));
  }

  @override
  Future<void> cancel(int id, {String? tag}) async {
    cancelIds.add(id);
  }

  @override
  Future<void> cancelAll() async {
    cancelAllCalls += 1;
  }

  @override
  Future<void> cancelAllPendingNotifications() async {}

  @override
  Future<List<PendingNotificationRequest>> pendingNotificationRequests() async =>
      pendingRequests;

  @override
  Future<NotificationAppLaunchDetails?> getNotificationAppLaunchDetails() async =>
      null;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tz.initializeTimeZones();
  tz.setLocalLocation(tz.getLocation('UTC'));

  late LocalNotificationService service;
  late _FakeAndroidNotificationsPlugin fakePlatform;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    fakePlatform = _FakeAndroidNotificationsPlugin();
    FlutterLocalNotificationsPlatform.instance = fakePlatform;

    service = LocalNotificationService.instance;
    service.debugInitializeWithPlugin(FlutterLocalNotificationsPlugin());
  });

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
  });

  test('initialize triggers platform once', () async {
    await service.initialize();
    expect(fakePlatform.initialized, isTrue);

    fakePlatform.initialized = false;
    await service.initialize();
    expect(fakePlatform.initialized, isFalse, reason: 'second call should be ignored');
  });

  test('scheduleDueNotification delegates to platform with derived id', () async {
    await service.initialize();
    final dueTime = DateTime.utc(2024, 1, 1, 12, 0);

    await service.scheduleDueNotification(
      eventName: 'Test Event',
      dueTime: dueTime,
      eventId: 'event-123',
      title: 'Test Event ist fällig',
      body: 'Bitte prüfen.',
    );

    expect(fakePlatform.zonedCalls, hasLength(1));
    final call = fakePlatform.zonedCalls.single;
    expect(call.id, 'event-123'.hashCode.abs());
    expect(call.title, 'Test Event ist fällig');
    expect(call.body, 'Bitte prüfen.');
    expect(call.date, tz.TZDateTime.from(dueTime, tz.local));
  });

  test('rescheduleAllNotifications cancels existing and only schedules future events',
      () async {
    await service.initialize();
    final now = DateTime.now();

    await service.rescheduleAllNotifications(
      dueEvents: [
        (
          eventId: 'future',
          eventName: 'Future',
          dueTime: now.add(const Duration(minutes: 5)),
          title: 'Future fällig',
          body: 'Bitte prüfen.'
        ),
        (
          eventId: 'past',
          eventName: 'Past',
          dueTime: now.subtract(const Duration(minutes: 5)),
          title: 'Past fällig',
          body: 'Bitte prüfen.'
        ),
      ],
    );

    expect(fakePlatform.cancelAllCalls, 1);
    expect(fakePlatform.zonedCalls, hasLength(1));
    expect(fakePlatform.zonedCalls.single.id, 'future'.hashCode.abs());
  });

  test('showDueNotification cancels previous and shows immediate notification', () async {
    await service.initialize();

    await service.showDueNotification(
      title: 'Reminder fällig',
      body: 'Bitte prüfen.',
      eventId: 'rem-1',
      debugEventName: 'Reminder',
    );

    final expectedId = 'rem-1'.hashCode.abs();
    expect(fakePlatform.cancelIds.contains(expectedId), isTrue);
    expect(fakePlatform.showCalls, hasLength(1));
    final call = fakePlatform.showCalls.single;
    expect(call.id, expectedId);
    expect(call.title, 'Reminder fällig');
    expect(call.body, 'Bitte prüfen.');
  });

  test('cancelScheduledNotification delegates to platform', () async {
    await service.initialize();
    await service.cancelScheduledNotification('cancel-me');

    expect(fakePlatform.cancelIds, contains('cancel-me'.hashCode.abs()));
  });

  test('cancelAll clears through platform', () async {
    await service.initialize();
    await service.cancelAll();

    expect(fakePlatform.cancelAllCalls, 1);
  });
}
