import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/dot_range.dart';
import '../models/event_type.dart';
import '../models/user.dart';
import '../state/event_controller.dart';
import '../widgets/event_tile.dart';
import 'event_detail_screen.dart';
import 'event_form_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('TimeGap'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () => _showUserMenu(context),
            tooltip: 'Users',
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => _showSettingsDialog(context),
            tooltip: 'Settings',
          ),
        ],
      ),
      body: Consumer<EventController>(
        builder: (context, controller, _) {
          if (!controller.isInitialized) {
            return const Center(child: CircularProgressIndicator());
          }
          final events = controller.events;
          if (events.isEmpty) {
            return const _EmptyState();
          }
          return ListView.builder(
            itemCount: events.length,
            itemBuilder: (context, index) {
              final event = events[index];
              return EventTile(
                event: event,
                onOpenDetails: () => _openDetails(context, event),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _createEvent(context),
        icon: const Icon(Icons.add),
        label: const Text('Add Event'),
      ),
    );
  }

  Future<void> _createEvent(BuildContext context) async {
    final controller = context.read<EventController>();
    final result = await Navigator.of(context).push<EventType?>(
      MaterialPageRoute(
        builder: (_) => EventFormScreen(
          onSubmit: (payload) async {
            final event = await controller.createEvent(
              name: payload.name,
              iconName: payload.iconName,
              colorValue: payload.colorValue,
              targetInterval: payload.targetInterval,
            );
            return event;
          },
        ),
      ),
    );
    if (result != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Created "${result.name}"')),
      );
    }
  }

  Future<void> _openDetails(BuildContext context, EventType event) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => EventDetailScreen(eventId: event.id)),
    );
  }

  void _showUserMenu(BuildContext context) {
    final theme = Theme.of(context);
    showGeneralDialog<void>(
      context: context,
      barrierLabel: 'Users',
      barrierDismissible: true,
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (dialogContext, animation, secondaryAnimation) {
        return Align(
          alignment: Alignment.topCenter,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Material(
                color: theme.colorScheme.surface,
                elevation: 8,
                borderRadius: BorderRadius.circular(20),
                clipBehavior: Clip.antiAlias,
                child: _UserMenuSheet(rootContext: context),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
        final slideTween = Tween<Offset>(
          begin: const Offset(0, -1),
          end: Offset.zero,
        ).animate(curved);
        return SlideTransition(
          position: slideTween,
          child: FadeTransition(
            opacity: curved,
            child: child,
          ),
        );
      },
    );
  }

  void _showSettingsDialog(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => const _SettingsSheet(),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.timer_outlined,
              size: 72,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              'Build your first timer',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Add an activity like “Took medication” or “Watered plants”. Tap the tile anytime to log it instantly.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsSheet extends StatelessWidget {
  const _SettingsSheet();

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<EventController>();
    final current = controller.dotRange;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Timeline density',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            'Choose how many dots to show inside each event card.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 20),
          ...DotRangeOption.values.map(
            (option) => RadioListTile<DotRangeOption>(
              value: option,
              groupValue: current,
              onChanged: (value) {
                if (value == null) return;
                controller.setDotRange(value);
              },
              title: Text(option.label),
              dense: true,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ],
      ),
    );
  }
}

class _UserMenuSheet extends StatelessWidget {
  const _UserMenuSheet({required this.rootContext});

  final BuildContext rootContext;

  @override
  Widget build(BuildContext context) {
    return Consumer<EventController>(
      builder: (context, controller, _) {
        final users = controller.users;
        final theme = Theme.of(context);
        final textTheme = theme.textTheme;
        return ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Users',
                      style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      tooltip: 'Close',
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (users.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Text(
                      'No users yet. Add a user to start attributing logs.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.8),
                      ),
                    ),
                  )
                else
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 280),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: users.length,
                      separatorBuilder: (_, __) => const Divider(height: 1, thickness: 0.3),
                      itemBuilder: (ctx, index) {
                        final user = users[index];
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          title: Text(user.name),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline),
                            tooltip: 'Delete',
                            onPressed: () async {
                              await _confirmDeleteUser(rootContext, user);
                            },
                          ),
                        );
                      },
                    ),
                  ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => _showAddUserDialog(rootContext),
                    icon: const Icon(Icons.person_add_alt),
                    label: const Text('Add user'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

Future<void> _showAddUserDialog(BuildContext context) async {
  final controller = context.read<EventController>();
  final formKey = GlobalKey<FormState>();
  String nameValue = '';
  final result = await showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Add user'),
      content: Form(
        key: formKey,
        child: TextFormField(
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Name',
            hintText: 'Enter user name',
          ),
          textInputAction: TextInputAction.done,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter a name';
            }
            return null;
          },
          onFieldSubmitted: (_) {
            if (formKey.currentState?.validate() ?? false) {
              Navigator.of(ctx).pop(nameValue.trim());
            }
          },
          onChanged: (value) => nameValue = value,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (formKey.currentState?.validate() ?? false) {
              Navigator.of(ctx).pop(nameValue.trim());
            }
          },
          child: const Text('Add'),
        ),
      ],
    ),
  );
  if (result == null || result.isEmpty) {
    return;
  }
  await controller.addUser(result);
}

Future<void> _confirmDeleteUser(BuildContext context, AppUser user) async {
  final controller = context.read<EventController>();
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Remove user'),
      content: Text('Delete "${user.name}"? Logs will stay but without user attribution.'),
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
  if (confirmed == true) {
    await controller.deleteUser(user.id);
  }
}
