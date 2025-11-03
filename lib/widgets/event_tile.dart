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

class EventTile extends StatelessWidget {
  const EventTile({
    super.key,
    required this.event,
    required this.onOpenDetails,
  });

  final EventType event;
  final VoidCallback onOpenDetails;

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<EventController>();
    final l10n = context.l10n;
    final elapsed = controller.elapsedSinceLast(event.id);
    final logs = controller.logsForEvent(event.id);
    final dotRange = controller.dotRange;
    final dueText = controller.dueStatusFor(event, l10n);

    return EventCard(
      event: event,
      onTap: () => _logEvent(context),
      bodyPadding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      trailing: IconButton(
        icon: const Icon(Icons.insights_outlined),
        tooltip: l10n.tooltipViewDetails,
        onPressed: onOpenDetails,
      ),
      title: Text(
        event.name,
        style: AppTextStyles.eventTitle(context),
      ),
      subtitle: _buildSubtitleWithDue(context, elapsed, dueText, event),
      body: [
        YearlyDotTimeline(
          logs: logs,
          baseColor: event.color,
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

    await controller.logEvent(event.id, userId: userId);
    if (!context.mounted) return;
    AppMessage.show(
      context,
      message: l10n.snackbarEventLogged(event.name),
    );
  }

  Widget _buildSubtitleWithDue(BuildContext context, Duration? elapsed, String? dueText, EventType event) {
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

    // Add due status chip inline if available
    if (dueText != null && dueText.isNotEmpty) {
      widgets.addAll([
        const SizedBox(width: 8),
        Transform.scale(
          scale: 0.85,
          child: DueStatusChip(
            text: dueText,
            eventColor: event.color,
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
