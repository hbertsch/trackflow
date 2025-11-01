import 'package:flutter/material.dart';

import '../models/event_type.dart';
import '../utils/icon_utils.dart';

class EventCard extends StatelessWidget {
  const EventCard({
    super.key,
    required this.event,
    required this.title,
    required this.subtitle,
    required this.body,
    this.trailing,
    this.onTap,
    this.margin = const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    this.topPadding = const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
    this.bodyPadding = const EdgeInsets.fromLTRB(20, 20, 20, 24),
  });

  final EventType event;
  final Widget title;
  final Widget subtitle;
  final List<Widget> body;
  final Widget? trailing;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry margin;
  final EdgeInsetsGeometry topPadding;
  final EdgeInsetsGeometry bodyPadding;

  @override
  Widget build(BuildContext context) {
    final accent = event.color;
    final onAccent = _foregroundOn(accent);

    const double badgeExtent = 48.0;
    const double horizontalGap = 16.0;

    final topSection = Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: accent,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      padding: topPadding,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: badgeExtent),
            child: Padding(
              padding: EdgeInsets.only(
                left: badgeExtent + horizontalGap,
                right: trailing != null ? badgeExtent + horizontalGap : 0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  DefaultTextStyle.merge(
                    style: TextStyle(color: onAccent),
                    child: title,
                  ),
                  const SizedBox(height: 6),
                  DefaultTextStyle.merge(
                    style: TextStyle(color: onAccent.withValues(alpha: 0.85)),
                    child: subtitle,
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            child: _IconBadge(
              color: onAccent,
              background: onAccent.withValues(alpha: 0.12),
              borderColor: onAccent.withValues(alpha: 0.6),
              icon: iconFromName(event.iconName),
            ),
          ),
          if (trailing != null)
            Positioned.fill(
              child: Align(
                alignment: Alignment.centerRight,
                child: IconTheme(
                  data: IconThemeData(color: onAccent),
                  child: trailing!,
                ),
              ),
            ),
        ],
      ),
    );

    final bodySection = Container(
      width: double.infinity,
      padding: bodyPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: body,
      ),
    );

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        topSection,
        bodySection,
      ],
    );

    return Card(
      margin: margin,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      clipBehavior: Clip.antiAlias,
      child: onTap != null
          ? InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(24),
              child: content,
            )
          : content,
    );
  }

  Color _foregroundOn(Color color) {
    return color.computeLuminance() > 0.45 ? Colors.black.withValues(alpha: 0.85) : Colors.white;
  }
}

class _IconBadge extends StatelessWidget {
  const _IconBadge({
    required this.color,
    required this.background,
    required this.borderColor,
    required this.icon,
  });

  final Color color;
  final Color background;
  final Color borderColor;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: background,
        shape: BoxShape.circle,
        border: Border.all(color: borderColor, width: 1.8),
      ),
      alignment: Alignment.center,
      child: Icon(icon, size: 24, color: color),
    );
  }
}
