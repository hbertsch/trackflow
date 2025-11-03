import 'package:flutter/material.dart';

class DueStatusChip extends StatefulWidget {
  const DueStatusChip({
    super.key,
    required this.text,
    required this.eventColor,
    required this.attention,
  });

  final String text;
  final Color eventColor;
  final bool attention;

  @override
  State<DueStatusChip> createState() => _DueStatusChipState();
}

class _DueStatusChipState extends State<DueStatusChip>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    if (widget.attention) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(DueStatusChip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.attention && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    } else if (!widget.attention && _controller.isAnimating) {
      _controller.stop();
      _controller.value = 0.0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final baseBackground = scheme.surface.withValues(alpha: 0.6);
    const highlightBackground = Colors.white;
    final baseTextColor = scheme.onSurfaceVariant;
    const highlightTextColor = Colors.black;
    final borderColor = widget.eventColor.withValues(alpha: 0.35);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = widget.attention ? _controller.value : 0.0;
        final background = Color.lerp(baseBackground, highlightBackground, t)!;
        final textColor = Color.lerp(baseTextColor, highlightTextColor, t)!;
        return Chip(
          label: Text(
            widget.text,
            style: TextStyle(color: textColor),
          ),
          backgroundColor: background,
          side: BorderSide(color: Color.lerp(borderColor, Colors.transparent, t) ?? borderColor),
        );
      },
    );
  }
}
