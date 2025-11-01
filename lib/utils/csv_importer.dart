import 'package:csv/csv.dart';

class ImportedEventData {
  ImportedEventData({
    required this.name,
    required this.logs,
    this.iconName,
    this.colorValue,
  });

  final String name;
  final String? iconName;
  final int? colorValue;
  final List<ImportedLogEntry> logs;
}

class ImportedLogEntry {
  ImportedLogEntry({
    required this.timestamp,
    this.userName,
    this.note,
  });

  final DateTime timestamp;
  final String? userName;
  final String? note;
}

List<ImportedEventData> parseEventCsv(String csvContent) {
  final rows = const CsvToListConverter(eol: '\n').convert(
    csvContent,
    shouldParseNumbers: false,
  );
  if (rows.isEmpty) {
    return const [];
  }

  final header = rows.first.map((value) => _cleanString(value) ?? '').toList();

  int indexOf(String label) {
    final lower = label.toLowerCase();
    for (var i = 0; i < header.length; i++) {
      final column = header[i].toLowerCase();
      if (column == lower ||
          column.startsWith(lower) ||
          column.contains(lower)) {
        return i;
      }
    }
    return -1;
  }

  final eventIdx = indexOf('event');
  final timestampIdx = indexOf('timestamp');
  final userIdx = indexOf('user');
  final noteIdx = indexOf('note');
  final iconIdx = indexOf('icon');
  final colorIdx = indexOf('color');

  if (eventIdx == -1 || timestampIdx == -1) {
    throw const FormatException('CSV must include Event and Timestamp columns.');
  }

  final Map<String, _EventAccumulator> acc = {};

  for (final row in rows.skip(1)) {
    if (row.length <= eventIdx || row.length <= timestampIdx) {
      continue;
    }
    final rawEvent = _cleanString(row[eventIdx]);
    final rawTimestamp = _cleanString(row[timestampIdx]);
    if (rawEvent == null || rawEvent.isEmpty || rawTimestamp == null || rawTimestamp.isEmpty) {
      continue;
    }

    DateTime? timestamp;
    try {
      timestamp = DateTime.parse(rawTimestamp);
    } catch (_) {
      continue;
    }

    final key = rawEvent;
    final entry = acc.putIfAbsent(
      key,
      () => _EventAccumulator(name: rawEvent),
    );

    if (iconIdx != -1 && row.length > iconIdx) {
      final iconValue = _cleanString(row[iconIdx]);
      if (iconValue != null && iconValue.isNotEmpty && entry.iconName == null) {
        entry.iconName = iconValue;
      }
    }

    if (colorIdx != -1 && row.length > colorIdx) {
      final colorValue = _cleanString(row[colorIdx]);
      final parsed = _parseColor(colorValue);
      if (parsed != null && entry.colorValue == null) {
        entry.colorValue = parsed;
      }
    }

    String? userName;
    if (userIdx != -1 && row.length > userIdx) {
      final value = _cleanString(row[userIdx]);
      if (value != null && value.isNotEmpty) {
        userName = value;
      }
    }

    String? note;
    if (noteIdx != -1 && row.length > noteIdx) {
      final value = _cleanString(row[noteIdx]);
      if (value != null && value.isNotEmpty) {
        note = value;
      }
    }

    entry.logs.add(
      ImportedLogEntry(
        timestamp: timestamp,
        userName: userName,
        note: note,
      ),
    );
  }

  return acc.values
      .where((event) => event.logs.isNotEmpty)
      .map(
        (event) => ImportedEventData(
          name: event.name,
          iconName: event.iconName,
          colorValue: event.colorValue,
          logs: event.logs
            ..sort((a, b) => a.timestamp.compareTo(b.timestamp)),
        ),
      )
      .toList();
}

class _EventAccumulator {
  _EventAccumulator({required this.name});

  final String name;
  String? iconName;
  int? colorValue;
  final List<ImportedLogEntry> logs = [];
}

int? _parseColor(String? value) {
  if (value == null) return null;
  final raw = value.trim();
  if (raw.isEmpty) return null;
  var normalized = raw.toUpperCase();
  if (normalized.startsWith('0X')) {
    normalized = normalized.substring(2);
  }
  if (normalized.startsWith('#')) {
    normalized = normalized.substring(1);
  }
  if (normalized.length == 6) {
    normalized = 'FF$normalized';
  }
  if (normalized.length != 8) {
    return null;
  }
  try {
    return int.parse(normalized, radix: 16);
  } catch (_) {
    return null;
  }
}

String? _cleanString(dynamic value) {
  if (value == null) return null;
  final str = value.toString().replaceAll('\ufeff', '').trim();
  if (str.isEmpty) {
    return null;
  }
  return str;
}
