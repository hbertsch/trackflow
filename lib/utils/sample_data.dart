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
    _buildSampleCsv(
      eventName: l10n.sampleEventMailboxName,
      iconName: 'documents',
      color: '#FFDF323B',
      targetIntervalMinutes: 2 * 24 * 60,
      sampleUsers: users,
      plan: [
        _DailyLogPlan(
          daysAgo: 0,
          count: 3,
          offsets: _everyHours([1, 3, 6]),
          note: l10n.sampleEventMailboxNoteMorning,
        ),
        _DailyLogPlan(daysAgo: 1, count: 1, offsets: _atHours([8])),
        _DailyLogPlan(
          daysAgo: 2,
          count: 4,
          offsets: _everyHours([2, 4]),
          note: l10n.sampleEventMailboxNotePackage,
        ),
        _DailyLogPlan(daysAgo: 4, count: 2, offsets: _atHours([9, 20])),
        const _DailyLogPlan(daysAgo: 5, count: 0, offsets: []),
        _DailyLogPlan(daysAgo: 6, count: 5, offsets: _everyHours([1, 2, 5])),
        _DailyLogPlan(daysAgo: 7, count: 2, offsets: _atHours([10, 19])),
        const _DailyLogPlan(daysAgo: 8, count: 0, offsets: []),
        _DailyLogPlan(daysAgo: 9, count: 3, offsets: _atHours([8, 12, 18])),
        _DailyLogPlan(daysAgo: 10, count: 1, offsets: _atHours([17])),
        const _DailyLogPlan(daysAgo: 11, count: 0, offsets: []),
        _DailyLogPlan(daysAgo: 12, count: 2, offsets: _atHours([9, 16])),
        _DailyLogPlan(daysAgo: 13, count: 1, offsets: _atHours([8])),
        _DailyLogPlan(daysAgo: 14, count: 3, offsets: _atHours([7, 13, 20])),
      ],
    ),
    _buildSampleCsv(
      eventName: l10n.sampleEventWateringName,
      iconName: 'plant',
      color: '#FF7DAF42',
      sampleUsers: users,
      plan: [
        _DailyLogPlan(
          daysAgo: 0,
          count: 1,
          offsets: _atHours([7]),
          note: l10n.sampleEventWateringNoteMorning,
        ),
        const _DailyLogPlan(daysAgo: 1, count: 0, offsets: []),
        _DailyLogPlan(daysAgo: 2, count: 1, offsets: _atHours([21])),
        _DailyLogPlan(
          daysAgo: 3,
          count: 2,
          offsets: _atHours([6, 22]),
          note: l10n.sampleEventWateringNoteFertilizer,
        ),
        const _DailyLogPlan(daysAgo: 4, count: 0, offsets: []),
        _DailyLogPlan(daysAgo: 5, count: 1, offsets: _atHours([8])),
        _DailyLogPlan(daysAgo: 6, count: 3, offsets: _atHours([7, 12, 20])),
        _DailyLogPlan(daysAgo: 7, count: 2, offsets: _atHours([9, 18])),
        const _DailyLogPlan(daysAgo: 8, count: 0, offsets: []),
        _DailyLogPlan(daysAgo: 9, count: 1, offsets: _atHours([21])),
        _DailyLogPlan(daysAgo: 10, count: 2, offsets: _atHours([7, 19])),
        const _DailyLogPlan(daysAgo: 11, count: 0, offsets: []),
        _DailyLogPlan(daysAgo: 12, count: 3, offsets: _atHours([6, 13, 20])),
        _DailyLogPlan(daysAgo: 13, count: 1, offsets: _atHours([7])),
        _DailyLogPlan(daysAgo: 14, count: 2, offsets: _atHours([8, 22])),
      ],
    ),
    _buildSampleCsv(
      eventName: l10n.sampleEventCleaningName,
      iconName: 'cleaning',
      color: '#FF7C4DFF',
      sampleUsers: users,
      plan: [
        _DailyLogPlan(
          daysAgo: 0,
          count: 2,
          offsets: _atHours([7, 19]),
          note: l10n.sampleEventCleaningNoteDeep,
        ),
        _DailyLogPlan(daysAgo: 1, count: 2, offsets: _atHours([8, 20])),
        _DailyLogPlan(daysAgo: 2, count: 1, offsets: _atHours([21])),
        _DailyLogPlan(daysAgo: 3, count: 2, offsets: _atHours([7, 20])),
        const _DailyLogPlan(daysAgo: 4, count: 0, offsets: []),
        _DailyLogPlan(daysAgo: 5, count: 2, offsets: _atHours([7, 21])),
        _DailyLogPlan(daysAgo: 6, count: 3, offsets: _atHours([6, 14, 22])),
        _DailyLogPlan(daysAgo: 7, count: 1, offsets: _atHours([9])),
        _DailyLogPlan(daysAgo: 8, count: 2, offsets: _atHours([8, 18])),
        const _DailyLogPlan(daysAgo: 9, count: 0, offsets: []),
        _DailyLogPlan(daysAgo: 10, count: 3, offsets: _atHours([7, 13, 21])),
        _DailyLogPlan(daysAgo: 11, count: 1, offsets: _atHours([20])),
        const _DailyLogPlan(daysAgo: 12, count: 0, offsets: []),
        _DailyLogPlan(daysAgo: 13, count: 2, offsets: _atHours([6, 19])),
        _DailyLogPlan(daysAgo: 14, count: 1, offsets: _atHours([8])),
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
