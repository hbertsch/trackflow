import 'package:flutter/material.dart';
import 'package:auto_size_text/auto_size_text.dart';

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
    // Make background darker for better contrast
    final baseBackground = scheme.surface.withValues(alpha: 0.9);
    const highlightBackground = Colors.white;
    final baseTextColor = scheme.onSurface; // Use higher contrast text color
    const highlightTextColor = Colors.black;
    final borderColor = widget.eventColor.withValues(alpha: 0.35);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = widget.attention ? _controller.value : 0.0;
        final background = Color.lerp(baseBackground, highlightBackground, t)!;
        final textColor = Color.lerp(baseTextColor, highlightTextColor, t)!;
        
        // Use a custom container for better control over sizing
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          constraints: const BoxConstraints(
            minWidth: 80, // Increased minimum width by ~30%
            maxWidth: 180, // Increased maximum width by ~30%
          ),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(4), // Much smaller radius for rectangular look
            border: Border.all(
              color: Color.lerp(borderColor, Colors.transparent, t) ?? borderColor,
              width: 1,
            ),
          ),
          child: AutoSizeText(
            widget.text,
            style: TextStyle(
              color: textColor,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1,
            minFontSize: 10,
            maxFontSize: 13,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
          ),
        );
      },
    );
  }
}
