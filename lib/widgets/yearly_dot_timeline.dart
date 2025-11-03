import 'dart:math';

import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/dot_range.dart';
import '../models/event_log.dart';
import '../utils/app_localizations_extension.dart';

const double _kMinDotSize = 12.0;
const double _kMaxDotSize = 12.0;
const double _kBaseSpacing = 4.0;

class YearlyDotTimeline extends StatelessWidget {
  const YearlyDotTimeline({
    super.key,
    required this.logs,
    required this.baseColor,
    required this.dotRange,
  });

  final List<EventLog> logs;
  final Color baseColor;
  final DotRangeOption dotRange;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final today = _stripToDate(DateTime.now());
    final span = _TimelineSpan.resolve(today, dotRange);
    final totalDays = span.totalDays;
    if (totalDays <= 0) {
      return const SizedBox.shrink();
    }
    final start = span.start;
    final end = start.add(Duration(days: totalDays - 1));

    final counts = List<int>.filled(totalDays, 0);
    for (final log in logs) {
      final date = _stripToDate(log.timestamp.toLocal());
      if (date.isBefore(start) || date.isAfter(end)) {
        continue;
      }
      final index = date.difference(start).inDays;
      if (index >= 0 && index < counts.length) {
        counts[index] += 1;
      }
    }

    final maxCount = counts.fold<int>(0, max);
    const grey = Color(0xFF505050);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: _kBaseSpacing),
      child: LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        if (width <= 0 || width.isInfinite) {
          return const SizedBox.shrink();
        }

        final layout = _resolveLayout(width, totalDays);
        final isSingleRow = layout.rows == 1;
        final double tileHeight =
            isSingleRow ? layout.dotSize + 2.0 : layout.cellExtent;
        final childAspectRatio =
            tileHeight <= 0 ? 1.0 : layout.cellExtent / tileHeight;
        final mainAxisSpacing = isSingleRow ? 0.0 : _kBaseSpacing;
        final totalHeight = isSingleRow
            ? tileHeight
            : layout.rows * layout.cellExtent +
                (layout.rows > 1 ? _kBaseSpacing * (layout.rows - 1) : 0);

        final theme = Theme.of(context);
        final dateFormatter = DateFormat.yMMMd(l10n.localeName);
        final labelStyle = theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.8),
            ) ??
            TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.8),
            );

        final labelPainter = TextPainter(
          text: TextSpan(text: dotRange.localizedShortLabel(l10n), style: labelStyle),
          textDirection: ui.TextDirection.ltr,
        )..layout();

        const labelGap = _kBaseSpacing * 3;
        final gridLeftInset = min(width * 0.4, labelPainter.width + labelGap);
        final labelHeight = labelPainter.height;

        return SizedBox(
          width: width,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: labelHeight,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    dotRange.localizedShortLabel(l10n),
                    style: labelStyle,
                  ),
                ),
              ),
              const SizedBox(height: _kBaseSpacing),
              SizedBox(
                height: totalHeight,
                child: Padding(
                  padding: EdgeInsets.only(left: gridLeftInset),
                  child: GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    padding: EdgeInsets.zero,
                    itemCount: totalDays,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: layout.columns,
                      crossAxisSpacing: _kBaseSpacing,
                      mainAxisSpacing: mainAxisSpacing,
                      childAspectRatio: childAspectRatio,
                    ),
                    itemBuilder: (context, index) {
                      final date = start.add(Duration(days: index));
                      final isFuture = date.isAfter(today);
                      final count = counts[index];
                      final intensity = maxCount == 0 ? 0.0 : count / maxCount;
                      final fillBase = Color.lerp(grey, baseColor, intensity.clamp(0.0, 1.0)) ?? grey;
                      final alpha = intensity == 0 ? 0.35 : (0.55 + (0.35 * intensity)).clamp(0.0, 1.0);
                      final label = dateFormatter.format(date);
                      final tooltip = count == 0
                          ? l10n.timelineTooltipNoLogs(label)
                          : l10n.timelineTooltipLogs(label, count);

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
                ),
              ),
            ],
          ),
        );
      },
    ),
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

class _TimelineSpan {
  const _TimelineSpan({
    required this.start,
    required this.totalDays,
  });

  final DateTime start;
  final int totalDays;

  static _TimelineSpan resolve(DateTime today, DotRangeOption range) {
    switch (range) {
      case DotRangeOption.week:
        final start = today.subtract(Duration(days: today.weekday - 1));
        return _TimelineSpan(start: start, totalDays: 7);
      case DotRangeOption.month:
        final start = DateTime(today.year, today.month, 1);
        final nextMonth = today.month == 12
            ? DateTime(today.year + 1, 1, 1)
            : DateTime(today.year, today.month + 1, 1);
        final days = max(1, nextMonth.difference(start).inDays);
        return _TimelineSpan(start: start, totalDays: days);
      case DotRangeOption.year:
        final start = DateTime(today.year, 1, 1);
        final nextYear = DateTime(today.year + 1, 1, 1);
        final days = max(1, nextYear.difference(start).inDays);
        return _TimelineSpan(start: start, totalDays: days);
    }
  }
}

_DotLayout _resolveLayout(double width, int totalDots) {
  if (totalDots <= 0) {
    return const _DotLayout(columns: 1, rows: 1, cellExtent: _kMinDotSize, dotSize: _kMinDotSize);
  }

  final maxColumnsByWidth = max(1, (width / (_kMinDotSize + _kBaseSpacing)).floor());
  int columns = min(totalDots, maxColumnsByWidth);
  double cellExtent = _cellExtentFor(width, columns);

  while (columns > 1 && cellExtent < _kMinDotSize) {
    columns -= 1;
    cellExtent = _cellExtentFor(width, columns);
  }

  final rows = (totalDots / columns).ceil();
  final dotSize = min(cellExtent, _kMaxDotSize);

  return _DotLayout(
    columns: columns,
    rows: rows,
    cellExtent: cellExtent,
    dotSize: dotSize,
  );
}

double _cellExtentFor(double width, int columns) {
  if (columns <= 0) {
    return _kMinDotSize;
  }
  return (width - _kBaseSpacing * (columns - 1)) / columns;
}
