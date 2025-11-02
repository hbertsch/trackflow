import 'package:csv/csv.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/dot_range.dart';
import '../models/event_log.dart';
import '../models/event_type.dart';
import '../state/event_controller.dart';
import '../utils/app_text_styles.dart';
import '../utils/time_utils.dart';
import '../widgets/due_status_chip.dart';
import '../widgets/history_list.dart';
import '../widgets/interval_chart.dart';
import '../widgets/event_card.dart';
import '../widgets/since_last_record_text.dart';
import '../widgets/yearly_dot_timeline.dart';
import '../widgets/user_picker_dialog.dart';

import '../utils/csv_saver.dart';
import 'event_form_screen.dart';

class EventDetailScreen extends StatefulWidget {
  const EventDetailScreen({super.key, required this.eventId});

  final String eventId;

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  final TextEditingController _noteController = TextEditingController();
  bool _exporting = false;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<EventController>(
      builder: (context, controller, _) {
        EventType? event;
        try {
          event = controller.events.firstWhere((element) => element.id == widget.eventId);
        } catch (_) {
          event = null;
        }
        if (event == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(
              child: Text('Event no longer exists.'),
            ),
          );
        }
        final logs = controller.logsForEvent(event.id);
        final elapsed = controller.elapsedSinceLast(event.id);
        final latestLog = controller.latestLogForEvent(event.id)?.timestamp;

        return Scaffold(
          appBar: AppBar(
            title: Text(event.name),
            actions: [
              IconButton(
                icon: const Icon(Icons.ios_share),
                tooltip: 'Export CSV',
                onPressed: _exporting ? null : () => _exportLogs(event!, logs),
              ),
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                tooltip: 'Edit',
                onPressed: () => _editEvent(event!),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: 'Delete',
                onPressed: () => _deleteEvent(event!),
              ),
            ],
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _StatusHeader(
                    event: event,
                    elapsed: elapsed,
                    latestLog: latestLog,
                    logs: logs,
                    dotRange: controller.dotRange,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Log note',
                    style: AppTextStyles.sectionHeader(context),
                  ),
                  const SizedBox(height: 12),
                  _NoteComposer(
                    controller: _noteController,
                    onSubmit: (note) => _logEvent(context, event!, note),
                    primaryColor: event.color,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Intervals',
                    style: AppTextStyles.sectionHeader(context),
                  ),
                  const SizedBox(height: 12),
                  IntervalChart(
                    intervals: _computeIntervals(logs),
                    barColor: event.color,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'History',
                    style: AppTextStyles.sectionHeader(context),
                  ),
                  const SizedBox(height: 12),
                  HistoryList(
                    logs: logs,
                    users: controller.users,
                    onDelete: (log) => context.read<EventController>().deleteLog(log.id),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  List<Duration> _computeIntervals(List<EventLog> logs) {
    if (logs.length < 2) {
      return const [];
    }
    final sorted = [...logs]..sort((a, b) => a.timestamp.compareTo(b.timestamp));
    final intervals = <Duration>[];
    for (var i = 1; i < sorted.length; i++) {
      intervals.add(sorted[i].timestamp.difference(sorted[i - 1].timestamp));
    }
    return intervals;
  }

  Future<void> _logEvent(BuildContext context, EventType event, String note) async {
    final controller = context.read<EventController>();
    final messenger = ScaffoldMessenger.of(context);
    final trimmed = note.trim();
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
    await controller.logEvent(event.id, note: trimmed, userId: userId);
    _noteController.clear();
    if (!mounted) return;
    messenger.showSnackBar(
      SnackBar(content: Text('Logged "${event.name}"')),
    );
  }

  Future<void> _editEvent(EventType event) async {
    final controller = context.read<EventController>();
    final messenger = ScaffoldMessenger.of(context);
    final updated = await Navigator.of(context).push<EventType?>(
      MaterialPageRoute(
        builder: (_) => EventFormScreen(
          initialEvent: event,
          onSubmit: (payload) async {
            final edited = event.copyWith(
              name: payload.name,
              iconName: payload.iconName,
              colorValue: payload.colorValue,
              targetIntervalMinutes: payload.targetInterval?.inMinutes,
            );
            await controller.updateEvent(edited);
            return edited;
          },
        ),
      ),
    );
    if (!mounted) return;
    if (updated != null) {
      messenger.showSnackBar(
        SnackBar(content: Text('Updated "${updated.name}"')),
      );
    }
  }

  Future<void> _deleteEvent(EventType event) async {
    final controller = context.read<EventController>();
    final navigator = Navigator.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete event'),
        content: Text('Delete "${event.name}" and its history? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    await controller.deleteEvent(event.id);
    if (!mounted) return;
    navigator.pop();
  }

  Future<void> _exportLogs(EventType event, List<EventLog> logs) async {
    final controller = context.read<EventController>();
    if (logs.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Log the event at least once to export history.')),
      );
      return;
    }
    setState(() => _exporting = true);
    try {
      final rows = [
        ['Event', 'Timestamp (ISO8601)', 'User', 'Note'],
        ...logs.map((log) => [
              event.name,
              log.timestamp.toIso8601String(),
              controller.userById(log.userId)?.name ?? '',
              log.note ?? '',
            ]),
      ];
      final csv = const ListToCsvConverter().convert(rows);
      await saveCsv(
        event.name,
        csv,
        shareTitle: '${event.name} history export',
        shareSubject: 'History export for ${event.name}',
      );
    } finally {
      if (mounted) {
        setState(() => _exporting = false);
      }
    }
  }
}

class _StatusHeader extends StatelessWidget {
  const _StatusHeader({
    required this.event,
    required this.elapsed,
    required this.latestLog,
    required this.logs,
    required this.dotRange,
  });

  final EventType event;
  final Duration? elapsed;
  final DateTime? latestLog;
  final List<EventLog> logs;
  final DotRangeOption dotRange;

  @override
  Widget build(BuildContext context) {
    final controller = Provider.of<EventController>(context, listen: false);
    final dueText = controller.dueStatusFor(event);
    return EventCard(
      event: event,
      margin: EdgeInsets.zero,
      title: Text(
        event.name,
        style: AppTextStyles.eventTitle(context),
      ),
      subtitle: _buildSubtitleWithDue(context, elapsed, dueText, event),
      body: [
        const SizedBox(height: 12),
        Text(
          formatLastTimestamp(latestLog),
          style: AppTextStyles.body(context),
        ),
        const SizedBox(height: 16),
        YearlyDotTimeline(
          logs: logs,
          baseColor: event.color,
          dotRange: dotRange,
        ),
      ],
    );
  }

  Widget _buildSubtitleWithDue(BuildContext context, Duration? elapsed, String? dueText, EventType event) {
    if (elapsed == null) {
      return Text(
        'Never tracked',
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
              text: formatElapsed(elapsed),
              style: timeStyle,
            ),
            TextSpan(
              text: '  ago',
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

class _NoteComposer extends StatefulWidget {
  const _NoteComposer({
    required this.controller,
    required this.onSubmit,
    required this.primaryColor,
  });

  final TextEditingController controller;
  final Future<void> Function(String note) onSubmit;
  final Color primaryColor;

  @override
  State<_NoteComposer> createState() => _NoteComposerState();
}

class _NoteComposerState extends State<_NoteComposer> {
  bool _isSubmitting = false;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: widget.controller,
            minLines: 1,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: 'Optional note (dose, context, etc.)',
              border: OutlineInputBorder(),
            ),
          ),
        ),
        const SizedBox(width: 12),
        FilledButton(
          onPressed: _isSubmitting
              ? null
              : () async {
                  final text = widget.controller.text.trim();
                  setState(() => _isSubmitting = true);
                  try {
                    await widget.onSubmit(text);
                  } finally {
                    if (mounted) {
                      setState(() => _isSubmitting = false);
                    }
                  }
                },
          style: FilledButton.styleFrom(
            backgroundColor: widget.primaryColor,
            minimumSize: const Size(80, 48),
          ),
          child: _isSubmitting
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    strokeWidth: 2.5,
                  ),
                )
              : const Icon(Icons.check, color: Colors.white),
        ),
      ],
    );
  }
}
