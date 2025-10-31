import 'package:flutter/material.dart';

import '../models/event_log.dart';
import '../models/event_type.dart';
import 'yearly_dot_timeline.dart';

class EventSummaryContent extends StatelessWidget {
  const EventSummaryContent({
    super.key,
    required this.event,
    required this.logs,
    required this.trailing,
    this.extraBelowRow = const <Widget>[],
  });

  final EventType event;
  final List<EventLog> logs;
  final Widget trailing;
  final List<Widget> extraBelowRow;

  @override
  Widget build(BuildContext context) {
    return Column(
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
            trailing,
          ],
        ),
        ...extraBelowRow,
        const SizedBox(height: 16),
        YearlyDotTimeline(
          logs: logs,
          baseColor: event.color,
        ),
      ],
    );
  }
}
