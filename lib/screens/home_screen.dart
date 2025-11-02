import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

import '../models/dot_range.dart';
import '../models/event_type.dart';
import '../models/mail_settings.dart';
import '../models/user.dart';
import '../state/event_controller.dart';
import '../utils/app_message.dart';
import '../utils/app_text_styles.dart';
import '../widgets/event_tile.dart';
import '../widgets/gradient_text.dart';
import '../widgets/mail_settings_sheet.dart';
import 'event_detail_screen.dart';
import 'event_form_screen.dart';
import '../utils/csv_importer.dart';
import '../utils/csv_picker_stub.dart'
    if (dart.library.html) '../utils/csv_picker_web.dart';
import '../utils/sample_data.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const _TrackFlowTitle(),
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
      AppMessage.show(
        context,
        message: 'Created "${result.name}"',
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
      builder: (_) => _SettingsSheet(rootContext: context),
    );
  }
}

class _TrackFlowTitle extends StatelessWidget {
  const _TrackFlowTitle();

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).appBarTheme.titleTextStyle ??
        Theme.of(context).textTheme.titleLarge;
    final resolvedStyle = style ?? const TextStyle(fontSize: 20, fontWeight: FontWeight.w600);

    return RichText(
      text: TextSpan(
        style: resolvedStyle,
        children: [
          TextSpan(text: 'Track', style: resolvedStyle),
          WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            child: GradientText(
              'Flow',
              style: resolvedStyle.copyWith(fontWeight: FontWeight.w700),
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF27F5FF),
                  Color(0xFF11C8E8),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
        ],
      ),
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
              style: AppTextStyles.headline(context),
            ),
            const SizedBox(height: 8),
            Text(
              'Add an activity like "Took medication" or "Watered plants". Tap the tile anytime to log it instantly or open the details to add a note to the current event.',
              textAlign: TextAlign.center,
              style: AppTextStyles.body(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsSheet extends StatelessWidget {
  const _SettingsSheet({required this.rootContext});

  final BuildContext rootContext;

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<EventController>();
    final current = controller.dotRange;
    final notificationsEnabled = controller.notificationsEnabled;
    final mailSettings = controller.mailSettings;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          Text(
            'Timeline density',
            style: AppTextStyles.eventTitle(context),
          ),
          const SizedBox(height: 8),
          Text(
            'Choose how many dots to show inside each event card.',
            style: AppTextStyles.body(context),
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
          const SizedBox(height: 24),
          const Divider(height: 24),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: const Text('Due reminders'),
            subtitle: const Text('Notify me when an event is overdue.'),
            value: notificationsEnabled,
            onChanged: (value) => controller.setNotificationsEnabled(value),
          ),
          const Divider(height: 24),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.mail_outline),
            title: const Text('Configure mail service'),
            subtitle: Text(
              mailSettings == null
                  ? 'Set up email exports with CSV attachments.'
                  : mailSettings.autoSendEnabled
                      ? 'Sending ${mailSettings.frequency.label.toLowerCase()} exports to ${mailSettings.toAddress}.'
                      : 'Configured for ${mailSettings.toAddress} (manual only).',
            ),
            onTap: () => _showMailSettings(context, rootContext),
          ),
          const Divider(height: 24),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.upload_file),
            title: const Text('Import event from CSV'),
            subtitle: const Text('Import an event and its history from a CSV export.'),
            onTap: () => _importFromCsv(context, rootContext),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.auto_awesome),
            title: const Text('Populate app with sample data'),
            subtitle: const Text('Adds demo events and logs without removing your existing data.'),
            onTap: () => _populateWithSampleData(context, rootContext),
          ),
          const SizedBox(height: 12),
          FutureBuilder<PackageInfo>(
            future: PackageInfo.fromPlatform(),
            builder: (context, snapshot) {
              final theme = Theme.of(context);
              final textStyle = theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
                  ) ??
                  TextStyle(
                    color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
                    fontSize: 12,
                  );
              final data = snapshot.data;
              final text = data == null
                  ? 'Version: …'
                  : 'Version ${data.version}';
              return Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(text, style: textStyle),
                ),
              );
            },
          ),
        ],
        ),
      ),
    );
  }
}


Future<void> _showMailSettings(BuildContext sheetContext, BuildContext rootContext) async {
  await showModalBottomSheet<void>(
    context: rootContext,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => MailSettingsSheet(rootContext: rootContext),
  );
}

Future<void> _populateWithSampleData(BuildContext sheetContext, BuildContext rootContext) async {
  final controller = rootContext.read<EventController>();
  final confirm = await showDialog<bool>(
    context: sheetContext,
    builder: (ctx) => AlertDialog(
      title: const Text('Populate with sample data?'),
      content: const Text(
        'This will add demo events and logs to your current list. Existing data will remain untouched.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          child: const Text('Add sample data'),
        ),
      ],
    ),
  );

  if (confirm != true) {
    return;
  }

  try {
    final contents = generateSampleCsvs();
    final imports = <ImportedEventData>[];
    for (final content in contents) {
      imports.addAll(parseEventCsv(content));
    }
    final summary = await controller.importEventsData(imports);
    if (!sheetContext.mounted || !rootContext.mounted) {
      return;
    }
    Navigator.of(sheetContext).pop();
    AppMessage.show(
      rootContext,
      message: summary.eventsAdded == 0 && summary.logsAdded == 0
          ? 'Sample data already present.'
          : 'Added ${summary.eventsAdded} sample event${summary.eventsAdded == 1 ? '' : 's'} '
              'with ${summary.logsAdded} log${summary.logsAdded == 1 ? '' : 's'}.',
    );
  } catch (error) {
    if (!rootContext.mounted) {
      return;
    }
    AppMessage.show(
      rootContext,
      message: 'Could not add sample data: $error',
      isError: true,
    );
  }
}

Future<void> _importFromCsv(BuildContext sheetContext, BuildContext rootContext) async {
  final controller = rootContext.read<EventController>();
  try {
    final content = await pickCsvFile();
    if (content == null) {
      if (!rootContext.mounted) return;
      AppMessage.show(
        rootContext,
        message: 'CSV import is currently supported on web browsers.',
      );
      return;
    }
    final imports = parseEventCsv(content);
    if (imports.isEmpty) {
      throw Exception('No events found in the CSV file.');
    }

    final summary = await controller.importEventsData(imports);
    if (!sheetContext.mounted || !rootContext.mounted) {
      return;
    }
    Navigator.of(sheetContext).pop();
    AppMessage.show(
      rootContext,
      message:
          'Imported ${summary.eventNames.join(', ')} (${summary.logsAdded} log${summary.logsAdded == 1 ? '' : 's'}).',
    );
  } catch (error) {
    if (!rootContext.mounted) {
      return;
    }
    AppMessage.show(
      rootContext,
      message: 'CSV import failed: $error',
      isError: true,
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
                      style: AppTextStyles.eventTitle(context),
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
