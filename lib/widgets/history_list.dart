import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/event_log.dart';

class HistoryList extends StatelessWidget {
  const HistoryList({
    super.key,
    required this.logs,
    required this.onDelete,
  });

  final List<EventLog> logs;
  final void Function(EventLog log) onDelete;

  @override
  Widget build(BuildContext context) {
    if (logs.isEmpty) {
      return const _EmptyHistory();
    }
    final formatter = DateFormat('EEE, MMM d – HH:mm');
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: logs.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (_, index) {
        final log = logs[index];
        return Dismissible(
          key: ValueKey(log.id),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            color: Theme.of(context).colorScheme.errorContainer,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Icon(
              Icons.delete_outline,
              color: Theme.of(context).colorScheme.onErrorContainer,
            ),
          ),
          confirmDismiss: (_) => _confirmDeletion(context),
          onDismissed: (_) => onDelete(log),
          child: ListTile(
            title: Text(formatter.format(log.timestamp.toLocal())),
            subtitle: log.note != null ? Text(log.note!) : null,
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () async {
                final confirmed = await _confirmDeletion(context);
                if (confirmed) {
                  onDelete(log);
                }
              },
            ),
          ),
        );
      },
    );
  }

  Future<bool> _confirmDeletion(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete log entry?'),
        content: const Text('This action cannot be undone.'),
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
    return result ?? false;
  }
}

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 40),
      alignment: Alignment.center,
      child: Text(
        'No history yet. Start logging to build insight.',
        style: Theme.of(context).textTheme.bodyMedium,
      ),
    );
  }
}
