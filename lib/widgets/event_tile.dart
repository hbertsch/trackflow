import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/event_type.dart';
import '../state/event_controller.dart';
import '../utils/time_utils.dart';
import 'event_card.dart';
import 'event_summary_content.dart';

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

    return EventCard(
      event: event,
      onTap: () => _logEvent(context),
      trailing: IconButton(
        icon: const Icon(Icons.insights_outlined),
        tooltip: 'View details',
        onPressed: onOpenDetails,
      ),
      content: EventSummaryContent(
        event: event,
        logs: logs,
        trailing: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              'Time since last record',
              style: Theme.of(context).textTheme.labelSmall,
            ),
            const SizedBox(height: 4),
            Text(
              formatElapsed(elapsed),
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _logEvent(BuildContext context) async {
    final controller = context.read<EventController>();
    final messenger = ScaffoldMessenger.of(context);
    await controller.logEvent(event.id);
    messenger.showSnackBar(
      SnackBar(
        content: Text('Logged "${event.name}"'),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
