import 'package:flutter/material.dart';

import '../models/event_type.dart';
import '../utils/icon_utils.dart';

class EventFormPayload {
  EventFormPayload({
    required this.name,
    required this.iconName,
    required this.colorValue,
    required this.targetInterval,
  });

  final String name;
  final String iconName;
  final int colorValue;
  final Duration? targetInterval;
}

class EventFormScreen extends StatefulWidget {
  const EventFormScreen({
    super.key,
    required this.onSubmit,
    this.initialEvent,
  });

  final Future<EventType> Function(EventFormPayload payload) onSubmit;
  final EventType? initialEvent;

  @override
  State<EventFormScreen> createState() => _EventFormScreenState();
}

class _EventFormScreenState extends State<EventFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _targetController;
  late String _selectedIcon;
  late Color _selectedColor;
  bool _isSaving = false;

  final List<Color> _colorPalette = const [
    // Blue shades
    Color(0xFF90CAF9),
    Color(0xFF1A73E8),
    Color(0xFF0B59D0),
    // Green shades
    Color(0xFFA5D6A7),
    Color(0xFF34A853),
    Color(0xFF0F8A0F),
    // Yellow shades
    Color(0xFFFFE082),
    Color(0xFFFBBC04),
    Color(0xFFF57F17),
    // Red shades
    Color(0xFFFF8A80),
    Color(0xFFEA4335),
    Color(0xFFB71C1C),
  ];

  @override
  void initState() {
    super.initState();
    final event = widget.initialEvent;
    _nameController = TextEditingController(text: event?.name ?? '');
    _targetController = TextEditingController(
      text: event?.targetInterval != null ? (event!.targetInterval!.inHours).toString() : '',
    );
    _selectedIcon = event?.iconName ?? kIconOptions.first.name;
    _selectedColor = event?.color ?? _colorPalette.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _targetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialEvent != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Event' : 'New Event'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Name',
                    hintText: 'e.g. Take medication',
                  ),
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Name is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                Text(
                  'Icon',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (final option in kIconOptions)
                      ChoiceChip(
                        label: Icon(option.icon),
                        selected: _selectedIcon == option.name,
                        onSelected: (_) {
                          setState(() {
                            _selectedIcon = option.name;
                          });
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  'Color',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  children: [
                    for (final color in _colorPalette)
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedColor = color;
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: _selectedColor == color
                                  ? Theme.of(context).colorScheme.onPrimary
                                  : Colors.transparent,
                              width: 3,
                            ),
                          ),
                          child: _selectedColor == color
                              ? const Icon(Icons.check, color: Colors.white)
                              : null,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _targetController,
                  decoration: const InputDecoration(
                    labelText: 'Target interval (hours)',
                    hintText: 'Optional',
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _isSaving ? null : _submit,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: _isSaving
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(strokeWidth: 2.5),
                            )
                          : Text(isEditing ? 'Save changes' : 'Create event'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    int? targetHours;
    if (_targetController.text.trim().isNotEmpty) {
      targetHours = int.tryParse(_targetController.text.trim());
      if (targetHours == null || targetHours < 0) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Target interval must be a positive number.')));
        return;
      }
    }
    final payload = EventFormPayload(
      name: _nameController.text.trim(),
      iconName: _selectedIcon,
      colorValue: _selectedColor.toARGB32(),
      targetInterval: targetHours != null && targetHours > 0 ? Duration(hours: targetHours) : null,
    );

    setState(() {
      _isSaving = true;
    });

    try {
      final created = await widget.onSubmit(payload);
      if (mounted) {
        Navigator.of(context).pop(created);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }
}
