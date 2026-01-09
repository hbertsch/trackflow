import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/event_type.dart';
import '../models/event_log.dart';
import '../models/dot_range.dart';
import '../state/event_controller.dart';
import '../utils/app_localizations_extension.dart';
import '../utils/app_text_styles.dart';
import '../utils/time_utils.dart';
import '../utils/app_message.dart';
import 'due_status_chip.dart';
import 'event_card.dart';
import 'yearly_dot_timeline.dart';
import 'user_picker_dialog.dart';

// Data class for selective rebuilding
class _EventTileData {
  const _EventTileData({
    required this.elapsed,
    required this.logs,
    required this.dotRange,
    required this.dueText,
    required this.isOverdue,
  });

  final Duration? elapsed;
  final List<EventLog> logs;
  final DotRangeOption dotRange;
  final String? dueText;
  final bool isOverdue;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is _EventTileData &&
          runtimeType == other.runtimeType &&
          elapsed == other.elapsed &&
          dotRange == other.dotRange &&
          dueText == other.dueText &&
          isOverdue == other.isOverdue &&
          _listsEqual(logs, other.logs);

  @override
  int get hashCode =>
      elapsed.hashCode ^
      logs.length.hashCode ^
      dotRange.hashCode ^
      dueText.hashCode ^
      isOverdue.hashCode;

  bool _listsEqual(List<EventLog> a, List<EventLog> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i].id != b[i].id) return false;
    }
    return true;
  }
}

class EventTile extends StatefulWidget {
  const EventTile({
    super.key,
    required this.event,
    required this.onOpenDetails,
    this.trailing,
  });

  final EventType event;
  final VoidCallback onOpenDetails;
  final Widget? trailing;

  @override
  State<EventTile> createState() => _EventTileState();
}

class _EventTileState extends State<EventTile> {

  @override
  Widget build(BuildContext context) {
    // Use Selector to only rebuild when specific data changes
    return Selector<EventController, _EventTileData>(
      selector: (context, controller) => _EventTileData(
        elapsed: controller.elapsedSinceLast(widget.event.id),
        logs: controller.logsForEvent(widget.event.id),
        dotRange: controller.dotRange,
        dueText: controller.dueStatusFor(widget.event, context.l10n),
        isOverdue: controller.isEventOverdue(widget.event),
      ),
      shouldRebuild: (previous, next) => previous != next,
      builder: (context, data, child) => _buildEventCard(context, data),
    );
  }

  Widget _buildEventCard(BuildContext context, _EventTileData data) {
    final l10n = context.l10n;
    final trailing = widget.trailing ??
        IconButton(
          icon: const Icon(Icons.insights_outlined),
          tooltip: l10n.tooltipViewDetails,
          onPressed: widget.onOpenDetails,
        );

    return EventCard(
      event: widget.event,
      onTap: () => _logEvent(context),
      bodyPadding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      trailing: trailing,
      title: LayoutBuilder(
        builder: (context, constraints) {
          final isNarrow = constraints.maxWidth < 300;
          final titleStyle = isNarrow
              ? AppTextStyles.eventTitle(context).copyWith(
                  fontSize: (AppTextStyles.eventTitle(context).fontSize ?? 17.6) * 0.6,
                )
              : AppTextStyles.eventTitle(context);
          
          return Text(
            widget.event.name,
            style: titleStyle,
            maxLines: isNarrow ? 2 : 1,
            overflow: TextOverflow.ellipsis,
          );
        },
      ),
      subtitle: _buildSubtitleWithDue(
        context,
        data.elapsed,
        data.dueText,
        widget.event,
        data.isOverdue,
      ),
      body: [
        YearlyDotTimeline(
          logs: data.logs,
          baseColor: widget.event.color,
          dotRange: data.dotRange,
        ),
      ],
    );
  }

  Future<void> _logEvent(BuildContext context) async {
    final controller = context.read<EventController>();
    final l10n = context.l10n;
    final users = controller.users;
    String? userId;
    if (controller.hasMultipleUsers) {
      userId = await showUserPickerDialog(
        context: context,
        users: users,
        title: l10n.userPickerTitle,
      );
      if (userId == null) {
        return;
      }
    } else if (users.length == 1) {
      userId = users.first.id;
    }

    await controller.logEvent(widget.event.id, userId: userId);
    if (!context.mounted) return;
    AppMessage.show(
      context,
      message: l10n.snackbarEventLogged(widget.event.name),
    );
  }

  Widget _buildSubtitleWithDue(
    BuildContext context,
    Duration? elapsed,
    String? dueText,
    EventType event,
    bool isOverdue,
  ) {
    final l10n = context.l10n;
    if (elapsed == null) {
      return Text(
        l10n.statusNeverTracked,
        style: AppTextStyles.elapsedTime(context),
      );
    }

    // Check if we need compact layout by measuring available width
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth;
        final isNarrow = availableWidth < 300; // Threshold for narrow screens
        
        final timeStyle = isNarrow 
            ? AppTextStyles.elapsedTime(context).copyWith(
                fontSize: (AppTextStyles.elapsedTime(context).fontSize ?? 19.2) * 0.6,
              )
            : AppTextStyles.elapsedTime(context);
        
        final labelStyle = isNarrow
            ? AppTextStyles.label(context).copyWith(
                fontSize: (AppTextStyles.label(context).fontSize ?? 16) * 0.6,
              )
            : AppTextStyles.label(context);
        
        final defaultStyle = DefaultTextStyle.of(context).style;
        final resolvedLabelStyle = labelStyle.copyWith(
          color: (labelStyle.color ?? timeStyle.color ?? defaultStyle.color)?.withValues(alpha: 0.8),
        );

        final timeWidget = Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: formatElapsed(elapsed, l10n),
                style: timeStyle,
              ),
              TextSpan(
                text: '  ${l10n.timeAgoSuffix}',
                style: resolvedLabelStyle,
              ),
            ],
          ),
        );

        // For narrow screens, stack vertically
        if (isNarrow && dueText != null && dueText.isNotEmpty) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              timeWidget,
              const SizedBox(height: 4),
              Transform.scale(
                scale: 0.8, // Slightly larger for better readability
                alignment: Alignment.centerLeft,
                child: DueStatusChip(
                  text: dueText,
                  eventColor: event.color,
                  attention: isOverdue,
                ),
              ),
            ],
          );
        }

        // For wider screens, use horizontal layout
        final widgets = <Widget>[
          Expanded(
            flex: 2,
            child: timeWidget,
          ),
        ];
        
        if (dueText != null && dueText.isNotEmpty) {
          widgets.addAll([
            const SizedBox(width: 12),
            Expanded(
              flex: 1, // Give the due status chip more relative space
              child: Transform.scale(
                scale: 0.95, // Less aggressive scaling to preserve readability
                child: DueStatusChip(
                  text: dueText,
                  eventColor: event.color,
                  attention: isOverdue,
                ),
              ),
            ),
          ]);
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: widgets,
        );
      },
    );
  }
}
