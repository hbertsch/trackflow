import 'dart:async';

import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../models/dot_range.dart';
import '../models/event_log.dart';
import '../models/event_type.dart';
import '../services/event_repository.dart';

class EventController extends ChangeNotifier {
  EventController({required this.repository});

  final EventRepository repository;
  final Uuid _uuid = const Uuid();

  bool _isInitialized = false;
  List<EventType> _events = [];
  List<EventLog> _logs = [];
  Timer? _ticker;
  DateTime _now = DateTime.now();
  DotRangeOption _dotRange = DotRangeOption.month;

  bool get isInitialized => _isInitialized;
  List<EventType> get events => List.unmodifiable(_events);
  DateTime get currentTime => _now;
  DotRangeOption get dotRange => _dotRange;

  Future<void> initialize() async {
    final data = await repository.load();
    _events = data.events;
    _logs = data.logs;
    _dotRange = data.dotRange;
    _isInitialized = true;
    _startTicker();
    notifyListeners();
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      _now = DateTime.now();
      notifyListeners();
    });
  }

  Future<EventType> createEvent({
    required String name,
    required String iconName,
    required int colorValue,
    Duration? targetInterval,
  }) async {
    final event = EventType(
      id: _uuid.v4(),
      name: name,
      iconName: iconName,
      colorValue: colorValue,
      targetIntervalMinutes: targetInterval?.inMinutes,
    );
    _events = [..._events, event];
    await _persist();
    notifyListeners();
    return event;
  }

  Future<void> updateEvent(EventType updated) async {
    _events = _events.map((event) => event.id == updated.id ? updated : event).toList();
    await _persist();
    notifyListeners();
  }

  Future<void> deleteEvent(String eventId) async {
    _events = _events.where((event) => event.id != eventId).toList();
    _logs = _logs.where((log) => log.eventTypeId != eventId).toList();
    await _persist();
    notifyListeners();
  }

  Future<EventLog> logEvent(
    String eventId, {
    DateTime? timestamp,
    String? note,
  }) async {
    final log = EventLog(
      id: _uuid.v4(),
      eventTypeId: eventId,
      timestamp: timestamp ?? DateTime.now(),
      note: (note?.isNotEmpty ?? false) ? note : null,
    );
    _logs = [log, ..._logs];
    await _persist();
    notifyListeners();
    return log;
  }

  Future<void> deleteLog(String logId) async {
    _logs = _logs.where((log) => log.id != logId).toList();
    await _persist();
    notifyListeners();
  }

  List<EventLog> logsForEvent(String eventId) {
    return _logs.where((log) => log.eventTypeId == eventId).toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  EventLog? latestLogForEvent(String eventId) {
    try {
      return _logs.firstWhere((log) => log.eventTypeId == eventId);
    } catch (_) {
      return null;
    }
  }

  Duration? elapsedSinceLast(String eventId) {
    final latest = latestLogForEvent(eventId);
    if (latest == null) return null;
    return _now.difference(latest.timestamp);
  }

  Future<void> setDotRange(DotRangeOption range) async {
    if (_dotRange == range) return;
    _dotRange = range;
    await _persist();
    notifyListeners();
  }

  Future<void> _persist() async {
    await repository.persist(_events, _logs, _dotRange);
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}
