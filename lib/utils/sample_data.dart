String _buildSampleCsv({
  required String eventName,
  required String iconName,
  required String color,
  required List<_DailyLogPlan> plan,
}) {
  final now = DateTime.now();
  final buffer = StringBuffer('Event,Timestamp (ISO8601),User,Note,Icon,Color\n');
  for (final entry in plan) {
    final dayBase = DateTime(now.year, now.month, now.day).subtract(Duration(days: entry.daysAgo));
    for (var i = 0; i < entry.count; i++) {
      final timestamp = dayBase.add(entry.offsets[i % entry.offsets.length]);
      final user = (entry.daysAgo + i).isEven ? 'User 1' : 'User 2';
      final note = (i == 0 && entry.note != null) ? entry.note! : '';
      buffer.writeln(
        '$eventName,${timestamp.toIso8601String()},$user,$note,$iconName,$color',
      );
    }
  }
  return buffer.toString().trim();
}

List<String> generateSampleCsvs() {
  return [
    _buildSampleCsv(
      eventName: 'Checked the postbox',
      iconName: 'documents',
      color: '#FF9C27B0',
      plan: [
        _DailyLogPlan(daysAgo: 0, count: 3, offsets: _everyHours([1, 3, 6]), note: 'Morning mail sweep'),
        _DailyLogPlan(daysAgo: 1, count: 1, offsets: _atHours([8])),
        _DailyLogPlan(daysAgo: 2, count: 4, offsets: _everyHours([2, 4]), note: 'Package pickup day'),
        _DailyLogPlan(daysAgo: 4, count: 2, offsets: _atHours([9, 20])),
        const _DailyLogPlan(daysAgo: 5, count: 0, offsets: []),
        _DailyLogPlan(daysAgo: 6, count: 5, offsets: _everyHours([1, 2, 5])),
      ],
    ),
    _buildSampleCsv(
      eventName: 'Watered the plants',
      iconName: 'plant',
      color: '#FFFF4081',
      plan: [
        _DailyLogPlan(daysAgo: 0, count: 1, offsets: _atHours([7]), note: 'Morning watering round'),
        const _DailyLogPlan(daysAgo: 1, count: 0, offsets: []),
        _DailyLogPlan(daysAgo: 2, count: 1, offsets: _atHours([21])),
        _DailyLogPlan(daysAgo: 3, count: 2, offsets: _atHours([6, 22]), note: 'Fertilizer day'),
        const _DailyLogPlan(daysAgo: 4, count: 0, offsets: []),
        _DailyLogPlan(daysAgo: 5, count: 1, offsets: _atHours([8])),
        _DailyLogPlan(daysAgo: 6, count: 3, offsets: _atHours([7, 12, 20])),
      ],
    ),
    _buildSampleCsv(
      eventName: 'Cleaned the bath',
      iconName: 'cleaning',
      color: '#FF8BC34A',
      plan: [
        _DailyLogPlan(daysAgo: 0, count: 2, offsets: _atHours([7, 19]), note: 'Deep scrub session'),
        _DailyLogPlan(daysAgo: 1, count: 2, offsets: _atHours([8, 20])),
        _DailyLogPlan(daysAgo: 2, count: 1, offsets: _atHours([21])),
        _DailyLogPlan(daysAgo: 3, count: 2, offsets: _atHours([7, 20])),
        const _DailyLogPlan(daysAgo: 4, count: 0, offsets: []),
        _DailyLogPlan(daysAgo: 5, count: 2, offsets: _atHours([7, 21])),
        _DailyLogPlan(daysAgo: 6, count: 3, offsets: _atHours([6, 14, 22])),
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
