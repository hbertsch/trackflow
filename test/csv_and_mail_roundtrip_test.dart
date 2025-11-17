import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:medi_tracker/models/event_log.dart';
import 'package:medi_tracker/models/event_type.dart';
import 'package:medi_tracker/models/mail_settings.dart';
import 'package:medi_tracker/models/user.dart';
import 'package:medi_tracker/models/dot_range.dart';
import 'package:medi_tracker/state/event_controller.dart';
import 'package:medi_tracker/services/event_repository.dart';
import 'package:medi_tracker/services/mail_export_service.dart';
import 'package:medi_tracker/utils/csv_importer.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('CSV export/import preserves event metadata and logs', () async {
    final inMemoryRepo = _InMemoryEventRepository();
    final controller = EventController(repository: inMemoryRepo);
    await controller.initialize();

    final event = await controller.createEvent(
      name: 'Sync Test',
      iconName: 'alarm',
      colorValue: 0xFF112233,
      targetInterval: const Duration(hours: 6),
    );

    await controller.logEvent(
      event.id,
      timestamp: DateTime(2024, 01, 10, 8, 0),
      note: 'Morning check',
      userId: null,
    );
    await controller.logEvent(
      event.id,
      timestamp: DateTime(2024, 01, 11, 20, 30),
      note: 'Evening check',
      userId: null,
    );

    final logs = controller.logsForEvent(event.id);
    final csv = const MailExportService().buildCsvFor(event, logs);

    final imported = parseEventCsv(csv);
    expect(imported, hasLength(1));
    final importedEvent = imported.first;

    expect(importedEvent.name, event.name);
    expect(importedEvent.iconName, event.iconName);
    expect(importedEvent.colorValue, event.colorValue);
    expect(importedEvent.targetIntervalMinutes, event.targetIntervalMinutes);
    expect(importedEvent.logs, hasLength(2));
    expect(importedEvent.logs.first.timestamp, DateTime(2024, 01, 10, 8, 0));
    expect(importedEvent.logs.last.note, 'Evening check');
  });

  test('Mail attachment bytes equal exported CSV and parse roundtrip', () async {
    final inMemoryRepo = _InMemoryEventRepository();
    final controller = EventController(repository: inMemoryRepo);
    await controller.initialize();

    final event = await controller.createEvent(
      name: 'Export Test',
      iconName: 'alarm',
      colorValue: 0xFF112233,
      targetInterval: const Duration(hours: 6),
    );

    await controller.logEvent(
      event.id,
      timestamp: DateTime(2024, 01, 10, 8, 0),
      note: 'Morning check',
      userId: null,
    );

    final logs = controller.logsForEvent(event.id);
    final csv = const MailExportService().buildCsvFor(event, logs);

    // Simulate attachment bytes as created in EventController._buildMailAttachments
    final bytes = utf8.encode(csv);

    // Simulate mail native layer reconstructing string from bytes
    final reconstructed = String.fromCharCodes(bytes);
    expect(reconstructed, equals(csv));

    // Ensure parsing the reconstructed CSV yields the same event data
    final imported = parseEventCsv(reconstructed);
    expect(imported, hasLength(1));
    final importedEvent = imported.first;
    expect(importedEvent.name, event.name);
    expect(importedEvent.logs, hasLength(1));
    expect(importedEvent.logs.first.note, 'Morning check');
  });
}

class _InMemoryEventRepository implements EventRepository {
  _InMemoryEventRepository()
      : _storage = _MemoryStorage({
          'events': [],
          'logs': [],
          'users': [],
          'settings': {
            'dotRange': 'month',
            'notificationsEnabled': false,
            'mail': null,
            'languageCode': null,
          },
        });

  final _MemoryStorage _storage;

  @override
  Future<EventData> load() async {
    final raw = await _storage.read();
    final events = (raw['events'] as List<dynamic>? ?? [])
        .map((e) => EventType.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    final logs = (raw['logs'] as List<dynamic>? ?? [])
        .map((e) => EventLog.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    return EventData(
      events: events,
      logs: logs,
      dotRange: raw['settings']['dotRange'] == 'week'
          ? DotRangeOption.week
          : raw['settings']['dotRange'] == 'year'
              ? DotRangeOption.year
              : DotRangeOption.month,
      users: const [],
      notificationsEnabled: false,
      mailSettings: null,
      languageCode: null,
    );
  }

  @override
  Future<void> persist(
    List<EventType> events,
    List<AppUser> users,
    List<EventLog> logs,
    DotRangeOption dotRange,
    bool notificationsEnabled,
    MailSettings? mailSettings,
    String? languageCode,
  ) async {
    await _storage.write({
      'events': events.map((e) => e.toJson()).toList(),
      'logs': logs.map((e) => e.toJson()).toList(),
      'users': users.map((e) => e.toJson()).toList(),
      'settings': {
        'dotRange': dotRange.name,
        'notificationsEnabled': notificationsEnabled,
        'mail': mailSettings?.toJson(),
        'languageCode': languageCode,
      },
    });
  }
}

class _MemoryStorage {
  _MemoryStorage(Map<String, dynamic> initial) : _store = initial;

  Map<String, dynamic> _store;

  Future<Map<String, dynamic>> read() async => _store;

  Future<void> write(Map<String, dynamic> value) async {
    _store = value;
  }
}
