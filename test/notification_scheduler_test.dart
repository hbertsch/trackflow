import 'package:flutter_test/flutter_test.dart';

import 'package:medi_tracker/services/notification_scheduler.dart';
import 'package:medi_tracker/models/event_type.dart';
import 'package:medi_tracker/models/event_log.dart';

// We'll use simple function-based fakes when constructing the NotificationScheduler
// to avoid depending on the concrete LocalNotificationService type.

void main() {
  test('checkNotifications calls showDueNotification when overdue', () {
    final shown = <String>[];
    final reschedules = <List>[];
    final scheduler = NotificationScheduler(
      showDueNotification: ({required title, required body, String? eventId, String? debugEventName}) async {
        shown.add(eventId ?? debugEventName ?? title);
      },
      rescheduleAllNotifications: ({required dueEvents}) async => reschedules.add(dueEvents),
    );

    const event = EventType(
      id: 'e1',
      name: 'E1',
      iconName: 'star',
      colorValue: 0xFF000000,
      targetIntervalMinutes: 60,
      sortOrder: 0,
    );

    final lastLog = EventLog(
      id: 'l1',
      eventTypeId: 'e1',
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      userName: 'Alice',
    );

    var elapsedCalled = false;
    scheduler.checkNotifications(
      events: [event],
      elapsedSinceLast: (id) {
        elapsedCalled = true;
        return DateTime.now().difference(lastLog.timestamp);
      },
      notificationsEnabled: true,
      now: DateTime.now(),
      titleBuilder: (_) => 'Title',
      bodyBuilder: (_) => 'Body',
    );

    expect(elapsedCalled, true);
    expect(shown.length, 1);
    expect(shown.first, 'e1');
  });

  test('cooldown prevents repeated notifications', () {
    final shown = <String>[];
    final scheduler = NotificationScheduler(
      showDueNotification: ({required title, required body, String? eventId, String? debugEventName}) async {
        shown.add(eventId ?? debugEventName ?? title);
      },
    );

    const event = EventType(
      id: 'e2',
      name: 'E2',
      iconName: 'star',
      colorValue: 0xFF000000,
      targetIntervalMinutes: 60,
      sortOrder: 0,
    );

    final lastLog = EventLog(
      id: 'l2',
      eventTypeId: 'e2',
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      userName: 'Bob',
    );

    scheduler.checkNotifications(
      events: [event],
      elapsedSinceLast: (id) => DateTime.now().difference(lastLog.timestamp),
      notificationsEnabled: true,
      now: DateTime.now(),
      titleBuilder: (_) => 'Title',
      bodyBuilder: (_) => 'Body',
    );

    // Second call within cooldown window
    scheduler.checkNotifications(
      events: [event],
      elapsedSinceLast: (id) => DateTime.now().difference(lastLog.timestamp),
      notificationsEnabled: true,
      now: DateTime.now().add(const Duration(minutes: 1)),
      titleBuilder: (_) => 'Title',
      bodyBuilder: (_) => 'Body',
    );

    expect(shown.length, 1);
  });

  test('scheduleAllNotifications calls reschedule with expected entries', () async {
    final reschedules = <List>[];
    final scheduler = NotificationScheduler(
      rescheduleAllNotifications: ({required dueEvents}) async => reschedules.add(dueEvents),
    );

    const event = EventType(
      id: 'e3',
      name: 'E3',
      iconName: 'star',
      colorValue: 0xFF000000,
      targetIntervalMinutes: 60,
      sortOrder: 0,
    );

    final lastLog = EventLog(
      id: 'l3',
      eventTypeId: 'e3',
      timestamp: DateTime.now().subtract(const Duration(minutes: 30)),
      userName: 'Carol',
    );

    await scheduler.scheduleAllNotifications(
      events: [event],
      getLastLogForEvent: (id) => id == event.id ? lastLog : null,
      notificationsEnabled: true,
      titleBuilder: (_) => 'Title',
      bodyBuilder: (_) => 'Body',
    );

    expect(reschedules.isNotEmpty, true);
    final dueEvents = reschedules.first;
    expect(dueEvents.length, 1);
  });
}
