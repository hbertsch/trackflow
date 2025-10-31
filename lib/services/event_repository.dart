import '../models/event_log.dart';
import '../models/event_type.dart';
import 'storage/file_storage.dart';

class EventData {
  EventData({
    required this.events,
    required this.logs,
  });

  final List<EventType> events;
  final List<EventLog> logs;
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
    return EventData(events: events, logs: logs);
  }

  Future<void> persist(List<EventType> events, List<EventLog> logs) {
    return _storage.write({
      'events': events.map((e) => e.toJson()).toList(),
      'logs': logs.map((e) => e.toJson()).toList(),
    });
  }
}
