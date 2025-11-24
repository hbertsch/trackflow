import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/mail_settings.dart';
import '../utils/app_localizations_extension.dart';
import '../utils/app_message.dart';
import '../state/event_controller.dart';

class MailSettingsSheet extends StatefulWidget {
  const MailSettingsSheet({
    super.key,
    required this.rootContext,
  });

  final BuildContext rootContext;

  @override
  State<MailSettingsSheet> createState() => _MailSettingsSheetState();
}

class _MailSettingsSheetState extends State<MailSettingsSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _hostController;
  late final TextEditingController _portController;
  late final TextEditingController _usernameController;
  late final TextEditingController _passwordController;
  late final TextEditingController _fromController;
  late final TextEditingController _toController;

  bool _useTls = true;
  bool _autoSendEnabled = false;
  MailSendFrequency _frequency = MailSendFrequency.weekly;
  bool _saving = false;
  bool _sendingTest = false;

  MailSettings? get _initialSettings =>
      widget.rootContext.read<EventController>().mailSettings;

  @override
  void initState() {
    super.initState();
    final initial = _initialSettings;
    _hostController = TextEditingController(text: initial?.smtpHost ?? '');
    _portController = TextEditingController(text: initial?.smtpPort.toString() ?? '587');
    _usernameController = TextEditingController(text: initial?.username ?? '');
    _passwordController = TextEditingController(text: initial?.password ?? '');
    _fromController = TextEditingController(text: initial?.fromAddress ?? '');
    _toController = TextEditingController(text: initial?.toAddress ?? '');
    _useTls = initial?.useTls ?? true;
    _autoSendEnabled = initial?.autoSendEnabled ?? false;
    _frequency = initial?.frequency ?? MailSendFrequency.weekly;
  }

  @override
  void dispose() {
    _hostController.dispose();
    _portController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _fromController.dispose();
    _toController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final controller = context.watch<EventController>();
    final initial = controller.mailSettings;
    final bottomPadding = media.viewInsets.bottom + 24;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(24, 16, 24, bottomPadding),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.settingsMailTitle,
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      tooltip: l10n.tooltipClose,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.mailConfigureDescription,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _hostController,
                  decoration: InputDecoration(
                    labelText: l10n.mailHostLabel,
                    hintText: l10n.mailHostHint,
                  ),
                  validator: (value) =>
                      (value == null || value.trim().isEmpty) ? l10n.mailHostValidation : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _portController,
                  decoration: InputDecoration(
                    labelText: l10n.mailPortLabel,
                    hintText: l10n.mailPortHint,
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return l10n.mailPortValidationEmpty;
                    }
                    final parsed = int.tryParse(value.trim());
                    if (parsed == null || parsed <= 0) {
                      return l10n.mailPortValidationInvalid;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.mailUseTls),
                  value: _useTls,
                  onChanged: (value) => setState(() => _useTls = value),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _usernameController,
                  decoration: InputDecoration(
                    labelText: l10n.mailUsernameLabel,
                    hintText: l10n.mailOptionalHint,
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _passwordController,
                  decoration: InputDecoration(
                    labelText: l10n.mailPasswordLabel,
                    hintText: l10n.mailOptionalHint,
                  ),
                  obscureText: true,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _fromController,
                  decoration: InputDecoration(
                    labelText: l10n.mailFromEmailLabel,
                    hintText: l10n.mailFromEmailHint,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return l10n.mailFromEmailValidation;
                    }
                    if (!_looksLikeEmail(value.trim())) {
                      return l10n.mailEmailValidation;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _toController,
                  decoration: InputDecoration(
                    labelText: l10n.mailRecipientEmailLabel,
                    hintText: l10n.mailRecipientEmailHint,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return l10n.mailRecipientEmailValidation;
                    }
                    if (!_looksLikeEmail(value.trim())) {
                      return l10n.mailEmailValidation;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.mailAutomaticExportsTitle),
                  subtitle: Text(l10n.mailAutomaticExportsSubtitle),
                  value: _autoSendEnabled,
                  onChanged: (value) => setState(() => _autoSendEnabled = value),
                ),
                if (_autoSendEnabled) ...[
                  const SizedBox(height: 8),
                  DropdownButtonFormField<MailSendFrequency>(
                    decoration: InputDecoration(
                      labelText: l10n.mailFrequencyLabel,
                    ),
                    initialValue: _frequency,
                    items: MailSendFrequency.values
                        .map(
                          (frequency) => DropdownMenuItem(
                            value: frequency,
                            child: Text(frequency.localizedLabel(l10n)),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _frequency = value);
                      }
                    },
                  ),
                ],
                const SizedBox(height: 24),
                FilledButton.tonalIcon(
                  onPressed: _sendingTest ? null : _handleSendTest,
                  icon: _sendingTest
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.send),
                  label: Text(l10n.mailSendTest),
                ),
                const SizedBox(height: 16),
                LayoutBuilder(builder: (context, constraints) {
                  // The parent padding is EdgeInsets.fromLTRB(24, 16, 24, bottomPadding)
                  // so available content width is (media.size.width - 48). We use
                  // constraints.maxWidth here which already accounts for that padding.
                  final available = constraints.maxWidth;
                  const gap = 12.0;
                  final btnWidth = (available - gap) / 2;

                  return Row(
                    children: [
                      // Left slot: delete (or empty to preserve spacing)
                      SizedBox(
                        width: btnWidth,
                        child: initial != null
                            ? TextButton(
                                style: TextButton.styleFrom(
                                  foregroundColor: theme.colorScheme.error,
                                ),
                                onPressed: _saving ? null : _handleClear,
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    l10n.mailRemoveConfiguration,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),

                      const SizedBox(width: gap),

                      // Right slot: save button
                      SizedBox(
                        width: btnWidth,
                        child: FilledButton(
                          onPressed: _saving ? null : _handleSave,
                          child: _saving
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : Text(
                                  l10n.commonSave,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                        ),
                      ),
                    ],
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() => _saving = true);
    final rootContext = widget.rootContext;
    final l10n = rootContext.l10n;
    final controller = widget.rootContext.read<EventController>();
    final settings = _buildSettings();
    final initial = controller.mailSettings;
    try {
      final shouldResetLastSent = initial == null ||
          initial.smtpHost != settings.smtpHost ||
          initial.smtpPort != settings.smtpPort ||
          initial.toAddress != settings.toAddress ||
          initial.frequency != settings.frequency;
      final adjusted = shouldResetLastSent
          ? settings.copyWith(clearLastSentAt: true, clearNextMailSendAt: true)
          : settings.copyWith(
              lastSentAt: initial.lastSentAt,
              nextMailSendAt: initial.nextMailSendAt,
            );
      await controller.saveMailSettings(adjusted);
      if (!mounted || !rootContext.mounted) return;
      AppMessage.show(rootContext, message: l10n.mailConfigSaved);
      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted || !rootContext.mounted) return;
      AppMessage.show(
        rootContext,
        message: l10n.mailConfigSaveError('$error'),
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  Future<void> _handleClear() async {
    setState(() => _saving = true);
    final rootContext = widget.rootContext;
    final l10n = rootContext.l10n;
    final controller = widget.rootContext.read<EventController>();
    try {
      await controller.clearMailSettings();
      if (!mounted || !rootContext.mounted) return;
      AppMessage.show(rootContext, message: l10n.mailConfigRemoved);
      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted || !rootContext.mounted) return;
      AppMessage.show(
        rootContext,
        message: l10n.mailConfigRemoveError('$error'),
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  Future<void> _handleSendTest() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() => _sendingTest = true);
    final rootContext = widget.rootContext;
    final l10n = rootContext.l10n;
    final controller = widget.rootContext.read<EventController>();
    try {
      await controller.sendMailTest(tempSettings: _buildSettings());
      if (!mounted || !rootContext.mounted) return;
      AppMessage.show(rootContext, message: l10n.mailConfigTestSuccess);
    } catch (error) {
      if (!mounted || !rootContext.mounted) return;
      AppMessage.show(
        rootContext,
        message: l10n.mailConfigTestError('$error'),
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() => _sendingTest = false);
      }
    }
  }

  MailSettings _buildSettings() {
    final host = _hostController.text.trim();
    final port = int.tryParse(_portController.text.trim()) ?? 587;
    final username = _usernameController.text.trim();
    final password = _passwordController.text;
    final from = _fromController.text.trim();
    final to = _toController.text.trim();
    return MailSettings(
      smtpHost: host,
      smtpPort: port,
      useTls: _useTls,
      username: username,
      password: password,
      fromAddress: from,
      toAddress: to,
      autoSendEnabled: _autoSendEnabled,
      frequency: _frequency,
      lastSentAt: _initialSettings?.lastSentAt,
      nextMailSendAt: _initialSettings?.nextMailSendAt,
    );
  }

  bool _looksLikeEmail(String value) {
    final pattern = RegExp(r'^[^@]+@[^@]+\.[^@]+$');
    return pattern.hasMatch(value);
  }
}
