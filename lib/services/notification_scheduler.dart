import 'dart:async';

import 'package:flutter/foundation.dart' show debugPrint;

import '../models/event_type.dart';
import '../models/event_log.dart';
import 'local_notification_service.dart';

typedef ShowDueFn = Future<void> Function({
  required String title,
  required String body,
  String? eventId,
  String? debugEventName,
});
typedef RescheduleFn = Future<void> Function({
  required List<({String eventId, String eventName, DateTime dueTime, String title, String body})>
      dueEvents,
});

/// Small service responsible for deciding when to show or schedule local
/// notifications for events.
class NotificationScheduler {
  /// Provide either a [service] or the two function callbacks. Callbacks take
  /// precedence when provided which makes testing easier.
  NotificationScheduler({
    LocalNotificationService? service,
    ShowDueFn? showDueNotification,
    RescheduleFn? rescheduleAllNotifications,
  })  : _showDue = showDueNotification ?? service?.showDueNotification ?? LocalNotificationService.instance.showDueNotification,
        _rescheduleAll = rescheduleAllNotifications ?? service?.rescheduleAllNotifications ?? LocalNotificationService.instance.rescheduleAllNotifications;

  final ShowDueFn _showDue;
  final RescheduleFn _rescheduleAll;

  final Set<String> _notifiedEvents = {};
  final Map<String, DateTime> _lastNotificationTimes = {};

  static const Duration _notificationCooldown = Duration(minutes: 5);

  /// Clear notification tracking for an event (call when the event is logged).
  void clearNotificationTracking(String eventId) {
    _notifiedEvents.remove(eventId);
    _lastNotificationTimes.remove(eventId);
    debugPrint('🧹 Cleared notification tracking for event: $eventId');
  }

  /// Clear all notification tracking state (used when notifications are disabled).
  void clearAllTracking() {
    _notifiedEvents.clear();
    _lastNotificationTimes.clear();
    debugPrint('🧹 Cleared all notification tracking');
  }

  /// Check events and show immediate notifications for those that are overdue.
  ///
  /// The caller provides a function to compute elapsed time since last log for
  /// an event (so the scheduler does not need repository access).
  void checkNotifications({
    required List<EventType> events,
    required Duration? Function(String eventId) elapsedSinceLast,
    required bool notificationsEnabled,
    required String Function(EventType event) titleBuilder,
    required String Function(EventType event) bodyBuilder,
    DateTime? now,
  }) {
    if (!notificationsEnabled) return;

    final current = now ?? DateTime.now();
    debugPrint('🔔 NotificationScheduler.checkNotifications called at ${current.toString()}');

    for (final event in events) {
      final target = event.targetInterval;
      if (target == null) {
        _notifiedEvents.remove(event.id);
        continue;
      }
      final elapsed = elapsedSinceLast(event.id);
      final isOverdue = elapsed != null && elapsed >= target;
      if (isOverdue) {
        if (!_notifiedEvents.contains(event.id)) {
          final lastNotificationTime = _lastNotificationTimes[event.id];
          if (lastNotificationTime == null || current.difference(lastNotificationTime) >= _notificationCooldown) {
            debugPrint('🔔 Showing notification for overdue event: ${event.name}');
            final title = titleBuilder(event);
            final body = bodyBuilder(event);
            unawaited(
              _showDue(
                title: title,
                body: body,
                eventId: event.id,
                debugEventName: event.name,
              ),
            );
            _notifiedEvents.add(event.id);
            _lastNotificationTimes[event.id] = current;
          } else {
            final cooldownRemaining = _notificationCooldown - current.difference(lastNotificationTime);
            debugPrint('⏳ Cooldown active for ${event.name}, ${cooldownRemaining.inMinutes} minutes remaining');
          }
        }
      } else {
        _notifiedEvents.remove(event.id);
      }
    }
  }

  /// Schedule notifications for all events that have due times (uses the
  /// LocalNotificationService to reschedule). The caller provides a function to
  /// get the last log for an event.
  Future<void> scheduleAllNotifications({
    required List<EventType> events,
    required EventLog? Function(String eventId) getLastLogForEvent,
    required bool notificationsEnabled,
    required String Function(EventType event) titleBuilder,
    required String Function(EventType event) bodyBuilder,
  }) async {
    if (!notificationsEnabled) return;

    final now = DateTime.now();
    final dueEvents = <({String eventId, String eventName, DateTime dueTime, String title, String body})>[];

    for (final event in events) {
      final target = event.targetInterval;
      if (target == null) continue;
      final lastLog = getLastLogForEvent(event.id);
      if (lastLog == null) continue;
      final dueTime = lastLog.timestamp.add(target);
      if (dueTime.isAfter(now)) {
        dueEvents.add((
          eventId: event.id,
          eventName: event.name,
          dueTime: dueTime,
          title: titleBuilder(event),
          body: bodyBuilder(event),
        ));
      }
    }

  debugPrint('⏰ Scheduling ${dueEvents.length} notifications');
  await _rescheduleAll(dueEvents: dueEvents);
    debugPrint('✅ Rescheduled ${dueEvents.length} notifications');
  }
}
