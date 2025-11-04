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

    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = constraints.maxWidth;
        final isNarrow = screenWidth < 350; // Threshold for narrow screens
        
        // Adaptive data sampling for narrow screens
        final reversedIntervals = intervals.reversed.toList();
        final adaptiveIntervals = _getAdaptiveIntervals(reversedIntervals, screenWidth);
        
        final maxHours = adaptiveIntervals.map((d) => d.inMinutes / 60).fold<double>(
              1,
              (previousValue, element) => element > previousValue ? element : previousValue,
            );

        // Adaptive bar width and spacing
        final barWidth = isNarrow ? 8.0 : 16.0;
        final showEveryNthLabel = _getSkipInterval(adaptiveIntervals.length, screenWidth);
        
        return SizedBox(
          height: isNarrow ? 200 : 220,
          child: BarChart(
            BarChartData(
              barTouchData: BarTouchData(
                enabled: true,
                touchTooltipData: BarTouchTooltipData(
                  getTooltipColor: (_) => Colors.black87,
                  getTooltipItem: (group, groupIndex, rod, rodIndex) {
                    final hours = rod.toY;
                    final duration = Duration(minutes: (hours * 60).round());
                    return BarTooltipItem(
                      _formatDuration(duration), 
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
                    interval: showEveryNthLabel.toDouble(),
                    getTitlesWidget: (value, meta) {
                      final index = value.toInt();
                      if (index % showEveryNthLabel != 0) {
                        return const SizedBox.shrink();
                      }
                      return Padding(
                        padding: EdgeInsets.only(top: isNarrow ? 6 : 8),
                        child: Text(
                          '#${adaptiveIntervals.length - index}',
                          style: AppTextStyles.bodySmall(context).copyWith(
                            fontSize: isNarrow ? 10 : null,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: isNarrow ? 35 : 40,
                    interval: _getYAxisInterval(maxHours, isNarrow),
                    getTitlesWidget: (value, meta) {
                      if (value == 0) {
                        return Text(
                          '0h',
                          style: TextStyle(
                            fontSize: isNarrow ? 10 : 12,
                          ),
                        );
                      }
                      return Text(
                        '${value.round()}h',
                        style: TextStyle(
                          fontSize: isNarrow ? 10 : 12,
                        ),
                      );
                    },
                  ),
                ),
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              ),
              borderData: FlBorderData(show: false),
              gridData: FlGridData(
                show: true, 
                horizontalInterval: _getYAxisInterval(maxHours, isNarrow),
              ),
              barGroups: adaptiveIntervals.asMap().entries.map((entry) {
                final index = entry.key;
                final hours = entry.value.inMinutes / 60;
                return BarChartGroupData(
                  x: index,
                  barRods: [
                    BarChartRodData(
                      toY: hours,
                      color: barColor,
                      borderRadius: BorderRadius.circular(isNarrow ? 3 : 6),
                      width: barWidth,
                    ),
                  ],
                );
              }).toList(),
              maxY: (maxHours * 1.2).clamp(2, double.infinity),
            ),
          ),
        );
      },
    );
  }

  /// Sample data adaptively based on screen width
  List<Duration> _getAdaptiveIntervals(List<Duration> intervals, double screenWidth) {
    if (screenWidth >= 350) {
      return intervals; // Show all data on wider screens
    }
    
    // For narrow screens, sample data to avoid overcrowding
    final maxBars = (screenWidth / 25).floor().clamp(8, intervals.length);
    
    if (intervals.length <= maxBars) {
      return intervals;
    }
    
    // Take every nth item to fit within maxBars
    final step = (intervals.length / maxBars).ceil();
    final sampled = <Duration>[];
    
    for (int i = 0; i < intervals.length; i += step) {
      sampled.add(intervals[i]);
    }
    
    return sampled;
  }

  /// Calculate label skip interval to prevent overlap
  int _getSkipInterval(int dataLength, double screenWidth) {
    if (screenWidth >= 350) {
      return dataLength > 20 ? 2 : 1; // Skip every 2nd label for lots of data
    }
    
    // For narrow screens, skip more labels
    if (dataLength > 15) return 3;
    if (dataLength > 10) return 2;
    return 1;
  }

  /// Calculate Y-axis interval to prevent label overlap
  double _getYAxisInterval(double maxHours, bool isNarrow) {
    if (isNarrow) {
      // Fewer Y-axis labels on narrow screens
      return (maxHours / 3).clamp(2, double.infinity);
    } else {
      return (maxHours / 4).clamp(1, double.infinity);
    }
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
