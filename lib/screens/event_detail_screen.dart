import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/dot_range.dart';
import '../models/event_log.dart';
import '../models/event_type.dart';
import '../state/event_controller.dart';
import '../utils/app_localizations_extension.dart';
import '../utils/app_message.dart';
import '../utils/app_text_styles.dart';
import '../utils/time_utils.dart';
import '../widgets/due_status_chip.dart';
import '../widgets/history_list.dart';
import '../widgets/interval_chart.dart';
import '../widgets/event_card.dart';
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
        final l10n = context.l10n;
        EventType? event;
        try {
          event = controller.events.firstWhere((element) => element.id == widget.eventId);
        } catch (_) {
          event = null;
        }
        if (event == null) {
          return Scaffold(
            appBar: AppBar(),
            body: Center(
              child: Text(l10n.eventMissingMessage),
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
                tooltip: l10n.tooltipExport,
                onPressed: _exporting ? null : () => _exportLogs(event!, logs),
              ),
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                tooltip: l10n.tooltipEdit,
                onPressed: () => _editEvent(event!),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: l10n.tooltipDelete,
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
                    l10n.logNoteSectionTitle,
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
                    l10n.intervalsSectionTitle,
                    style: AppTextStyles.sectionHeader(context),
                  ),
                  const SizedBox(height: 12),
                  IntervalChart(
                    intervals: _computeIntervals(logs),
                    barColor: event.color,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    l10n.historySectionTitle,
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
    final l10n = context.l10n;
    final trimmed = note.trim();
    final users = controller.users;
    String? userId;
    if (controller.hasMultipleUsers) {
      userId = await showUserPickerDialog(
        context: context,
        users: users,
      );
      if (userId == null) {
        return;
      }
    } else if (users.length == 1) {
      userId = users.first.id;
    }
    await controller.logEvent(event.id, note: trimmed, userId: userId);
    _noteController.clear();
    if (!context.mounted) return;
    AppMessage.show(
      context,
      message: l10n.snackbarEventLogged(event.name),
    );
  }

  Future<void> _editEvent(EventType event) async {
    final controller = context.read<EventController>();
    final overlayContext = context;
    final updated = await Navigator.of(overlayContext).push<EventType?>(
      MaterialPageRoute(
        builder: (_) => EventFormScreen(
          initialEvent: event,
          onSubmit: (payload) async {
            final edited = event.copyWith(
              name: payload.name,
              iconName: payload.iconName,
              colorValue: payload.colorValue,
              targetIntervalMinutes: payload.targetInterval?.inMinutes,
              clearTargetInterval: payload.targetInterval == null,
            );
            await controller.updateEvent(edited);
            return edited;
          },
        ),
      ),
    );
    if (!overlayContext.mounted) return;
    if (updated != null) {
      final l10n = overlayContext.l10n;
      AppMessage.show(
        overlayContext,
        message: l10n.snackbarEventUpdated(updated.name),
      );
    }
  }

  Future<void> _deleteEvent(EventType event) async {
    final controller = context.read<EventController>();
    final navigator = Navigator.of(context);
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
      title: Text(l10n.dialogDeleteEventTitle),
      content: Text(l10n.dialogDeleteEventMessage(event.name)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(l10n.commonDelete),
        ),
      ],
    ),
  );
    if (!context.mounted || confirmed != true) return;
    await controller.deleteEvent(event.id);
    if (!context.mounted) return;
    navigator.pop();
  }

  Future<void> _exportLogs(EventType event, List<EventLog> logs) async {
    final controller = context.read<EventController>();
    if (logs.isEmpty) {
      AppMessage.show(
        context,
        message: context.l10n.errorExportNoLogs,
        isError: true,
      );
      return;
    }
    setState(() => _exporting = true);
    try {
      final csv = controller.buildCsvFor(event, logs);
      await saveCsv(
        event.name,
        csv,
        shareTitle: context.l10n.shareHistoryTitle(event.name),
        shareSubject: context.l10n.shareHistorySubject(event.name),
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
    final l10n = context.l10n;
    final controller = Provider.of<EventController>(context, listen: false);
    final dueText = controller.dueStatusFor(event, l10n);
    final isOverdue = controller.isEventOverdue(event);
    return EventCard(
      event: event,
      margin: EdgeInsets.zero,
      title: LayoutBuilder(
        builder: (context, constraints) {
          final isNarrow = constraints.maxWidth < 300;
          final titleStyle = isNarrow
              ? AppTextStyles.eventTitle(context).copyWith(
                  fontSize: (AppTextStyles.eventTitle(context).fontSize ?? 17.6) * 0.6,
                )
              : AppTextStyles.eventTitle(context);
          
          return Text(
            event.name,
            style: titleStyle,
            maxLines: isNarrow ? 2 : 1,
            overflow: TextOverflow.ellipsis,
          );
        },
      ),
      subtitle: _buildSubtitleWithDue(context, elapsed, dueText, event, isOverdue),
      body: [
        const SizedBox(height: 12),
        Text(
          formatLastTimestamp(latestLog, l10n),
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
            decoration: InputDecoration(
              hintText: context.l10n.noteOptionalHint,
              border: const OutlineInputBorder(),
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
