import 'package:flutter_test/flutter_test.dart';

import 'package:medi_tracker/models/event_type.dart';

void main() {
  test('EventType round-trips through JSON', () {
    final original = EventType(
      id: 'abc',
      name: 'Hydration',
      iconName: 'water',
      colorValue: 0xFF4285F4,
      targetIntervalMinutes: 120,
      sortOrder: 3,
    );

    final restored = EventType.fromJson(original.toJson());

    expect(restored.id, original.id);
    expect(restored.name, original.name);
    expect(restored.iconName, original.iconName);
    expect(restored.colorValue, original.colorValue);
    expect(restored.targetIntervalMinutes, original.targetIntervalMinutes);
    expect(restored.sortOrder, original.sortOrder);
  });

  test('EventType.copyWith honours clearTargetInterval', () {
    final original = EventType(
      id: 'id-1',
      name: 'Hydration',
      iconName: 'water',
      colorValue: 0xFF4285F4,
      targetIntervalMinutes: 90,
      sortOrder: 1,
    );

    final updated = original.copyWith(
      name: 'Water intake',
      targetIntervalMinutes: 45,
    );

    expect(updated.name, 'Water intake');
    expect(updated.targetIntervalMinutes, 45);
    expect(updated.targetInterval?.inMinutes, 45);

    final cleared = updated.copyWith(clearTargetInterval: true);
    expect(cleared.targetIntervalMinutes, isNull);
    expect(cleared.targetInterval, isNull);
  });
}
