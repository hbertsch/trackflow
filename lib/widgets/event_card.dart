import 'package:flutter/material.dart';

import '../models/event_type.dart';
import 'accent_icon.dart';

class EventCard extends StatelessWidget {
  const EventCard({
    super.key,
    required this.event,
    this.content,
    this.trailing,
    this.onTap,
    this.margin = const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    this.padding = const EdgeInsets.fromLTRB(0, 20, 20, 20),
    this.crossAxisAlignment = CrossAxisAlignment.center,
  });

  final EventType event;
  final Widget? content;
  final Widget? trailing;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry margin;
  final EdgeInsetsGeometry padding;
  final CrossAxisAlignment crossAxisAlignment;

  @override
  Widget build(BuildContext context) {
    final cardColor = Theme.of(context).colorScheme.surface;
    final body = Stack(
      children: [
        Positioned.fill(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Row(
              children: [
                Container(
                  width: 112,
                  decoration: BoxDecoration(
                    color: event.color.withValues(alpha: 0.22),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(24),
                      bottomLeft: Radius.circular(24),
                    ),
                  ),
                ),
                const Expanded(child: SizedBox()),
              ],
            ),
          ),
        ),
        Padding(
          padding: padding,
          child: Row(
            crossAxisAlignment: crossAxisAlignment,
            children: [
              AccentIcon(
                iconName: event.iconName,
                color: event.color,
              ),
              const SizedBox(width: 20),
              if (content != null) ...[
                Expanded(child: content!),
                if (trailing != null) trailing!,
              ] else if (trailing != null) ...[
                const Spacer(),
                trailing!,
              ],
            ],
          ),
        ),
      ],
    );

    final shapedCard = Card(
      margin: margin,
      color: cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      clipBehavior: Clip.antiAlias,
      child: onTap != null
          ? InkWell(
              onTap: onTap,
              child: body,
            )
          : body,
    );

    return shapedCard;
  }
}
