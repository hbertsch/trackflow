import 'package:flutter_test/flutter_test.dart';

import 'package:medi_tracker/models/event_log.dart';

void main() {
  test('EventLog copyWith keeps immutability', () {
    final base = EventLog(
      id: 'log-1',
      eventTypeId: 'event-1',
      timestamp: DateTime(2024, 1, 1, 12, 0),
      note: 'initial',
      userId: 'user-1',
    );

    final updated = base.copyWith(
      note: 'updated',
    );

    expect(updated.id, base.id);
    expect(updated.eventTypeId, base.eventTypeId);
    expect(updated.timestamp, base.timestamp);
    expect(updated.note, 'updated');
    expect(updated.userId, base.userId);
    // Original remains unchanged
    expect(base.note, 'initial');
    expect(base.userId, 'user-1');
  });

  test('EventLog json round-trip preserves data', () {
    final original = EventLog(
      id: 'log-2',
      eventTypeId: 'event-2',
      timestamp: DateTime.utc(2024, 6, 10, 8, 30, 15),
      note: 'Morning log',
      userId: 'user-42',
    );

    final restored = EventLog.fromJson(original.toJson());

    expect(restored.id, original.id);
    expect(restored.eventTypeId, original.eventTypeId);
    expect(restored.timestamp, original.timestamp);
    expect(restored.note, original.note);
    expect(restored.userId, original.userId);
  });
}
