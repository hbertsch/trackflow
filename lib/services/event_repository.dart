import '../models/dot_range.dart';
import '../models/event_log.dart';
import '../models/event_type.dart';
import 'storage/file_storage.dart';

class EventData {
  EventData({
    required this.events,
    required this.logs,
    required this.dotRange,
  });

  final List<EventType> events;
  final List<EventLog> logs;
  final DotRangeOption dotRange;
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
    final settings = raw['settings'] as Map<String, dynamic>? ?? const {};
    final dotRange = DotRangeOption.fromStorage(settings['dotRange'] as String?);

    return EventData(
      events: events,
      logs: logs,
      dotRange: dotRange,
    );
  }

  Future<void> persist(List<EventType> events, List<EventLog> logs, DotRangeOption dotRange) {
    return _storage.write({
      'events': events.map((e) => e.toJson()).toList(),
      'logs': logs.map((e) => e.toJson()).toList(),
      'settings': {
        'dotRange': dotRange.name,
      },
    });
  }
}
