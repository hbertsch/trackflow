import '../models/dot_range.dart';
import '../models/event_log.dart';
import '../models/event_type.dart';
import '../models/mail_settings.dart';
import '../models/user.dart';
import 'storage/file_storage.dart';

class EventData {
  EventData({
    required this.events,
    required this.logs,
    required this.dotRange,
    required this.users,
    required this.notificationsEnabled,
    required this.mailSettings,
    required this.languageCode,
  });

  final List<EventType> events;
  final List<EventLog> logs;
  final DotRangeOption dotRange;
  final List<AppUser> users;
  final bool notificationsEnabled;
  final MailSettings? mailSettings;
  final String? languageCode;
}

class EventRepository {
  EventRepository(this._storage);

  final FileStorage _storage;

  Future<EventData> load() async {
    final raw = await _storage.read();
    final events = (raw['events'] as List<dynamic>? ?? [])
        .map((e) => EventType.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    final logs = (raw['logs'] as List<dynamic>? ?? [])
        .map((e) => EventLog.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    final users = (raw['users'] as List<dynamic>? ?? [])
        .map((e) => AppUser.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    final settings = raw['settings'] as Map<String, dynamic>? ?? const {};
    final dotRange = DotRangeOption.fromStorage(settings['dotRange'] as String?);
    final notificationsEnabled = settings['notificationsEnabled'] as bool? ?? false;
    MailSettings? mailSettings;
    final mailRaw = settings['mail'];
    if (mailRaw is Map) {
      mailSettings = MailSettings.fromJson(Map<String, dynamic>.from(mailRaw));
    }
    final languageCode = settings['languageCode'] as String?;

    return EventData(
      events: events,
      logs: logs,
      dotRange: dotRange,
      users: users,
      notificationsEnabled: notificationsEnabled,
      mailSettings: mailSettings,
      languageCode: languageCode,
    );
  }

  Future<void> persist(
    List<EventType> events,
    List<AppUser> users,
    List<EventLog> logs,
    DotRangeOption dotRange,
    bool notificationsEnabled,
    MailSettings? mailSettings,
    String? languageCode,
  ) {
    final orderedEvents = [...events]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return _storage.write({
      'events': orderedEvents.map((e) => e.toJson()).toList(),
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
