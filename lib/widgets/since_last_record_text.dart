import 'package:flutter/material.dart';

import '../utils/app_localizations_extension.dart';
import '../utils/time_utils.dart';

class SinceLastRecordText extends StatelessWidget {
  const SinceLastRecordText({
    super.key,
    required this.elapsed,
    this.timeStyle,
    this.labelStyle,
    this.label,
    this.neverLoggedLabel,
  });

  final Duration? elapsed;
  final TextStyle? timeStyle;
  final TextStyle? labelStyle;
  final String? label;
  final String? neverLoggedLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final defaultStyle = DefaultTextStyle.of(context).style;
    final effectiveTimeStyle = timeStyle ?? defaultStyle.copyWith(fontWeight: FontWeight.bold);
    final effectiveLabel = label ?? l10n.timeAgoSuffix;
    final effectiveNeverLogged = neverLoggedLabel ?? l10n.statusNeverTracked;

    if (elapsed == null) {
      return Text(
        effectiveNeverLogged,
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
          TextSpan(text: formatElapsed(elapsed, l10n)),
          const TextSpan(text: '  '),
          TextSpan(
            text: effectiveLabel,
            style: resolvedLabelStyle,
          ),
        ],
      ),
    );
  }
}
