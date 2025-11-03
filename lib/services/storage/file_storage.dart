import 'dart:convert';
import 'dart:io' as io;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FileStorage {
  static const String _fileName = 'medi_tracker_data.json';
  static const String _prefsKey = 'medi_tracker_data_blob';

  Future<io.File> _dataFile() async {
    final directory = await getApplicationDocumentsDirectory();
    final file = io.File('${directory.path}/$_fileName');
    if (!await file.exists()) {
      await file.create(recursive: true);
      await file.writeAsString(
        jsonEncode({
          'events': [],
          'logs': [],
          'users': [],
          'settings': {
            'dotRange': 'month',
            'notificationsEnabled': false,
            'mail': null,
            'languageCode': null,
          }
        }),
      );
    }
    return file;
  }

  Future<Map<String, dynamic>> read() async {
    final defaults = {
      'events': [],
      'logs': [],
      'users': [],
      'settings': {
        'dotRange': 'month',
        'notificationsEnabled': false,
        'mail': null,
        'languageCode': null,
      }
    };
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefsKey);
      if (raw == null || raw.trim().isEmpty) {
        return defaults;
      }
      try {
        return jsonDecode(raw) as Map<String, dynamic>;
      } catch (_) {
        return defaults;
      }
    }

    final file = await _dataFile();
    final content = await file.readAsString();
    if (content.trim().isEmpty) {
      return defaults;
    }
    try {
      return jsonDecode(content) as Map<String, dynamic>;
    } catch (_) {
      // If file is corrupted fall back to empty lists.
      return defaults;
    }
  }

  Future<void> write(Map<String, dynamic> payload) async {
    final json = jsonEncode(payload);
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsKey, json);
      return;
    }

    final file = await _dataFile();
    await file.writeAsString(json);
  }
}
