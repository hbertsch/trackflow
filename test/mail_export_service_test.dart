import 'package:flutter_test/flutter_test.dart';

import 'package:medi_tracker/models/event_type.dart';
import 'package:medi_tracker/models/event_log.dart';
import 'package:medi_tracker/services/mail_export_service.dart';

void main() {
  test('MailExportService builds CSV and attachments', () {
  const service = MailExportService();

    const event = EventType(
      id: 'e1',
      name: 'Test Event',
      iconName: 'star',
      colorValue: 0xFF112233,
      targetIntervalMinutes: 60,
      sortOrder: 0,
    );

    final logs = [
      EventLog(
        id: 'l1',
        eventTypeId: 'e1',
        timestamp: DateTime(2024, 1, 1, 12, 0),
        note: 'note',
        userName: 'Alice',
      ),
    ];

    final attachments = service.buildAttachments([event], (id) => id == event.id ? logs : []);

    expect(attachments.length, 1);
    expect(attachments.first.filename, 'Test_Event.csv');
    expect(attachments.first.mimeType, 'text/csv');
    expect(attachments.first.bytes.isNotEmpty, true);
  });
}
