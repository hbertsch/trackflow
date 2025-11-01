import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/event_type.dart';
import '../state/event_controller.dart';
import 'event_card.dart';
import 'since_last_record_text.dart';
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
    final elapsed = controller.elapsedSinceLast(event.id);
    final logs = controller.logsForEvent(event.id);
    final dotRange = controller.dotRange;

    return EventCard(
      event: event,
      onTap: () => _logEvent(context),
      bodyPadding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      trailing: IconButton(
        icon: const Icon(Icons.insights_outlined),
        tooltip: 'View details',
        onPressed: onOpenDetails,
      ),
      title: Text(
        event.name,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
      ),
      subtitle: SinceLastRecordText(
        elapsed: elapsed,
        timeStyle: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
        labelStyle: Theme.of(context).textTheme.titleMedium,
      ),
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
    final messenger = ScaffoldMessenger.of(context);
    final users = controller.users;
    String? userId;
    if (controller.hasMultipleUsers) {
      userId = await showUserPickerDialog(
        context: context,
        users: users,
        title: 'Who is logging?',
      );
      if (userId == null) {
        return;
      }
    } else if (users.length == 1) {
      userId = users.first.id;
    }

    await controller.logEvent(event.id, userId: userId);
    messenger.showSnackBar(
      SnackBar(
        content: Text('Logged "${event.name}"'),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
