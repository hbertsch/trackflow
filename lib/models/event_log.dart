class EventLog {
  const EventLog({
    required this.id,
    required this.eventTypeId,
    required this.timestamp,
    this.note,
    this.userId,
    this.userName,
  });

  final String id;
  final String eventTypeId;
  final DateTime timestamp;
  final String? note;
  final String? userId;
  final String? userName;

  EventLog copyWith({
    String? id,
    String? eventTypeId,
    DateTime? timestamp,
    String? note,
    String? userId,
    String? userName,
  }) {
    return EventLog(
      id: id ?? this.id,
      eventTypeId: eventTypeId ?? this.eventTypeId,
      timestamp: timestamp ?? this.timestamp,
      note: note ?? this.note,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'eventTypeId': eventTypeId,
      'timestamp': timestamp.toIso8601String(),
      'note': note,
      'userId': userId,
      'userName': userName,
    };
  }

  factory EventLog.fromJson(Map<String, dynamic> json) {
    return EventLog(
      id: json['id'] as String,
      eventTypeId: json['eventTypeId'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      note: json['note'] as String?,
      userId: json['userId'] as String?,
      userName: json['userName'] as String?,
    );
  }
}
