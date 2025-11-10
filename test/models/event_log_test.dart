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
      userName: 'Alice',
    );

    final updated = base.copyWith(
      note: 'updated',
    );

    expect(updated.id, base.id);
    expect(updated.eventTypeId, base.eventTypeId);
    expect(updated.timestamp, base.timestamp);
    expect(updated.note, 'updated');
    expect(updated.userId, base.userId);
    expect(updated.userName, base.userName);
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
      userName: 'Bob',
    );

    final restored = EventLog.fromJson(original.toJson());

    expect(restored.id, original.id);
    expect(restored.eventTypeId, original.eventTypeId);
    expect(restored.timestamp, original.timestamp);
    expect(restored.note, original.note);
    expect(restored.userId, original.userId);
    expect(restored.userName, original.userName);
  });

  test('handles null optional fields correctly', () {
    final original = EventLog(
      id: 'log-null',
      eventTypeId: 'event-null',
      timestamp: DateTime(2024, 2, 2, 14, 0),
      note: null,
      userId: null,
    );

    // Ensure optional fields are null on creation
    expect(original.note, isNull);
    expect(original.userId, isNull);

    // JSON round-trip should preserve nulls
    final restored = EventLog.fromJson(original.toJson());
    expect(restored.note, isNull);
    expect(restored.userId, isNull);

    // copyWith should allow setting those fields without mutating original
    final updated = original.copyWith(note: 'added note', userId: 'u-1');
    expect(updated.note, 'added note');
    expect(updated.userId, 'u-1');
    expect(original.note, isNull);
    expect(original.userId, isNull);
  });
}
