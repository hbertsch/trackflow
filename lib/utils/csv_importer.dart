import 'package:csv/csv.dart';

class ImportedEventData {
  ImportedEventData({
    required this.name,
    required this.logs,
    this.iconName,
    this.colorValue,
    this.targetIntervalMinutes,
  });

  final String name;
  final String? iconName;
  final int? colorValue;
  final int? targetIntervalMinutes;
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
  final intervalIdx = indexOf('target interval');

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

    if (intervalIdx != -1 && row.length > intervalIdx) {
      final intervalValue = _cleanString(row[intervalIdx]);
      final parsedInterval = _parseIntervalMinutes(intervalValue);
      if (parsedInterval != null && entry.targetIntervalMinutes == null) {
        entry.targetIntervalMinutes = parsedInterval;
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
          targetIntervalMinutes: event.targetIntervalMinutes,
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
  int? targetIntervalMinutes;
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

int? _parseIntervalMinutes(String? value) {
  if (value == null) return null;
  final trimmed = value.trim();
  if (trimmed.isEmpty) return null;
  final isoCandidate = trimmed.toUpperCase();
  final isoMatch =
      RegExp(r'^P(?:(\d+)D)?(?:T(?:(\d+)H)?(?:(\d+)M)?(?:(\d+)S)?)?$').firstMatch(isoCandidate);
  if (isoMatch != null) {
    int minutes = 0;
    final days = isoMatch.group(1);
    final hours = isoMatch.group(2);
    final mins = isoMatch.group(3);
    final seconds = isoMatch.group(4);
    if (days != null) {
      minutes += (int.tryParse(days) ?? 0) * 1440;
    }
    if (hours != null) {
      minutes += (int.tryParse(hours) ?? 0) * 60;
    }
    if (mins != null) {
      minutes += int.tryParse(mins) ?? 0;
    }
    if (minutes == 0 && seconds != null) {
      final sec = int.tryParse(seconds) ?? 0;
      if (sec > 0) {
        minutes = (sec / 60).ceil();
      }
    }
    if (minutes > 0) {
      return minutes;
    }
  }

  final lower = trimmed.toLowerCase();
  final match = RegExp(r'^(\d+)\s*([a-z]*)').firstMatch(lower);
  if (match != null) {
    final amount = int.tryParse(match.group(1)!);
    if (amount != null) {
      final unit = match.group(2) ?? '';
      switch (unit) {
        case '':
        case 'm':
        case 'min':
        case 'mins':
        case 'minute':
        case 'minutes':
          return amount;
        case 'h':
        case 'hr':
        case 'hrs':
        case 'hour':
        case 'hours':
          return amount * 60;
        case 'd':
        case 'day':
        case 'days':
          return amount * 1440;
      }
    }
  }
  final digits = RegExp(r'\d+').firstMatch(lower)?.group(0);
  return digits != null ? int.tryParse(digits) : null;
}
