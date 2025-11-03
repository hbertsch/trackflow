import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../utils/app_text_styles.dart';

class IntervalChart extends StatelessWidget {
  const IntervalChart({
    super.key,
    required this.intervals,
    required this.barColor,
  });

  final List<Duration> intervals;
  final Color barColor;

  @override
  Widget build(BuildContext context) {
    if (intervals.isEmpty) {
      return const _ChartPlaceholder();
    }

    final reversedIntervals = intervals.reversed.toList();
    final maxHours = reversedIntervals.map((d) => d.inMinutes / 60).fold<double>(
          1,
          (previousValue, element) => element > previousValue ? element : previousValue,
        );

    return SizedBox(
      height: 220,
      child: BarChart(
        BarChartData(
          barTouchData: BarTouchData(
            enabled: true,
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (_) => Colors.black87,
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                final hours = rod.toY;
                final duration = Duration(minutes: (hours * 60).round());
                return BarTooltipItem(_formatDuration(duration), const TextStyle(color: Colors.white));
              },
            ),
          ),
          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 28,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      '#${reversedIntervals.length - index}',
                      style: AppTextStyles.bodySmall(context),
                    ),
                  );
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  if (value == 0) {
                    return const Text('0h');
                  }
                  return Text('${value.round()}h');
                },
              ),
            ),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(show: false),
          gridData: FlGridData(show: true, horizontalInterval: (maxHours / 4).clamp(1, double.infinity)),
          barGroups: reversedIntervals.asMap().entries.map((entry) {
            final index = entry.key;
            final hours = entry.value.inMinutes / 60;
            return BarChartGroupData(
              x: index,
              barRods: [
                BarChartRodData(
                  toY: hours,
                  color: barColor,
                  borderRadius: BorderRadius.circular(6),
                  width: 16,
                ),
              ],
            );
          }).toList(),
          maxY: (maxHours * 1.2).clamp(2, double.infinity),
        ),
      ),
    );
  }

  String _formatDuration(Duration duration) {
    final days = duration.inDays;
    final hours = duration.inHours % 24;
    final minutes = duration.inMinutes % 60;
    if (days > 0) {
      return '${days}d ${hours}h';
    }
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }
    return '${duration.inMinutes}m';
  }
}

class _ChartPlaceholder extends StatelessWidget {
  const _ChartPlaceholder();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      height: 180,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: scheme.outline.withValues(alpha: 0.3),
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        'Log at least two entries to see spacing over time.',
        textAlign: TextAlign.center,
        style: AppTextStyles.body(context),
      ),
    );
  }
}
