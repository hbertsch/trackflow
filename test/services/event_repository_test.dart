import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import 'package:medi_tracker/models/dot_range.dart';
import 'package:medi_tracker/models/event_log.dart';
import 'package:medi_tracker/models/event_type.dart';
import 'package:medi_tracker/models/mail_settings.dart';
import 'package:medi_tracker/models/user.dart';
import 'package:medi_tracker/services/event_repository.dart';
import 'package:medi_tracker/services/storage/file_storage.dart';

class _FakePathProviderPlatform extends PathProviderPlatform {
  _FakePathProviderPlatform(this.directory);

  final Directory directory;

  @override
  Future<String?> getApplicationDocumentsPath() async => directory.path;
}

void main() {
  late Directory tempDir;
  late PathProviderPlatform originalPlatform;
  late FileStorage storage;
  late EventRepository repository;

  setUpAll(() {
    originalPlatform = PathProviderPlatform.instance;
  });

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('event_repository_test');
    PathProviderPlatform.instance = _FakePathProviderPlatform(tempDir);
    storage = FileStorage();
    repository = EventRepository(storage);
  });

  tearDown(() async {
    PathProviderPlatform.instance = originalPlatform;
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('persist and load maintain sorted events and logs', () async {
    final events = [
      EventType(
        id: 'b',
        name: 'Second',
        iconName: 'star',
        colorValue: 0xFF0000FF,
        targetIntervalMinutes: 120,
        sortOrder: 5,
      ),
      EventType(
        id: 'a',
        name: 'First',
        iconName: 'alarm',
        colorValue: 0xFF00FF00,
        targetIntervalMinutes: 60,
        sortOrder: 1,
      ),
    ];

    final logs = [
      EventLog(
        id: 'log-old',
        eventTypeId: 'a',
        timestamp: DateTime(2024, 1, 1, 8, 0),
        userName: 'Alice',
      ),
      EventLog(
        id: 'log-new',
        eventTypeId: 'a',
        timestamp: DateTime(2024, 1, 2, 9, 0),
        userName: 'Alice',
      ),
    ];

    final users = [
      AppUser(id: 'user-1', name: 'Alice'),
    ];

    final mailSettings = MailSettings(
      smtpHost: 'smtp.example.com',
      smtpPort: 587,
      useTls: true,
      username: 'user',
      password: 'pass',
      fromAddress: 'from@example.com',
      toAddress: 'to@example.com',
      autoSendEnabled: true,
      frequency: MailSendFrequency.weekly,
    );

    await repository.persist(
      events,
      users,
      logs,
      DotRangeOption.year,
      true,
      mailSettings,
      'de',
    );

    final data = await repository.load();

    // Events sorted by sortOrder ascending
    expect(data.events.map((e) => e.id).toList(), ['a', 'b']);
    // Logs sorted descending by timestamp
    expect(data.logs.map((l) => l.id).toList(), ['log-new', 'log-old']);
    expect(data.users.single.name, 'Alice');
    expect(data.dotRange, DotRangeOption.year);
    expect(data.notificationsEnabled, isTrue);
    expect(data.mailSettings?.smtpHost, 'smtp.example.com');
    expect(data.languageCode, 'de');
  });
}
