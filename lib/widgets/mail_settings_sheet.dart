import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/mail_settings.dart';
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
                        'Configure mail service',
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      tooltip: 'Close',
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Enter the SMTP credentials that TimeGap should use to send CSV exports.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _hostController,
                  decoration: const InputDecoration(
                    labelText: 'SMTP host',
                    hintText: 'smtp.example.com',
                  ),
                  validator: (value) =>
                      (value == null || value.trim().isEmpty) ? 'Host is required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _portController,
                  decoration: const InputDecoration(
                    labelText: 'Port',
                    hintText: '587',
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Port is required';
                    }
                    final parsed = int.tryParse(value.trim());
                    if (parsed == null || parsed <= 0) {
                      return 'Enter a valid port number';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Use TLS/SSL'),
                  value: _useTls,
                  onChanged: (value) => setState(() => _useTls = value),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _usernameController,
                  decoration: const InputDecoration(
                    labelText: 'Username',
                    hintText: 'Optional',
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _passwordController,
                  decoration: const InputDecoration(
                    labelText: 'Password',
                    hintText: 'Optional',
                  ),
                  obscureText: true,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _fromController,
                  decoration: const InputDecoration(
                    labelText: 'From email',
                    hintText: 'timegap@example.com',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Sender email is required';
                    }
                    if (!_looksLikeEmail(value.trim())) {
                      return 'Enter a valid email address';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _toController,
                  decoration: const InputDecoration(
                    labelText: 'Recipient email',
                    hintText: 'you@example.com',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Recipient email is required';
                    }
                    if (!_looksLikeEmail(value.trim())) {
                      return 'Enter a valid email address';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Automatic exports'),
                  subtitle: const Text('Send CSV exports on a schedule'),
                  value: _autoSendEnabled,
                  onChanged: (value) => setState(() => _autoSendEnabled = value),
                ),
                if (_autoSendEnabled) ...[
                  const SizedBox(height: 8),
                  DropdownButtonFormField<MailSendFrequency>(
                    decoration: const InputDecoration(
                      labelText: 'Send frequency',
                    ),
                    value: _frequency,
                    items: MailSendFrequency.values
                        .map(
                          (frequency) => DropdownMenuItem(
                            value: frequency,
                            child: Text(frequency.label),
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
                  label: const Text('Send test mail'),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    if (initial != null)
                      TextButton(
                        onPressed: _saving ? null : _handleClear,
                        child: const Text('Remove configuration'),
                      ),
                    const Spacer(),
                    TextButton(
                      onPressed: _saving ? null : () => Navigator.of(context).pop(),
                      child: const Text('Cancel'),
                    ),
                    const SizedBox(width: 12),
                    FilledButton(
                      onPressed: _saving ? null : _handleSave,
                      child: _saving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Save'),
                    ),
                  ],
                ),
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
    final rootMessenger = ScaffoldMessenger.of(widget.rootContext);
    final localMessenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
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
          ? settings.copyWith(clearLastSentAt: true)
          : settings.copyWith(lastSentAt: initial.lastSentAt);
      await controller.saveMailSettings(adjusted);
      if (!mounted) return;
      rootMessenger.showSnackBar(
        const SnackBar(content: Text('Mail configuration saved.')),
      );
      navigator.pop();
    } catch (error) {
      if (!mounted) return;
      localMessenger.showSnackBar(
        SnackBar(content: Text('Could not save settings: $error')),
      );
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  Future<void> _handleClear() async {
    setState(() => _saving = true);
    final rootMessenger = ScaffoldMessenger.of(widget.rootContext);
    final localMessenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final controller = widget.rootContext.read<EventController>();
    try {
      await controller.clearMailSettings();
      if (!mounted) return;
      rootMessenger.showSnackBar(
        const SnackBar(content: Text('Mail configuration removed.')),
      );
      navigator.pop();
    } catch (error) {
      if (!mounted) return;
      localMessenger.showSnackBar(
        SnackBar(content: Text('Could not clear settings: $error')),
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
    final localMessenger = ScaffoldMessenger.of(context);
    final controller = widget.rootContext.read<EventController>();
    try {
      await controller.sendMailTest(tempSettings: _buildSettings());
      if (!mounted) return;
      localMessenger.showSnackBar(
        const SnackBar(content: Text('Test mail sent.')),
      );
    } catch (error) {
      if (!mounted) return;
      localMessenger.showSnackBar(
        SnackBar(content: Text('Failed to send test mail: $error')),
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
    );
  }

  bool _looksLikeEmail(String value) {
    final pattern = RegExp(r'^[^@]+@[^@]+\.[^@]+$');
    return pattern.hasMatch(value);
  }
}
