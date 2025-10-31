import 'dart:math';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/event_log.dart';

const double _kMinDotSize = 6.0;
const double _kMaxDotSize = 12.0;
const double _kBaseSpacing = 4.0;

class YearlyDotTimeline extends StatelessWidget {
  const YearlyDotTimeline({
    super.key,
    required this.logs,
    required this.baseColor,
  });

  final List<EventLog> logs;
  final Color baseColor;

  @override
  Widget build(BuildContext context) {
    final today = _stripToDate(DateTime.now());
    final yearStart = DateTime(today.year, 1, 1);
    final nextYearStart = DateTime(today.year + 1, 1, 1);
    final totalDays = min(nextYearStart.difference(yearStart).inDays, 365);
    final yearEnd = yearStart.add(Duration(days: totalDays - 1));

    final counts = List<int>.filled(totalDays, 0);
    for (final log in logs) {
      final date = _stripToDate(log.timestamp.toLocal());
      if (date.isBefore(yearStart) || date.isAfter(yearEnd)) {
        continue;
      }
      final index = date.difference(yearStart).inDays;
      if (index >= 0 && index < counts.length) {
        counts[index] += 1;
      }
    }

    final maxCount = counts.fold<int>(0, max);
    const grey = Color(0xFF505050);

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        if (width <= 0 || width.isInfinite) {
          return const SizedBox.shrink();
        }

        final layout = _resolveLayout(width, totalDays);
        final totalHeight = layout.rows * layout.cellExtent +
            (layout.rows > 1 ? _kBaseSpacing * (layout.rows - 1) : 0);

        return SizedBox(
          width: width,
          height: totalHeight,
          child: GridView.builder(
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            itemCount: totalDays,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: layout.columns,
              crossAxisSpacing: _kBaseSpacing,
              mainAxisSpacing: _kBaseSpacing,
              childAspectRatio: 1,
            ),
            itemBuilder: (context, index) {
              final date = yearStart.add(Duration(days: index));
              final isFuture = date.isAfter(today);
              final count = counts[index];
              final intensity = maxCount == 0 ? 0.0 : count / maxCount;
              final fillBase = Color.lerp(grey, baseColor, intensity.clamp(0.0, 1.0)) ?? grey;
              final alpha = intensity == 0 ? 0.35 : (0.55 + (0.35 * intensity)).clamp(0.0, 1.0);
              final label = DateFormat('MMM d, yyyy').format(date);
              final tooltip =
                  count == 0 ? '$label\nNo logs' : '$label\n$count log${count == 1 ? '' : 's'}';

              return Tooltip(
                message: tooltip,
                preferBelow: false,
                child: Center(
                  child: Container(
                    width: layout.dotSize,
                    height: layout.dotSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isFuture ? Colors.transparent : fillBase.withValues(alpha: alpha),
                      border: isFuture
                          ? Border.all(color: grey.withValues(alpha: 0.55), width: 1.2)
                          : null,
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  DateTime _stripToDate(DateTime date) => DateTime(date.year, date.month, date.day);
}

class _DotLayout {
  const _DotLayout({
    required this.columns,
    required this.rows,
    required this.cellExtent,
    required this.dotSize,
  });

  final int columns;
  final int rows;
  final double cellExtent;
  final double dotSize;
}

_DotLayout _resolveLayout(double width, int totalDots) {
  const preferredMaxRows = 7;

  final maxColumnsByWidth = max(1, min(totalDots, (width / (_kMinDotSize + _kBaseSpacing)).floor()));
  int bestColumns = 1;
  double bestDot = _kMinDotSize;
  double bestCellExtent = _kMinDotSize;
  double bestScore = -double.infinity;

  for (int columns = 1; columns <= maxColumnsByWidth; columns++) {
    final cellExtent = _cellExtentFor(width, columns);
    if (cellExtent <= 0) break;
    final displayDot = min(cellExtent, _kMaxDotSize);

    final rows = (totalDots / columns).ceil();
    final rowPenalty = rows > preferredMaxRows ? (rows - preferredMaxRows) * 0.6 : 0.0;
    final sizePenalty = cellExtent < _kMinDotSize ? (_kMinDotSize - cellExtent) * 0.3 : 0.0;
    final score = displayDot - rowPenalty - sizePenalty;

    if (score > bestScore) {
      bestScore = score;
      bestColumns = columns;
      bestDot = displayDot.toDouble();
      bestCellExtent = cellExtent;
    }

    if (displayDot >= _kMaxDotSize && rows <= preferredMaxRows) {
      break;
    }
  }

  final rows = (totalDots / bestColumns).ceil();
  final dotSize = bestDot.clamp(0.0, _kMaxDotSize);

  return _DotLayout(
    columns: bestColumns,
    rows: rows,
    cellExtent: bestCellExtent,
    dotSize: dotSize,
  );
}

double _cellExtentFor(double width, int columns) {
  if (columns <= 0) {
    return 0;
  }
  return (width - _kBaseSpacing * (columns - 1)) / columns;
}
