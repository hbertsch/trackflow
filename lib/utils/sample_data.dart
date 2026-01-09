import 'package:medi_tracker/l10n/app_localizations.dart';

String _buildSampleCsv({
  required String eventName,
  required String iconName,
  required String color,
  required List<_DailyLogPlan> plan,
  required List<String> sampleUsers,
  int? targetIntervalMinutes,
}) {
  final now = DateTime.now();
  final buffer =
      StringBuffer('Event,Timestamp (ISO8601),User,Note,Icon,Color,Target Interval (minutes)\n');
  final targetCell = targetIntervalMinutes?.toString() ?? '';
  for (final entry in plan) {
    final dayBase = DateTime(now.year, now.month, now.day).subtract(Duration(days: entry.daysAgo));
    final rawSpan = now.difference(dayBase);
    final maxOffset = entry.daysAgo == 0 ? (rawSpan.isNegative ? Duration.zero : rawSpan) : null;
    final offsets = entry.offsets.isEmpty && entry.count > 0 ? [Duration.zero] : entry.offsets;
    for (var i = 0; i < entry.count; i++) {
      var offset = offsets[i % offsets.length];
      if (entry.daysAgo == 0 && maxOffset != null && offset > maxOffset) {
        final adjustment = maxOffset - Duration(minutes: 5 * (i + 1));
        offset = adjustment.isNegative ? Duration.zero : adjustment;
      }
      var timestamp = dayBase.add(offset);
      if (timestamp.isAfter(now)) {
        final fallback = now.subtract(Duration(minutes: (i + 1) * 3));
        timestamp = fallback.isBefore(dayBase) ? dayBase : fallback;
      }
      final user = sampleUsers[(entry.daysAgo + i) % sampleUsers.length];
      final note = (i == 0 && entry.note != null) ? entry.note! : '';
      buffer.writeln(
        '$eventName,${timestamp.toIso8601String()},$user,$note,$iconName,$color,$targetCell',
      );
    }
  }
  return buffer.toString().trim();
}

List<String> generateSampleCsvs(AppLocalizations l10n) {
  final users = [
    l10n.sampleUserName(1),
    l10n.sampleUserName(2),
  ];
  return [
    // Medication - daily morning/evening routine
    _buildSampleCsv(
      eventName: l10n.sampleEventMedicationName,
      iconName: 'pill',
      color: '#FFDF323B',
      targetIntervalMinutes: 12 * 60,
      sampleUsers: users,
      plan: [
        for (var day = 0; day < 60; day++)
          _DailyLogPlan(
            daysAgo: day,
            count: 2,
            offsets: _atHours([8, 20]),
            note: day == 0 ? l10n.sampleEventMedicationNoteMorning : (day % 7 == 0 ? l10n.sampleEventMedicationNoteEvening : null),
          ),
      ],
    ),
    // Exercise - regular but not daily
    _buildSampleCsv(
      eventName: l10n.sampleEventExerciseName,
      iconName: 'running',
      color: '#FF7DAF42',
      targetIntervalMinutes: 2 * 24 * 60,
      sampleUsers: users,
      plan: [
        for (var day = 0; day < 60; day++)
          if (day % 2 == 0)
            _DailyLogPlan(
              daysAgo: day,
              count: 1,
              offsets: _atHours([7]),
              note: day == 0 ? l10n.sampleEventExerciseNoteWalk : (day % 6 == 0 ? l10n.sampleEventExerciseNoteGym : null),
            )
          else
            const _DailyLogPlan(daysAgo: 0, count: 0, offsets: []),
      ],
    ),
    // Team meetings - weekday pattern
    _buildSampleCsv(
      eventName: l10n.sampleEventMeetingName,
      iconName: 'people',
      color: '#FF2196F3',
      targetIntervalMinutes: 24 * 60,
      sampleUsers: users,
      plan: [
        for (var day = 0; day < 60; day++)
          if (day % 7 != 5 && day % 7 != 6) // Skip weekends (rough approximation)
            _DailyLogPlan(
              daysAgo: day,
              count: 1,
              offsets: _atHours([9]),
              note: day == 0 ? l10n.sampleEventMeetingNoteDaily : (day % 14 == 0 ? l10n.sampleEventMeetingNoteSprint : null),
            )
          else
            const _DailyLogPlan(daysAgo: 0, count: 0, offsets: []),
      ],
    ),
    // Meditation - semi-regular wellness routine
    _buildSampleCsv(
      eventName: l10n.sampleEventMeditationName,
      iconName: 'spa',
      color: '#FF7C4DFF',
      sampleUsers: users,
      plan: [
        for (var day = 0; day < 60; day++)
          if (day % 3 == 0)
            _DailyLogPlan(
              daysAgo: day,
              count: 1,
              offsets: _atHours([6]),
              note: day == 0 ? l10n.sampleEventMeditationNoteMorning : (day % 9 == 0 ? l10n.sampleEventMeditationNoteEvening : null),
            )
          else
            const _DailyLogPlan(daysAgo: 0, count: 0, offsets: []),
      ],
    ),
    // Vitamins - daily morning routine
    _buildSampleCsv(
      eventName: l10n.sampleEventVitaminsName,
      iconName: 'health',
      color: '#FF757575',
      targetIntervalMinutes: 24 * 60,
      sampleUsers: users,
      plan: [
        for (var day = 0; day < 60; day++)
          _DailyLogPlan(
            daysAgo: day,
            count: 1,
            offsets: _atHours([8]),
            note: day == 0 ? l10n.sampleEventVitaminsNoteD : (day % 7 == 0 ? l10n.sampleEventVitaminsNoteMulti : null),
          ),
      ],
    ),
  ];
}

List<Duration> _everyHours(List<int> hours) =>
    hours.map((h) => Duration(hours: h)).toList(growable: false);

List<Duration> _atHours(List<int> hours) =>
    hours.map((h) => Duration(hours: h)).toList(growable: false);

class _DailyLogPlan {
  const _DailyLogPlan({
    required this.daysAgo,
    required this.count,
    required this.offsets,
    this.note,
  });

  final int daysAgo;
  final int count;
  final List<Duration> offsets;
  final String? note;
}
