class EventLog {
  EventLog({
    required this.id,
    required this.eventTypeId,
    required this.timestamp,
    this.note,
  });

  final String id;
  final String eventTypeId;
  final DateTime timestamp;
  final String? note;

  EventLog copyWith({
    String? id,
    String? eventTypeId,
    DateTime? timestamp,
    String? note,
  }) {
    return EventLog(
      id: id ?? this.id,
      eventTypeId: eventTypeId ?? this.eventTypeId,
      timestamp: timestamp ?? this.timestamp,
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'eventTypeId': eventTypeId,
      'timestamp': timestamp.toIso8601String(),
      'note': note,
    };
  }

  factory EventLog.fromJson(Map<String, dynamic> json) {
    return EventLog(
      id: json['id'] as String,
      eventTypeId: json['eventTypeId'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      note: json['note'] as String?,
    );
  }
}
