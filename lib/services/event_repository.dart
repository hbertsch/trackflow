import '../models/dot_range.dart';
import '../models/event_log.dart';
import '../models/event_type.dart';
import '../models/user.dart';
import 'storage/file_storage.dart';

class EventData {
  EventData({
    required this.events,
    required this.logs,
    required this.dotRange,
    required this.users,
    required this.notificationsEnabled,
  });

  final List<EventType> events;
  final List<EventLog> logs;
  final DotRangeOption dotRange;
  final List<AppUser> users;
  final bool notificationsEnabled;
}

class EventRepository {
  EventRepository(this._storage);

  final FileStorage _storage;

  Future<EventData> load() async {
    final raw = await _storage.read();
    final events = (raw['events'] as List<dynamic>? ?? [])
        .map((e) => EventType.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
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

    return EventData(
      events: events,
      logs: logs,
      dotRange: dotRange,
      users: users,
      notificationsEnabled: notificationsEnabled,
    );
  }

  Future<void> persist(
    List<EventType> events,
    List<AppUser> users,
    List<EventLog> logs,
    DotRangeOption dotRange,
    bool notificationsEnabled,
  ) {
    return _storage.write({
      'events': events.map((e) => e.toJson()).toList(),
      'logs': logs.map((e) => e.toJson()).toList(),
      'users': users.map((e) => e.toJson()).toList(),
      'settings': {
        'dotRange': dotRange.name,
        'notificationsEnabled': notificationsEnabled,
      },
    });
  }
}
