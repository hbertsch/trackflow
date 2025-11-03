import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/event_type.dart';
import '../state/event_controller.dart';
import '../utils/app_localizations_extension.dart';
import '../utils/app_text_styles.dart';
import '../utils/time_utils.dart';
import '../utils/app_message.dart';
import 'due_status_chip.dart';
import 'event_card.dart';
import 'yearly_dot_timeline.dart';
import 'user_picker_dialog.dart';

class EventTile extends StatefulWidget {
  const EventTile({
    super.key,
    required this.event,
    required this.onOpenDetails,
  });

  final EventType event;
  final VoidCallback onOpenDetails;

  @override
  State<EventTile> createState() => _EventTileState();
}

class _EventTileState extends State<EventTile> {

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<EventController>();
    final l10n = context.l10n;
    final elapsed = controller.elapsedSinceLast(widget.event.id);
    final logs = controller.logsForEvent(widget.event.id);
    final dotRange = controller.dotRange;
    final dueText = controller.dueStatusFor(widget.event, l10n);
    final isOverdue = controller.isEventOverdue(widget.event);

    return EventCard(
      event: widget.event,
      onTap: () => _logEvent(context),
      bodyPadding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      trailing: IconButton(
        icon: const Icon(Icons.insights_outlined),
        tooltip: l10n.tooltipViewDetails,
        onPressed: widget.onOpenDetails,
      ),
      title: Text(
        widget.event.name,
        style: AppTextStyles.eventTitle(context),
      ),
      subtitle: _buildSubtitleWithDue(
        context,
        elapsed,
        dueText,
        widget.event,
        isOverdue,
      ),
      body: [
        YearlyDotTimeline(
          logs: logs,
          baseColor: widget.event.color,
          dotRange: dotRange,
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

    final timeStyle = AppTextStyles.elapsedTime(context);
    final labelStyle = AppTextStyles.label(context);
    final defaultStyle = DefaultTextStyle.of(context).style;

    final resolvedLabelStyle = labelStyle.copyWith(
      color: (labelStyle.color ?? timeStyle.color ?? defaultStyle.color)?.withValues(alpha: 0.8),
    );

    final widgets = <Widget>[
      Text.rich(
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
      ),
    ];

    if (dueText != null && dueText.isNotEmpty) {
      widgets.addAll([
        const SizedBox(width: 8),
        Transform.scale(
          scale: 0.85,
          child: DueStatusChip(
            text: dueText,
            eventColor: event.color,
            attention: isOverdue,
          ),
        ),
      ]);
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: widgets,
    );
  }
}
