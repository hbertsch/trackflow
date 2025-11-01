import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:provider/provider.dart';

import '../models/dot_range.dart';
import '../models/event_type.dart';
import '../models/user.dart';
import '../state/event_controller.dart';
import '../widgets/event_tile.dart';
import 'event_detail_screen.dart';
import 'event_form_screen.dart';
import '../utils/csv_importer.dart';
import '../utils/csv_picker_stub.dart'
    if (dart.library.html) '../utils/csv_picker_web.dart';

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
      builder: (_) => _SettingsSheet(rootContext: context),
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
  const _SettingsSheet({required this.rootContext});

  final BuildContext rootContext;

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<EventController>();
    final current = controller.dotRange;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
      child: SingleChildScrollView(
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
          const SizedBox(height: 24),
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
        ],
        ),
      ),
    );
  }
}

const List<String> _kSampleCsvAssets = [
  'assets/sample_data/sample_hydration.csv',
  'assets/sample_data/sample_meditation.csv',
  'assets/sample_data/sample_medication.csv',
];

const Map<String, String> _kSampleCsvFallbacks = {
  'assets/sample_data/sample_hydration.csv':
      'Event,Timestamp (ISO8601),User,Note,Icon,Color\n'
      'Hydration,2025-03-01T08:05:00,HB,First glass of the day,hydration,#26C6DA\n'
      'Hydration,2025-03-01T11:30:00,MB,,hydration,#26C6DA\n'
      'Hydration,2025-03-01T14:10:00,HB,Late lunch refill,hydration,#26C6DA\n'
      'Hydration,2025-03-02T09:00:00,HB,,hydration,#26C6DA\n'
      'Hydration,2025-03-02T12:45:00,MB,Sparkling water,hydration,#26C6DA\n'
      'Hydration,2025-03-03T07:55:00,HB,,hydration,#26C6DA\n'
      'Hydration,2025-03-04T10:15:00,MB,,hydration,#26C6DA\n'
      'Hydration,2025-03-05T18:40:00,HB,Post workout,hydration,#26C6DA',
  'assets/sample_data/sample_meditation.csv':
      'Event,Timestamp (ISO8601),User,Note,Icon,Color\n'
      'Meditation,2025-03-01T06:45:00,HB,10 min breathing,meditation,#AB47BC\n'
      'Meditation,2025-03-02T06:40:00,HB,,meditation,#AB47BC\n'
      'Meditation,2025-03-03T06:50:00,MB,Short session,meditation,#AB47BC\n'
      'Meditation,2025-03-05T07:10:00,HB,,meditation,#AB47BC\n'
      'Meditation,2025-03-07T08:00:00,MB,Weekend calm,meditation,#AB47BC',
  'assets/sample_data/sample_medication.csv':
      'Event,Timestamp (ISO8601),User,Note,Icon,Color\n'
      'Medication,2025-02-27T07:30:00,HB,Morning dose,medication,#EF5350\n'
      'Medication,2025-02-27T19:30:00,HB,Evening dose,medication,#EF5350\n'
      'Medication,2025-02-28T07:35:00,MB,,medication,#EF5350\n'
      'Medication,2025-02-28T19:40:00,MB,,medication,#EF5350\n'
      'Medication,2025-03-01T07:30:00,HB,,medication,#EF5350\n'
      'Medication,2025-03-02T07:35:00,HB,,medication,#EF5350',
};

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
    final contents = await Future.wait(
      _kSampleCsvAssets.map((path) async {
        try {
          return await rootBundle.loadString(path);
        } catch (error) {
          debugPrint('Failed to load sample asset $path: $error');
          final fallback = _kSampleCsvFallbacks[path];
          if (fallback != null) {
            return fallback;
          }
          rethrow;
        }
      }),
    );
    final imports = <ImportedEventData>[];
    for (final content in contents) {
      imports.addAll(parseEventCsv(content));
    }
    final summary = await controller.importEventsData(imports);
    if (!sheetContext.mounted || !rootContext.mounted) {
      return;
    }
    Navigator.of(sheetContext).pop();
    ScaffoldMessenger.of(rootContext).showSnackBar(
      SnackBar(
        content: Text(
          summary.eventsAdded == 0 && summary.logsAdded == 0
              ? 'Sample data already present.'
              : 'Added ${summary.eventsAdded} sample event${summary.eventsAdded == 1 ? '' : 's'} '
                  'with ${summary.logsAdded} log${summary.logsAdded == 1 ? '' : 's'}.',
        ),
      ),
    );
  } catch (error) {
    if (!rootContext.mounted) {
      return;
    }
    ScaffoldMessenger.of(rootContext).showSnackBar(
      SnackBar(content: Text('Could not add sample data: $error')),
    );
  }
}

Future<void> _importFromCsv(BuildContext sheetContext, BuildContext rootContext) async {
  final controller = rootContext.read<EventController>();
  try {
    final content = await pickCsvFile();
    if (content == null) {
      if (!rootContext.mounted) return;
      ScaffoldMessenger.of(rootContext).showSnackBar(
        const SnackBar(content: Text('CSV import is currently supported on web browsers.')),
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
    ScaffoldMessenger.of(rootContext).showSnackBar(
      SnackBar(
        content: Text(
          'Imported ${summary.eventNames.join(', ')} '
          '(${summary.logsAdded} log${summary.logsAdded == 1 ? '' : 's'}).',
        ),
      ),
    );
  } catch (error) {
    if (!rootContext.mounted) {
      return;
    }
    ScaffoldMessenger.of(rootContext).showSnackBar(
      SnackBar(content: Text('CSV import failed: $error')),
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
