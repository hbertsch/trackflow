import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/event_type.dart';
import '../state/event_controller.dart';
import '../utils/icon_utils.dart';
import '../utils/time_utils.dart';
import 'yearly_dot_timeline.dart';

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

    final cardColor = Theme.of(context).colorScheme.surface;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: cardColor,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () => _logEvent(context),
        child: Stack(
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
              padding: const EdgeInsets.fromLTRB(0, 20, 20, 20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _AccentIconBlock(event: event),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                event.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                            ),
                            const SizedBox(width: 24),
                            Column(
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
                          ],
                        ),
                        const SizedBox(height: 16),
                        YearlyDotTimeline(
                          logs: logs,
                          baseColor: event.color,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.insights_outlined),
                    tooltip: 'View details',
                    onPressed: onOpenDetails,
                  ),
                ],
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

class _AccentIconBlock extends StatelessWidget {
  const _AccentIconBlock({required this.event});

  final EventType event;

  @override
  Widget build(BuildContext context) {
    final color = event.color;
    return Container(
      width: 112,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
      child: Align(
        alignment: Alignment.center,
        child: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 2.5),
          ),
          alignment: Alignment.center,
          child: Icon(
            iconFromName(event.iconName),
            color: color,
            size: 30,
          ),
        ),
      ),
    );
  }
}
