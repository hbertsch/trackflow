import 'dart:io';

import 'package:csv/csv.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models/event_log.dart';
import '../models/event_type.dart';
import '../state/event_controller.dart';
import '../utils/icon_utils.dart';
import '../utils/time_utils.dart';
import '../widgets/history_list.dart';
import '../widgets/interval_chart.dart';
import '../widgets/yearly_dot_timeline.dart';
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
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Log note',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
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
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 12),
                  IntervalChart(
                    intervals: _computeIntervals(logs),
                    barColor: event.color,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'History',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 12),
                  HistoryList(
                    logs: logs,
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
    await controller.logEvent(event.id, note: note.trim());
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
    if (logs.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Log the event at least once to export history.')),
      );
      return;
    }
    setState(() => _exporting = true);
    try {
      final rows = [
        ['Event', 'Timestamp (ISO8601)', 'Note'],
        ...logs.map((log) => [
              event.name,
              log.timestamp.toIso8601String(),
              log.note ?? '',
            ]),
      ];
      final csv = const ListToCsvConverter().convert(rows);
      final directory = await getTemporaryDirectory();
      final file = File('${directory.path}/${event.name.replaceAll(' ', '_').toLowerCase()}_history.csv');
      await file.writeAsString(csv);
      await Share.shareXFiles(
        [XFile(file.path)],
        text: '${event.name} history export',
        subject: 'History export for ${event.name}',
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
  });

  final EventType event;
  final Duration? elapsed;
  final DateTime? latestLog;
  final List<EventLog> logs;

  @override
  Widget build(BuildContext context) {
    final target = event.targetInterval;
    final dueText = _computeDueText(elapsed, target);
    final scheme = Theme.of(context).colorScheme;
    final surfaceColor = scheme.surface;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _EventBadge(color: event.color, iconName: event.iconName),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Elapsed',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  formatElapsed(elapsed),
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                if (target != null) ...[
                  const SizedBox(height: 12),
                  Chip(
                    label: Text(dueText),
                    backgroundColor: surfaceColor.withValues(alpha: 0.6),
                    side: BorderSide(color: event.color.withValues(alpha: 0.35)),
                  ),
                ],
                const SizedBox(height: 12),
                Text(
                  formatLastTimestamp(latestLog),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 12),
                YearlyDotTimeline(
                  logs: logs,
                  baseColor: event.color,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _computeDueText(Duration? elapsed, Duration? target) {
    if (target == null) {
      return 'No target interval';
    }
    if (elapsed == null) {
      return 'Not yet logged';
    }
    if (elapsed >= target) {
      final overdue = elapsed - target;
      return 'Overdue by ${formatElapsed(overdue)}';
    }
    final remaining = target - elapsed;
    return 'Due in ${formatElapsed(remaining)}';
  }
}

class _EventBadge extends StatelessWidget {
  const _EventBadge({required this.color, required this.iconName});

  final Color color;
  final String iconName;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 120, minWidth: 96),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(24),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
      child: Center(
        child: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 2.5),
          ),
          alignment: Alignment.center,
          child: Icon(
            iconFromName(iconName),
            color: color,
            size: 30,
          ),
        ),
      ),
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
