import 'package:flutter/material.dart';

class DueStatusChip extends StatelessWidget {
  const DueStatusChip({
    super.key,
    required this.text,
    required this.eventColor,
  });

  final String text;
  final Color eventColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Chip(
      label: Text(text),
      backgroundColor: scheme.surface.withValues(alpha: 0.6),
      side: BorderSide(color: eventColor.withValues(alpha: 0.35)),
    );
  }
}