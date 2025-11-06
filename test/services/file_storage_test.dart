import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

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

  setUpAll(() async {
    originalPlatform = PathProviderPlatform.instance;
  });

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('file_storage_test');
    PathProviderPlatform.instance = _FakePathProviderPlatform(tempDir);
  });

  tearDown(() async {
    PathProviderPlatform.instance = originalPlatform;
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('read returns defaults when file does not exist', () async {
    final storage = FileStorage();
    final data = await storage.read();

    expect(data['events'], isEmpty);
    expect(data['logs'], isEmpty);
    expect(data['users'], isEmpty);

    final settings = data['settings'] as Map<String, dynamic>;
    expect(settings['dotRange'], 'month');
    expect(settings['notificationsEnabled'], isFalse);
    expect(settings['mail'], isNull);
    expect(settings['languageCode'], isNull);
  });

  test('write persists data and read retrieves same structure', () async {
    final storage = FileStorage();
    final payload = {
      'events': [
        {'id': '1', 'name': 'Event', 'iconName': 'bell', 'colorValue': 0xFFFFFFFF}
      ],
      'logs': [],
      'users': [],
      'settings': {
        'dotRange': 'week',
        'notificationsEnabled': true,
        'mail': null,
        'languageCode': 'en',
      },
    };

    await storage.write(payload);
    final readBack = await storage.read();

    expect(readBack, payload);
  });

  test('corrupted file falls back to defaults', () async {
    final storage = FileStorage();
    final file = File('${tempDir.path}/medi_tracker_data.json');
    await file.writeAsString('{not valid json');

    final data = await storage.read();
    expect(data['events'], isEmpty);
    expect(data['settings']['dotRange'], 'month');
  });
}
