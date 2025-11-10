import 'dart:convert';

import 'package:csv/csv.dart';

import '../models/event_log.dart';
import '../models/event_type.dart';
import 'mail_service_interface.dart';

/// Small service responsible for building CSV exports and mail attachments.
///
/// This keeps CSV/mime-specific logic outside of `EventController` and makes
/// the behavior easy to unit test.
class MailExportService {
  const MailExportService();

  String buildCsvFor(EventType event, List<EventLog> logs) {
    final rows = <List<String>>[
      [
        'Event',
        'Timestamp (ISO8601)',
        'User',
        'Note',
        'Icon',
        'Color',
        'Target Interval (minutes)',
      ],
      ...logs.map(
        (log) => [
          event.name,
          log.timestamp.toIso8601String(),
          log.userName ?? '',
          log.note ?? '',
          event.iconName,
          _formatColorHex(event.colorValue),
          event.targetIntervalMinutes?.toString() ?? '',
        ],
      ),
    ];
    return const ListToCsvConverter().convert(rows);
  }

  List<MailAttachment> buildAttachments(
    List<EventType> events,
    List<EventLog> Function(String eventId) logsForEvent,
  ) {
    final attachments = <MailAttachment>[];
    for (final event in events) {
      final logs = logsForEvent(event.id);
      if (logs.isEmpty) continue;
      final csv = buildCsvFor(event, logs);
      attachments.add(
        MailAttachment(
          filename: '${_sanitizeFileName(event.name)}.csv',
          bytes: utf8.encode(csv),
          mimeType: 'text/csv',
        ),
      );
    }
    return attachments;
  }

  String _sanitizeFileName(String input) {
    final sanitized = input.replaceAll(RegExp(r'[^a-zA-Z0-9._-]+'), '_');
    if (sanitized.isEmpty) return 'event';
    return sanitized;
  }

  String _formatColorHex(int colorValue) {
    return '#${colorValue.toRadixString(16).padLeft(8, '0').toUpperCase()}';
  }
}
