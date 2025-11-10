import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/event_log.dart';
import '../models/user.dart';
import '../utils/app_localizations_extension.dart';
import '../utils/app_text_styles.dart';

class HistoryList extends StatelessWidget {
  const HistoryList({
    super.key,
    required this.logs,
    required this.onDelete,
    required this.users,
  });

  final List<EventLog> logs;
  final void Function(EventLog log) onDelete;
  final List<AppUser> users;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (logs.isEmpty) {
      return const _EmptyHistory();
    }
    final formatter = DateFormat.yMMMd(l10n.localeName).add_Hm();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _HistoryHeaderRow(),
        const Divider(height: 1),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: logs.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (_, index) {
            final log = logs[index];
            final user = _resolveUser(log.userId);
            final displayName = log.userName ?? user?.name;
            final note = log.note?.trim();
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
              child: _HistoryRow(
                timestamp: formatter.format(log.timestamp.toLocal()),
                userName: displayName,
                note: note,
                onDelete: () async {
                  final confirmed = await _confirmDeletion(context);
                  if (confirmed) {
                    onDelete(log);
                  }
                },
              ),
            );
          },
        ),
      ],
    );
  }

  AppUser? _resolveUser(String? userId) {
    if (userId == null) return null;
    try {
      return users.firstWhere((user) => user.id == userId);
    } catch (_) {
      return null;
    }
  }

  Future<bool> _confirmDeletion(BuildContext context) async {
    final l10n = context.l10n;
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.historyDeleteDialogTitle),
        content: Text(l10n.historyDeleteDialogMessage),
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
    return result ?? false;
  }
}

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 40),
      alignment: Alignment.center,
      child: Text(
        l10n.historyEmptyMessage,
        style: AppTextStyles.body(context),
      ),
    );
  }
}

class _HistoryHeaderRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final textStyle = Theme.of(context).textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w600,
          color: Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
        );
    final l10n = context.l10n;
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Match the exact flex structure of _HistoryRow
          Expanded(
            flex: 2,
            child: Text(
              l10n.historyHeaderTimestamp, 
              style: textStyle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 1,
            child: Text(
              l10n.historyHeaderUser, 
              style: textStyle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: Text(
              l10n.historyHeaderNote, 
              style: textStyle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          // Match the exact IconButton width from _HistoryRow
          SizedBox(
            width: 48, // Standard IconButton width
            child: Container(), // Empty space to align with IconButton in rows
          ),
        ],
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({
    required this.timestamp,
    required this.userName,
    required this.note,
    required this.onDelete,
  });

  final String timestamp;
  final String? userName;
  final String? note;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              timestamp,
              style: textTheme.bodyLarge,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 1,
            child: Text(
              (userName != null && userName!.isNotEmpty) ? userName! : l10n.historyPlaceholderDash,
              style: textTheme.bodyMedium,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: Text(
              (note != null && note!.trim().isNotEmpty) ? note!.trim() : l10n.historyPlaceholderDash,
              style: textTheme.bodyMedium,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: context.l10n.tooltipDelete,
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}
