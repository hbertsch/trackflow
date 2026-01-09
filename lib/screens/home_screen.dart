import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/dot_range.dart';
import '../models/event_type.dart';
import '../models/mail_settings.dart';
import '../models/user.dart';
import '../state/event_controller.dart';
import '../utils/app_localizations_extension.dart';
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

const _kLegalUrl = 'https://github.com/hbertsch/trackflow';

// Helper function to efficiently compare event lists
bool _eventListsEqual(List<EventType> a, List<EventType> b) {
  if (a.length != b.length) return false;
  for (int i = 0; i < a.length; i++) {
    if (a[i].id != b[i].id || a[i].sortOrder != b[i].sortOrder) {
      return false;
    }
  }
  return true;
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: const _TrackFlowTitle(),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () => _showUserMenu(context),
            tooltip: l10n.tooltipUsers,
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => _showSettingsDialog(context),
            tooltip: l10n.tooltipSettings,
          ),
        ],
      ),
      body: Selector<EventController, ({bool isInitialized, List<EventType> events})>(
        selector: (context, controller) => (
          isInitialized: controller.isInitialized,
          events: controller.events,
        ),
        shouldRebuild: (prev, next) => 
          prev.isInitialized != next.isInitialized || 
          prev.events.length != next.events.length ||
          !_eventListsEqual(prev.events, next.events),
        builder: (context, data, _) {
          if (!data.isInitialized) {
            return const Center(child: CircularProgressIndicator());
          }
          if (data.events.isEmpty) {
            return const _EmptyState();
          }
          return ReorderableListView.builder(
            itemCount: data.events.length,
            padding: const EdgeInsets.only(top: 8, bottom: 112),
            onReorder: context.read<EventController>().reorderEvents,
            buildDefaultDragHandles: false,
            proxyDecorator: (child, index, animation) {
              return Material(
                elevation: 10,
                borderRadius: BorderRadius.circular(24),
                color: Colors.transparent,
                child: child,
              );
            },
            itemBuilder: (context, index) {
              final event = data.events[index];
              return Container(
                key: ValueKey(event.id),
                child: EventTile(
                  event: event,
                  onOpenDetails: () => _openDetails(context, event),
                  trailing: SizedBox(
                    width: 96, // Fixed width for even distribution
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Semantics(
                          label: context.l10n.tooltipViewDetails,
                          button: true,
                          child: IconButton(
                            icon: const Icon(Icons.insights_outlined),
                            onPressed: () => _openDetails(context, event),
                            padding: const EdgeInsets.all(8),
                            constraints: const BoxConstraints(
                              minWidth: 40,
                              minHeight: 40,
                            ),
                          ),
                        ),
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            // Settings icon underneath - tap areas outside drag handle
                            Positioned.fill(
                              child: GestureDetector(
                                onTap: () => _showSettingsDialog(context),
                                child: Container(
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                            ),
                            // Drag handle on top - always receives drag events
                            ReorderableDragStartListener(
                              index: index,
                              child: const _DragHandle(),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _createEvent(context),
        icon: const Icon(Icons.add),
        label: Text(l10n.homeAddEventButton),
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
        message: context.l10n.snackbarEventCreated(result.name),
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
    final l10n = context.l10n;
    showGeneralDialog<void>(
      context: context,
      barrierLabel: l10n.usersSheetTitle,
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

class _DragHandle extends StatelessWidget {
  const _DragHandle();

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: context.l10n.homeReorderTooltip,
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 4),
        child: Icon(Icons.drag_indicator_rounded),
      ),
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
    final l10n = context.l10n;

    return RichText(
      text: TextSpan(
        style: resolvedStyle,
        children: [
          TextSpan(text: l10n.appTitleTrack, style: resolvedStyle),
          WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            child: GradientText(
              l10n.appTitleFlow,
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
              context.l10n.homeEmptyTitle,
              style: AppTextStyles.headline(context),
            ),
            const SizedBox(height: 8),
            Text(
              context.l10n.homeEmptyDescription,
              textAlign: TextAlign.center,
              style: AppTextStyles.body(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsSheet extends StatefulWidget {
  const _SettingsSheet({required this.rootContext});

  final BuildContext rootContext;

  @override
  State<_SettingsSheet> createState() => _SettingsSheetState();
}

class _SettingsSheetState extends State<_SettingsSheet> {
  final ScrollController _scrollController = ScrollController();
  bool _showScrollHint = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_handleScrollChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateScrollHint());
  }

  @override
  void didUpdateWidget(covariant _SettingsSheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateScrollHint());
  }

  void _handleScrollChanged() => _updateScrollHint();

  void _updateScrollHint() {
    if (!_scrollController.hasClients) {
      if (_showScrollHint) {
        setState(() => _showScrollHint = false);
      }
      return;
    }
    final position = _scrollController.position;
    final shouldShow = position.maxScrollExtent - position.pixels > 8;
    if (shouldShow != _showScrollHint) {
      setState(() => _showScrollHint = shouldShow);
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_handleScrollChanged);
    _scrollController.dispose();
    super.dispose();
  }
  
  Future<void> _launchLegalUrl() async {
    final uri = Uri.parse(_kLegalUrl);
    final l10n = context.l10n;
    final didLaunch = await launchUrl(uri, mode: LaunchMode.platformDefault);
    if (!didLaunch && mounted) {
      final message = l10n.settingsLegalOpenError(_kLegalUrl);
      AppMessage.show(context, message: message, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final controller = context.watch<EventController>();
    final current = controller.dotRange;
    final notificationsEnabled = controller.notificationsEnabled;
    final mailSettings = controller.mailSettings;
    final selectedLanguageCode = controller.locale?.languageCode;
    final languageOptions = [
      (code: null, label: l10n.settingsLanguageSystem),
      (code: 'en', label: l10n.settingsLanguageEnglish),
      (code: 'de', label: l10n.settingsLanguageGerman),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
      child: Stack(
        children: [
          SingleChildScrollView(
            controller: _scrollController,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.settingsTimelineTitle,
                  style: AppTextStyles.eventTitle(context),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.settingsTimelineDescription,
                  style: AppTextStyles.body(context),
                ),
                const SizedBox(height: 20),
                Form(
                  child: FormField<DotRangeOption>(
                    initialValue: current,
                    builder: (field) => Column(
                      children: DotRangeOption.values.map(
                        (option) => RadioListTile<DotRangeOption>(
                          value: option,
                          groupValue: field.value,
                          onChanged: (value) {
                            if (value != null) {
                              field.didChange(value);
                              controller.setDotRange(value);
                            }
                          },
                          title: Text(option.localizedLabel(l10n)),
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ).toList(),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const Divider(height: 24),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.settingsDueRemindersTitle),
                  subtitle: Text(l10n.settingsDueRemindersDescription),
                  value: notificationsEnabled,
                  onChanged: (value) => controller.setNotificationsEnabled(value),
                ),
                const Divider(height: 24),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.mail_outline),
                  title: Text(l10n.settingsMailTitle),
                  subtitle: Text(() {
                    if (mailSettings == null) {
                      return l10n.settingsMailSubtitleDisabled;
                    }
                    if (mailSettings.autoSendEnabled) {
                      final frequencyLabel = mailSettings.frequency.localizedLabel(l10n);
                      return l10n.settingsMailSubtitleAuto(frequencyLabel, mailSettings.toAddress);
                    }
                    return l10n.settingsMailSubtitleManual(mailSettings.toAddress);
                  }()),
                  onTap: () => _showMailSettings(context, widget.rootContext),
                ),
                const Divider(height: 24),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.upload_file),
                  title: Text(l10n.settingsImportTitle),
                  subtitle: Text(l10n.settingsImportDescription),
                  onTap: () => _importFromCsv(context, widget.rootContext),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.auto_awesome),
                  title: Text(l10n.settingsSampleTitle),
                  subtitle: Text(l10n.settingsSampleDescription),
                  onTap: () => _populateWithSampleData(context, widget.rootContext),
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.settingsLanguageTitle,
                  style: AppTextStyles.eventTitle(context),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.settingsLanguageSubtitle,
                  style: AppTextStyles.body(context),
                ),
                const SizedBox(height: 20),
                Form(
                  child: FormField<String?>(
                    initialValue: selectedLanguageCode,
                    builder: (field) => Column(
                      children: languageOptions.map(
                        (option) => RadioListTile<String?>(
                          value: option.code,
                          groupValue: field.value,
                          onChanged: (value) {
                            field.didChange(value);
                            controller.setLocale(value == null ? null : Locale(value));
                          },
                          title: Text(option.label),
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ).toList(),
                    ),
                  ),
                ),
                const Divider(height: 24),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.article_outlined),
                  title: Text(l10n.settingsLegalTitle),
                  subtitle: SelectableText(
                    _kLegalUrl,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
                        ),
                  ),
                  trailing: const Icon(Icons.open_in_new, size: 18),
                  onTap: _launchLegalUrl,
                ),
                const Divider(height: 24),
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
                    final text = l10n.settingsVersionLabel(data?.version ?? '…');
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
          Positioned(
            left: 0,
            right: 0,
            bottom: 8,
            child: IgnorePointer(
              child: AnimatedOpacity(
                opacity: _showScrollHint ? 1 : 0,
                duration: const Duration(milliseconds: 200),
                child: const Center(
                  child: Icon(
                    Icons.keyboard_arrow_down,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
              ),
            ),
          ),
        ],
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
  final l10n = rootContext.l10n;
  final confirm = await showDialog<bool>(
    context: sheetContext,
    builder: (ctx) => AlertDialog(
      title: Text(l10n.sampleDialogTitle),
      content: Text(l10n.sampleDialogMessage),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(l10n.sampleDialogConfirm),
        ),
      ],
    ),
  );

  if (confirm != true) {
    return;
  }

  try {
    final contents = generateSampleCsvs(l10n);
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
          ? l10n.sampleSnackAlready
          : l10n.sampleSnackAdded(summary.eventsAdded, summary.logsAdded),
    );
  } catch (error) {
    if (!rootContext.mounted) {
      return;
    }
    AppMessage.show(
      rootContext,
      message: l10n.sampleSnackError('$error'),
      isError: true,
    );
  }
}

Future<void> _importFromCsv(BuildContext sheetContext, BuildContext rootContext) async {
  final controller = rootContext.read<EventController>();
  final l10n = rootContext.l10n;
  try {
    final content = await pickCsvFile();
    if (content == null) {
      if (!rootContext.mounted) return;
      AppMessage.show(
        rootContext,
        message: l10n.importUnsupported,
      );
      return;
    }
    final imports = parseEventCsv(content);
    if (imports.isEmpty) {
      throw Exception(l10n.importNoEvents);
    }

    final summary = await controller.importEventsData(imports);
    if (!sheetContext.mounted || !rootContext.mounted) {
      return;
    }
    Navigator.of(sheetContext).pop();
    AppMessage.show(
      rootContext,
      message: l10n.importSuccess(summary.eventNames.join(', '), summary.logsAdded),
    );
  } catch (error) {
    if (!rootContext.mounted) {
      return;
    }
    AppMessage.show(
      rootContext,
      message: l10n.importError('$error'),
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
        final l10n = context.l10n;
        return LayoutBuilder(
          builder: (context, constraints) {
            // Calculate available height for the user list
            // Account for: padding (36), title row (~56), spacing (12), empty text or list, spacing (16), button (~48)
            // Total fixed content: ~168px
            final availableHeight = constraints.maxHeight - 168;
            final maxListHeight = availableHeight.clamp(200.0, double.infinity);
            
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
                          l10n.usersSheetTitle,
                          style: AppTextStyles.eventTitle(context),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          tooltip: l10n.tooltipClose,
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (users.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Text(
                          l10n.usersEmpty,
                          style: textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.8),
                          ),
                        ),
                      )
                    else
                      ConstrainedBox(
                        constraints: BoxConstraints(maxHeight: maxListHeight),
                        child: StatefulBuilder(
                          builder: (context, setState) {
                            return Scrollbar(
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
                                      tooltip: l10n.tooltipDelete,
                                      onPressed: () async {
                                        await _confirmDeleteUser(rootContext, user);
                                      },
                                    ),
                                  );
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
                        label: Text(l10n.usersAddButton),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

Future<void> _showAddUserDialog(BuildContext context) async {
  final controller = context.read<EventController>();
  final l10n = context.l10n;
  final formKey = GlobalKey<FormState>();
  String nameValue = '';
  final result = await showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l10n.usersAddDialogTitle),
      content: Form(
        key: formKey,
        child: TextFormField(
          autofocus: true,
          decoration: InputDecoration(
            labelText: l10n.usersNameLabel,
            hintText: l10n.usersNameHint,
          ),
          textInputAction: TextInputAction.done,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return l10n.usersNameValidation;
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
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: () {
            if (formKey.currentState?.validate() ?? false) {
              Navigator.of(ctx).pop(nameValue.trim());
            }
          },
          child: Text(l10n.usersAddButton),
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
  final l10n = context.l10n;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l10n.usersDeleteTitle),
      content: Text(l10n.usersDeleteMessage(user.name)),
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
  if (confirmed == true) {
    await controller.deleteUser(user.id);
  }
}
