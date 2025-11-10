import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../utils/app_text_styles.dart';

class LogCountChart extends StatelessWidget {
  const LogCountChart({
    super.key,
    required this.logDates,
    required this.barColor,
    this.daysToDisplay = 14,
  });

  final List<DateTime> logDates;
  final Color barColor;
  final int daysToDisplay;

  @override
  Widget build(BuildContext context) {
    if (logDates.isEmpty) {
      return const _ChartPlaceholder();
    }

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final normalizedLogs = logDates
        .map((date) => DateTime(date.year, date.month, date.day))
        .toList();

    final totalBars = math.min(daysToDisplay, 14);
    final daySequence = List.generate(
      totalBars,
      (index) => today.subtract(Duration(days: totalBars - 1 - index)),
    );

    final counts = daySequence
        .map((day) => normalizedLogs
            .where((entry) => entry.year == day.year &&
                entry.month == day.month &&
                entry.day == day.day)
            .length
            .toDouble())
        .toList();

    final maxCount = counts.fold<double>(0, (prev, element) => element > prev ? element : prev);
    if (maxCount == 0) {
      return const _ChartPlaceholder();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = constraints.maxWidth;
        final isNarrow = screenWidth < 350;
        final barWidth = isNarrow ? 10.0 : 16.0;
        final labelStyle = AppTextStyles.bodySmall(context).copyWith(
          fontSize: isNarrow ? 9 : 11,
        );

        return SizedBox(
          height: isNarrow ? 200 : 220,
          child: BarChart(
            BarChartData(
              barTouchData: BarTouchData(
                enabled: true,
                touchTooltipData: BarTouchTooltipData(
                  getTooltipColor: (_) => Colors.black87,
                  getTooltipItem: (group, groupIndex, rod, rodIndex) {
                    final count = rod.toY.round();
                    return BarTooltipItem(
                      '$count',
                      TextStyle(
                        color: Colors.white,
                        fontSize: isNarrow ? 12 : 14,
                      ),
                    );
                  },
                ),
              ),
              titlesData: FlTitlesData(
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: isNarrow ? 24 : 28,
                    getTitlesWidget: (value, meta) {
                      final skipInterval = _labelSkipInterval(screenWidth, daySequence.length);
                      final index = value.toInt();
                      if (index < 0 ||
                          index >= daySequence.length ||
                          index % skipInterval != 0) {
                        return const SizedBox.shrink();
                      }
                      final day = daySequence[index];
                      final label = '${day.day}.${day.month}';
                      return Padding(
                        padding: EdgeInsets.only(top: isNarrow ? 4 : 8),
                        child: Text(label, style: labelStyle),
                      );
                    },
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: isNarrow ? 30 : 40,
                    interval: _yAxisInterval(maxCount, isNarrow),
                    getTitlesWidget: (value, meta) {
                      if (value == 0) {
                        return Text('0', style: labelStyle);
                      }
                      return Text('${value.round()}', style: labelStyle);
                    },
                  ),
                ),
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              ),
              gridData: FlGridData(
                show: true,
                horizontalInterval: _yAxisInterval(maxCount, isNarrow),
              ),
              borderData: FlBorderData(show: false),
              barGroups: List.generate(daySequence.length, (index) {
                return BarChartGroupData(
                  x: index,
                  barRods: [
                    BarChartRodData(
                      toY: counts[index],
                      width: barWidth,
                      borderRadius: BorderRadius.circular(isNarrow ? 3 : 6),
                      color: barColor,
                    ),
                  ],
                );
              }),
              maxY: (maxCount * 1.2).clamp(1, double.infinity),
            ),
          ),
        );
      },
    );
  }

  double _yAxisInterval(double maxCount, bool isNarrow) {
    if (maxCount <= 1) return 1;
    final divisions = isNarrow ? 3 : 4;
    return (maxCount / divisions).clamp(1, double.infinity);
  }

  int _labelSkipInterval(double screenWidth, int totalBars) {
    if (screenWidth >= 420) return 1;
    if (screenWidth >= 320) return totalBars > 10 ? 2 : 1;
    return totalBars > 8 ? 3 : 2;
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
        border: Border.all(color: scheme.outline.withValues(alpha: 0.3)),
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
