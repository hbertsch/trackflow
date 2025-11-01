import 'package:flutter/material.dart';

import '../utils/time_utils.dart';

class SinceLastRecordText extends StatelessWidget {
  const SinceLastRecordText({
    super.key,
    required this.elapsed,
    this.timeStyle,
    this.labelStyle,
    this.label = 'Since last record',
    this.neverLoggedLabel = 'Never logged',
  });

  final Duration? elapsed;
  final TextStyle? timeStyle;
  final TextStyle? labelStyle;
  final String label;
  final String neverLoggedLabel;

  @override
  Widget build(BuildContext context) {
    final defaultStyle = DefaultTextStyle.of(context).style;
    final effectiveTimeStyle = timeStyle ?? defaultStyle.copyWith(fontWeight: FontWeight.bold);

    if (elapsed == null) {
      return Text(
        neverLoggedLabel,
        style: labelStyle ?? effectiveTimeStyle,
      );
    }

    TextStyle resolvedLabelStyle;
    if (labelStyle != null) {
      resolvedLabelStyle = labelStyle!;
    } else {
      resolvedLabelStyle = effectiveTimeStyle.copyWith(fontWeight: FontWeight.w600);
      final candidateColor = resolvedLabelStyle.color ?? effectiveTimeStyle.color ?? defaultStyle.color;
      if (candidateColor != null) {
        resolvedLabelStyle = resolvedLabelStyle.copyWith(
          color: candidateColor.withValues(alpha: 0.8),
        );
      }
    }

    return Text.rich(
      TextSpan(
        style: effectiveTimeStyle,
        children: [
          TextSpan(text: formatElapsed(elapsed)),
          const TextSpan(text: '  '),
          TextSpan(
            text: label,
            style: resolvedLabelStyle,
          ),
        ],
      ),
    );
  }
}
