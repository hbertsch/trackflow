import 'package:flutter/material.dart';

class EventType {
  const EventType({
    required this.id,
    required this.name,
    required this.iconName,
    required this.colorValue,
    this.targetIntervalMinutes,
    required this.sortOrder,
  });

  final String id;
  final String name;
  final String iconName;
  final int colorValue;
  final int? targetIntervalMinutes;
  final int sortOrder;

  Color get color => Color(colorValue);

  Duration? get targetInterval =>
      targetIntervalMinutes != null ? Duration(minutes: targetIntervalMinutes!) : null;

  EventType copyWith({
    String? id,
    String? name,
    String? iconName,
    int? colorValue,
    int? targetIntervalMinutes,
    bool clearTargetInterval = false,
    int? sortOrder,
  }) {
    return EventType(
      id: id ?? this.id,
      name: name ?? this.name,
      iconName: iconName ?? this.iconName,
      colorValue: colorValue ?? this.colorValue,
      targetIntervalMinutes:
          clearTargetInterval ? null : (targetIntervalMinutes ?? this.targetIntervalMinutes),
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'iconName': iconName,
      'colorValue': colorValue,
      'targetIntervalMinutes': targetIntervalMinutes,
      'sortOrder': sortOrder,
    };
  }

  factory EventType.fromJson(Map<String, dynamic> json) {
    return EventType(
      id: json['id'] as String,
      name: json['name'] as String,
      iconName: json['iconName'] as String,
      colorValue: json['colorValue'] as int,
      targetIntervalMinutes: json['targetIntervalMinutes'] as int?,
      sortOrder: json['sortOrder'] is int ? json['sortOrder'] as int : (json['sortOrder'] as num?)?.toInt() ?? 0,
    );
  }
}
